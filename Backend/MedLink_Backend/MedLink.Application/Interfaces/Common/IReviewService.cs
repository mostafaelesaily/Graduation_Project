using MedLink.Application.DTOs.Common.PaginatedDTOs;
using MedLink.Application.DTOs.Common.ReviewDTOs;

namespace MedLink.Application.Interfaces.Common
{
    public interface IReviewService
    {
        /// <summary>
        /// Add a review for a provider after a completed booking
        /// </summary>
        Task<ReviewResponseDto> AddReviewAsync(
            string patientId,
            AddReviewRequestDto request,
            CancellationToken cancellationToken = default);

        /// <summary>
        /// Get all reviews by the current patient with pagination and caching
        /// </summary>
        Task<PaginatedResultDto<ReviewResponseDto>> GetMyReviewsAsync(
            string patientId,
            int pageNumber = 1,
            int pageSize = 10,
            CancellationToken cancellationToken = default);
    }
}
