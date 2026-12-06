using AutoMapper;
using MedLink.Application.DTOs.Common.PaginatedDTOs;
using MedLink.Application.DTOs.Common.ReviewDTOs;
using MedLink.Application.Interfaces.Common;
using MedLink.Application.Specifications.Review;
using MedLink.Domain.Entities.Common;
using MedLink.Domain.Entities.Provider;
using MedLink.Domain.Enums;
using Microsoft.Extensions.Logging;

namespace MedLink.Application.Services.Common
{
    public class ReviewService : IReviewService
    {
        private readonly IUnitOfWork _unitOfWork;
        private readonly IMapper _mapper;
        private readonly ICacheService _cacheService;
        private readonly ILogger<ReviewService> _logger;

        public ReviewService(
            IUnitOfWork unitOfWork,
            IMapper mapper,
            ICacheService cacheService,
            ILogger<ReviewService> logger)
        {
            _unitOfWork = unitOfWork;
            _mapper = mapper;
            _cacheService = cacheService;
            _logger = logger;
        }

        public async Task<ReviewResponseDto> AddReviewAsync(
            string patientId,
            AddReviewRequestDto request,
            CancellationToken cancellationToken = default)
        {
            if (string.IsNullOrWhiteSpace(patientId))
                throw new ArgumentException("Patient ID cannot be empty", nameof(patientId));

            if (request == null)
                throw new ArgumentNullException(nameof(request));

            ValidateReviewRequest(request);

            _logger.LogInformation("Adding review for booking {BookingId} from patient {PatientId}",
                request.BookingId, patientId);

            // Get the booking to verify it belongs to this patient
            var booking = await _unitOfWork.Repository<Booking>()
                .GetByIdAsync(request.BookingId);

            if (booking == null)
                throw new InvalidOperationException($"Booking {request.BookingId} not found");

            if (booking.UserId != patientId)
                throw new UnauthorizedAccessException("You can only review your own bookings");

            if (booking.Status != BookingStatus.Completed)
                throw new InvalidOperationException("Only completed bookings can be reviewed");

            // Get provider from the booking
            var provider = await _unitOfWork.Repository<ProviderProfile>()
                .GetByIdAsync(booking.ProviderProfileId);

            if (provider == null)
                throw new InvalidOperationException("Provider not found");

            // Check if patient already reviewed this provider from this booking
            var existingReviewSpec = new ReviewSpecification(patientId);
            var existingReviews = await _unitOfWork.Repository<Review>()
                .GetAllAsync(existingReviewSpec);

            if (existingReviews.Any(r => r.ProviderId == provider.userId))
                throw new InvalidOperationException("You have already reviewed this provider. Each provider can only be reviewed once.");

            // Create the review
            var review = new Review
            {
                PatientId = patientId,
                ProviderId = provider.userId,
                Rating = request.Rating,
                Comment = request.Comment,
                CreatedAt = DateTime.UtcNow
            };

            await _unitOfWork.Repository<Review>().AddAsync(review);
            await _unitOfWork.SaveChangesAsync();

            _logger.LogInformation("Review {ReviewId} added successfully for booking {BookingId}",
                review.Id, request.BookingId);

            // Map and return
            var response = new ReviewResponseDto
            {
                ReviewId = review.Id,
                Rating = review.Rating,
                Comment = review.Comment,
                CreatedAt = review.CreatedAt,
                ProviderId = review.ProviderId,
                PatientId = review.PatientId,
                ProviderName = provider.user?.UserName ?? "Unknown"
            };

            return response;
        }

        public async Task<PaginatedResultDto<ReviewResponseDto>> GetMyReviewsAsync(
            string patientId,
            int pageNumber = 1,
            int pageSize = 10,
            CancellationToken cancellationToken = default)
        {
            if (string.IsNullOrWhiteSpace(patientId))
                throw new ArgumentException("Patient ID cannot be empty", nameof(patientId));

            var cacheKey = $"Get_MyReviews_userId:{patientId}_pageNum:{pageNumber}_pageSize:{pageSize}";

            return await _cacheService.GetOrSetAsync(cacheKey, async () =>
            {
                _logger.LogInformation("Fetching reviews for patient {PatientId} - Page {PageNumber}, Size {PageSize}",
                    patientId, pageNumber, pageSize);

                // Get total count
                var countSpec = new ReviewSpecification(patientId);
                var totalCount = await _unitOfWork.Repository<Review>().CountAsync(countSpec);

                // Get paginated reviews
                var specification = new ReviewSpecification(patientId, pageNumber, pageSize);
                var reviews = await _unitOfWork.Repository<Review>()
                    .GetAllAsync(specification);

                var response = reviews.Select(r => new ReviewResponseDto
                {
                    ReviewId = r.Id,
                    Rating = r.Rating,
                    Comment = r.Comment,
                    CreatedAt = r.CreatedAt,
                    ProviderId = r.ProviderId,
                    PatientId = r.PatientId,
                    ProviderName = r.Provider?.UserName ?? "Unknown"
                }).ToList();

                _logger.LogInformation("Found {Count} reviews for patient {PatientId}",
                    response.Count, patientId);

                return new PaginatedResultDto<ReviewResponseDto>
                {
                    Data = response,
                    PageNumber = pageNumber,
                    PageSize = pageSize,
                    TotalCount = totalCount
                };
            });
        }

        private void ValidateReviewRequest(AddReviewRequestDto request)
        {
            if (request.BookingId == Guid.Empty)
                throw new ArgumentException("Booking ID cannot be empty", nameof(request.BookingId));

            if (request.Rating < 1 || request.Rating > 5)
                throw new ArgumentException("Rating must be between 1 and 5", nameof(request.Rating));

            if (string.IsNullOrWhiteSpace(request.Comment))
                throw new ArgumentException("Comment cannot be empty", nameof(request.Comment));

            if (request.Comment.Length < 10 || request.Comment.Length > 500)
                throw new ArgumentException("Comment must be between 10 and 500 characters", nameof(request.Comment));
        }
    }
}
