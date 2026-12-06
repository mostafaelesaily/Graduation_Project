using AutoMapper;
using MedLink.Application.DTOs.Common.ReviewDTOs;
using MedLink.Application.Interfaces.Common;
using MedLink.Application.Services.Common;
using MedLink.Domain.Entities.Common;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Provider;
using MedLink.Domain.Enums;
using Microsoft.Extensions.Logging;
using Moq;
using Xunit;

namespace MedLink.Test.Services
{
    public class ReviewServiceTest
    {
        private readonly Mock<IUnitOfWork> unitOfWorkMock = new();
        private readonly Mock<IMapper> mapperMock = new();
        private readonly Mock<ICacheService> cacheServiceMock = new();
        private readonly Mock<ILogger<ReviewService>> loggerMock = new();
        private readonly Mock<IGenaricRepo<Booking>> bookingRepositoryMock = new();
        private readonly Mock<IGenaricRepo<ProviderProfile>> providerRepositoryMock = new();
        private readonly Mock<IGenaricRepo<Review>> reviewRepositoryMock = new();

        private readonly ReviewService sut;

        private static readonly Guid BookingId = Guid.NewGuid();
        private static readonly Guid ProviderProfileId = Guid.NewGuid();
        private const string PatientId = "patient-user";
        private const string ProviderUserId = "provider-user";

        public ReviewServiceTest()
        {
            unitOfWorkMock.Setup(u => u.Repository<Booking>()).Returns(bookingRepositoryMock.Object);
            unitOfWorkMock.Setup(u => u.Repository<ProviderProfile>()).Returns(providerRepositoryMock.Object);
            unitOfWorkMock.Setup(u => u.Repository<Review>()).Returns(reviewRepositoryMock.Object);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync()).ReturnsAsync(1);

            reviewRepositoryMock
                .Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Review>>()))
                .ReturnsAsync(new List<Review>());

            sut = new ReviewService(
                unitOfWorkMock.Object,
                mapperMock.Object,
                cacheServiceMock.Object,
                loggerMock.Object);
        }

        private static Booking CreateBooking(BookingStatus status = BookingStatus.Completed, string userId = PatientId)
        {
            return new Booking
            {
                Id = BookingId,
                UserId = userId,
                ProviderProfileId = ProviderProfileId,
                Status = status,
                BookingDate = DateTime.UtcNow.AddDays(-1)
            };
        }

        private static ProviderProfile CreateProvider()
        {
            return new ProviderProfile
            {
                Id = ProviderProfileId,
                userId = ProviderUserId,
                user = new AppUser { Id = ProviderUserId, UserName = "Provider Name" }
            };
        }

        private static AddReviewRequestDto CreateRequest()
        {
            return new AddReviewRequestDto
            {
                BookingId = BookingId,
                Rating = 5,
                Comment = "Excellent service and very professional."
            };
        }

        [Fact]
        public async Task AddReviewAsync_CompletedBooking_SavesReview()
        {
            var booking = CreateBooking();
            var provider = CreateProvider();
            bookingRepositoryMock.Setup(r => r.GetByIdAsync(It.IsAny<object[]>()))
                .ReturnsAsync(booking);
            providerRepositoryMock.Setup(r => r.GetByIdAsync(It.IsAny<object[]>()))
                .ReturnsAsync(provider);

            var result = await sut.AddReviewAsync(PatientId, CreateRequest());

            Assert.Equal(PatientId, result.PatientId);
            Assert.Equal(ProviderUserId, result.ProviderId);
            Assert.Equal(5m, result.Rating);
            reviewRepositoryMock.Verify(r => r.AddAsync(It.IsAny<Review>()), Times.Once);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Once);
        }

        [Fact]
        public async Task AddReviewAsync_NonCompletedBooking_ThrowsInvalidOperation()
        {
            var booking = CreateBooking(BookingStatus.Confirmed);
            bookingRepositoryMock.Setup(r => r.GetByIdAsync(It.IsAny<object[]>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<InvalidOperationException>(
                () => sut.AddReviewAsync(PatientId, CreateRequest()));

            reviewRepositoryMock.Verify(r => r.AddAsync(It.IsAny<Review>()), Times.Never);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task AddReviewAsync_BookingNotFound_ThrowsInvalidOperation()
        {
            bookingRepositoryMock.Setup(r => r.GetByIdAsync(It.IsAny<object[]>()))
                .ReturnsAsync((Booking)null);

            await Assert.ThrowsAsync<InvalidOperationException>(
                () => sut.AddReviewAsync(PatientId, CreateRequest()));

            reviewRepositoryMock.Verify(r => r.AddAsync(It.IsAny<Review>()), Times.Never);
        }

        [Fact]
        public async Task AddReviewAsync_AnotherPatientsBooking_ThrowsUnauthorized()
        {
            var booking = CreateBooking(BookingStatus.Completed, "other-patient");
            bookingRepositoryMock.Setup(r => r.GetByIdAsync(It.IsAny<object[]>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<UnauthorizedAccessException>(
                () => sut.AddReviewAsync(PatientId, CreateRequest()));

            reviewRepositoryMock.Verify(r => r.AddAsync(It.IsAny<Review>()), Times.Never);
        }

        [Fact]
        public async Task AddReviewAsync_InvalidRating_ThrowsArgument()
        {
            var request = CreateRequest();
            request.Rating = 6;

            await Assert.ThrowsAsync<ArgumentException>(
                () => sut.AddReviewAsync(PatientId, request));

            bookingRepositoryMock.Verify(r => r.GetByIdAsync(It.IsAny<object[]>()), Times.Never);
        }
    }
}
