using System;
using AutoMapper;
using MedLink.Application.DTOs.Common.BookingDTOs;
using MedLink.Application.DTOs.Common.NotificationDTOs;
using MedLink.Application.DTOs.Common.PaginatedDTOs;
using MedLink.Application.Exceptions;
using MedLink.Application.Interfaces.Common;
using MedLink.Application.Services.Common;
using MedLink.Domain.Entities.Common;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Provider;
using MedLink.Domain.Enums;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Moq;
using Xunit;

namespace MedLink.Test.Services
{
    public class PatientBookingServiceTest
    {
        private readonly Mock<IMapper> mapperMock = new();
        private readonly Mock<ILogger<PatientBookingService>> loggerMock = new();
        private readonly Mock<UserManager<AppUser>> userManagerMock;
        private readonly Mock<INotificationService> notificationServiceMock = new();
        private readonly Mock<ICacheService> cacheServiceMock = new();
        private readonly Mock<IUnitOfWork> unitOfWorkMock = new();
        private readonly Mock<IGenaricRepo<Booking>> bookingRepositoryMock = new();
        private readonly Mock<IGenaricRepo<ProviderProfile>> providerRepositoryMock = new();
        private readonly Mock<IGenaricRepo<ProviderAvailability>> availabilityRepositoryMock = new();

        private readonly PatientBookingService sut;

        private static readonly Guid ProviderId = Guid.NewGuid();
        private const string ProviderUserId = "provider-user";
        private const string PatientId = "patient-user";

        public PatientBookingServiceTest()
        {
            var storeMock = new Mock<IUserStore<AppUser>>();
            userManagerMock = new Mock<UserManager<AppUser>>(
                storeMock.Object, null!, null!, null!, null!, null!, null!, null!, null!);

            unitOfWorkMock.Setup(u => u.Repository<Booking>()).Returns(bookingRepositoryMock.Object);
            unitOfWorkMock.Setup(u => u.Repository<ProviderProfile>()).Returns(providerRepositoryMock.Object);
            unitOfWorkMock.Setup(u => u.Repository<ProviderAvailability>()).Returns(availabilityRepositoryMock.Object);
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>());
            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new List<Booking>());
            unitOfWorkMock.Setup(u => u.SaveChangesAsync()).ReturnsAsync(1);
            unitOfWorkMock.Setup(u => u.BeginTransactionAsync()).Returns(Task.CompletedTask);
            unitOfWorkMock.Setup(u => u.CommitTransactionAsync()).Returns(Task.CompletedTask);
            unitOfWorkMock.Setup(u => u.RollbackTransactionAsync()).Returns(Task.CompletedTask);

            cacheServiceMock.Setup(c => c.RemoveAsync(It.IsAny<string>())).Returns(Task.CompletedTask);

            mapperMock.Setup(m => m.Map<GetBookingDto>(It.IsAny<Booking>()))
                .Returns((Booking booking) => new GetBookingDto
                {
                    Id = booking.Id,
                    UserId = booking.UserId,
                    ProviderProfileId = booking.ProviderProfileId,
                    BookingDate = booking.BookingDate,
                    Status = booking.Status,
                    Notes = booking.Notes,
                    CreatedAt = booking.CreatedAt
                });
            mapperMock.Setup(m => m.Map<IReadOnlyList<GetBookingDto>>(It.IsAny<IReadOnlyList<Booking>>()))
                .Returns((IReadOnlyList<Booking> bookings) => bookings
                    .Select(booking => new GetBookingDto
                    {
                        Id = booking.Id,
                        UserId = booking.UserId,
                        ProviderProfileId = booking.ProviderProfileId,
                        BookingDate = booking.BookingDate,
                        Status = booking.Status,
                        Notes = booking.Notes,
                        CreatedAt = booking.CreatedAt
                    })
                    .ToList());

            cacheServiceMock.Setup(c => c.GetOrSetAsync<PaginatedResultDto<GetBookingDto>>(
                It.IsAny<string>(),
                It.IsAny<Func<Task<PaginatedResultDto<GetBookingDto>?>>>(),
                null,
                null))
                .Returns<string, Func<Task<PaginatedResultDto<GetBookingDto>?>>, TimeSpan?, TimeSpan?>(
                    (_, factory, _, _) => factory());

            userManagerMock.Setup(x => x.FindByIdAsync(It.IsAny<string>()))
                .ReturnsAsync((string id) => new AppUser { Id = id });
            userManagerMock.Setup(x => x.IsInRoleAsync(It.IsAny<AppUser>(), It.IsAny<string>()))
                .ReturnsAsync(false);

            sut = new PatientBookingService(
                unitOfWorkMock.Object,
                mapperMock.Object,
                notificationServiceMock.Object,
                userManagerMock.Object,
                cacheServiceMock.Object,
                loggerMock.Object);
        }

        private static ProviderProfile CreateApprovedProvider()
        {
            return new ProviderProfile
            {
                Id = ProviderId,
                userId = ProviderUserId,
                verificationStatus = VerificationStatus.Approved
            };
        }

        private static Booking CreatePendingBooking()
        {
            return new Booking
            {
                Id = Guid.NewGuid(),
                UserId = PatientId,
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1),
                Status = BookingStatus.Pending,
                ProviderProfile = CreateApprovedProvider()
            };
        }

        private static readonly Guid OtherProviderId = Guid.NewGuid();

        private static Booking CreateBooking(
            string userId = PatientId,
            DateTime? bookingDate = null,
            BookingStatus status = BookingStatus.Confirmed)
        {
            return new Booking
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                ProviderProfileId = ProviderId,
                BookingDate = bookingDate ?? DateTime.UtcNow.AddDays(1),
                Status = status,
                ProviderProfile = CreateApprovedProvider()
            };
        }

        // Makes the mocked repository behave like the real query pipeline so the
        // patient listing tests exercise the specification criteria and paging.
        private void SetupPatientBookings(IEnumerable<Booking> bookings)
        {
            var all = bookings.ToList();

            bookingRepositoryMock.Setup(r => r.CountAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((ISpecification<Booking> spec) => spec.Criteria is null
                    ? all.Count
                    : all.Count(spec.Criteria.Compile()));

            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((ISpecification<Booking> spec) => ApplySpecification(all, spec));
        }

        private static IReadOnlyList<Booking> ApplySpecification(
            IReadOnlyList<Booking> source,
            ISpecification<Booking> spec)
        {
            IQueryable<Booking> query = source.AsQueryable();

            if (spec.Criteria is not null)
                query = query.Where(spec.Criteria);

            IOrderedQueryable<Booking>? ordered = null;
            if (spec.OrderByDescending is not null)
                ordered = query.OrderByDescending(spec.OrderByDescending);
            else if (spec.OrderBy is not null)
                ordered = query.OrderBy(spec.OrderBy);

            if (ordered is not null)
            {
                if (spec.ThenByDescending is not null)
                    ordered = ordered.ThenByDescending(spec.ThenByDescending);
                query = ordered;
            }

            if (spec.IsPagingEnabled)
                query = query.Skip(spec.Skip).Take(spec.Take);

            return query.ToList();
        }

        [Fact]
        public async Task BookAsync_ApprovedProviderAvailableSlot_ReturnsPendingStatus()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
            notificationServiceMock.Verify(n => n.SendToUserAsync(PatientId, It.Is<CreateNotificationDto>(d => d.Title == "Booking Request Pending")), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(ProviderUserId, It.Is<CreateNotificationDto>(d => d.Title == "New Booking Request")), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.Is<CreateNotificationDto>(d => d.Title == "Booking Confirmed")), Times.Never);
        }

        [Fact]
        public async Task BookAsync_UnapprovedProvider_ThrowsBadRequest()
        {
            var provider = CreateApprovedProvider();
            provider.verificationStatus = VerificationStatus.Pending;

            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(provider);

            await Assert.ThrowsAsync<BadRequestException>(() => sut.BookAsync(dto, PatientId));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task BookAsync_ConflictingSlot_ThrowsConflict()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new Booking { Id = Guid.NewGuid(), Status = BookingStatus.Pending });

            await Assert.ThrowsAsync<ConflictException>(() => sut.BookAsync(dto, PatientId));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task BookAsync_RejectedBookingAtSameTimestamp_DoesNotBlockNewBooking()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            var rejectedBooking = new Booking
            {
                Id = Guid.NewGuid(),
                ProviderProfileId = ProviderId,
                BookingDate = dto.BookingDate,
                Status = BookingStatus.Rejected
            };

            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .Returns((ISpecification<Booking> specification) =>
                {
                    var matches = specification.Criteria == null
                        || specification.Criteria.Compile()(rejectedBooking);
                    return Task.FromResult(matches ? rejectedBooking : null);
                });

            // With the consistency fix, a rejected exact-timestamp booking is not a conflict.
            // The service still starts a transaction and creates a pending booking.
            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
        }

        [Fact]
        public async Task BookAsync_EmptyProviderId_ThrowsBadRequest()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = Guid.Empty,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            await Assert.ThrowsAsync<BadRequestException>(() => sut.BookAsync(dto, PatientId));
        }

        [Fact]
        public async Task BookAsync_DatabaseUniqueConflictWithEmptyEntries_ThrowsOriginalException()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            var dbException = new DbUpdateException(
                "duplicate",
                new Exception("IX_Bookings_ProviderProfileId_BookingDate duplicate"));
            unitOfWorkMock.Setup(u => u.SaveChangesAsync()).ThrowsAsync(dbException);

            await Assert.ThrowsAsync<DbUpdateException>(() => sut.BookAsync(dto, PatientId));
            unitOfWorkMock.Verify(u => u.RollbackTransactionAsync(), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task BookAsync_UnrelatedDatabaseFailure_ThrowsOriginalException()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            var dbException = new DbUpdateException("unrelated", new Exception("some other failure"));
            unitOfWorkMock.Setup(u => u.SaveChangesAsync()).ThrowsAsync(dbException);

            var thrown = await Assert.ThrowsAsync<DbUpdateException>(() => sut.BookAsync(dto, PatientId));
            Assert.Same(dbException, thrown);
        }

        [Fact]
        public async Task BookAsync_NotificationFailureAfterCommit_StillReturnsPendingBooking()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            notificationServiceMock.Setup(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()))
                .ThrowsAsync(new Exception("signalr down"));

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
        }

        [Fact]
        public async Task CancelMyBookingAsync_ConcurrencyConflict_ThrowsConflictAndDoesNotNotify()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task CancelMyBookingAsync_CompletedBooking_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Completed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task CancelMyBookingAsync_RejectedBooking_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Rejected;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));
        }

        [Fact]
        public async Task CancelMyBookingAsync_CancelledBooking_ThrowsConflictAndNoNotifications()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Cancelled;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task BookAsync_PatientNotificationFailure_DoesNotPreventProviderNotification()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            notificationServiceMock
                .Setup(n => n.SendToUserAsync(PatientId, It.IsAny<CreateNotificationDto>()))
                .ThrowsAsync(new Exception("patient notification delivery failed"));
            notificationServiceMock
                .Setup(n => n.SendToUserAsync(ProviderUserId, It.IsAny<CreateNotificationDto>()))
                .Returns(Task.CompletedTask);

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
            notificationServiceMock.Verify(n => n.SendToUserAsync(PatientId, It.IsAny<CreateNotificationDto>()), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(ProviderUserId, It.IsAny<CreateNotificationDto>()), Times.Once);
        }

        [Fact]
        public async Task CancelMyBookingAsync_PatientNotificationFailure_DoesNotPreventProviderNotification()
        {
            var booking = CreateBooking(userId: PatientId, bookingDate: DateTime.UtcNow.AddDays(2), status: BookingStatus.Confirmed);
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            notificationServiceMock
                .Setup(n => n.SendToUserAsync(PatientId, It.IsAny<CreateNotificationDto>()))
                .ThrowsAsync(new Exception("patient notification delivery failed"));
            notificationServiceMock
                .Setup(n => n.SendToUserAsync(ProviderUserId, It.IsAny<CreateNotificationDto>()))
                .Returns(Task.CompletedTask);

            await sut.CancelMyBookingAsync(booking.Id, PatientId);

            notificationServiceMock.Verify(n => n.SendToUserAsync(PatientId, It.IsAny<CreateNotificationDto>()), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(ProviderUserId, It.IsAny<CreateNotificationDto>()), Times.Once);
        }

        [Fact]
        public async Task UpdateMyBookingNotesAsync_NullNotes_PreservesExistingNotes()
        {
            var booking = CreatePendingBooking();
            booking.UserId = PatientId;
            booking.Notes = "existing note";
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await sut.UpdateMyBookingNotesAsync(booking.Id, new UpdateBookingDto { Notes = null }, PatientId);

            Assert.Equal("existing note", booking.Notes);
        }

        [Fact]
        public async Task GetMyBookingByIdAsync_AnotherPatientsBooking_ThrowsForbidden()
        {
            var booking = CreatePendingBooking();
            booking.UserId = "other-patient";
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.GetMyBookingByIdAsync(booking.Id, PatientId));
        }

        [Fact]
        public async Task ExpireOverdueBookingsAsync_ExpiredPendingBooking_BecomesExpired()
        {
            var booking = CreatePendingBooking();
            booking.CreatedAt = DateTime.UtcNow.AddHours(-9);
            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new List<Booking> { booking });

            var expiredCount = await sut.ExpireOverdueBookingsAsync();

            Assert.Equal(1, expiredCount);
            Assert.Equal(BookingStatus.Expired, booking.Status);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Once);
        }

        [Fact]
        public async Task BookAsync_ExpiredPendingSlot_DoesNotBlockNewBooking()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());

            var expiredBooking = new Booking
            {
                Id = Guid.NewGuid(),
                ProviderProfileId = ProviderId,
                BookingDate = dto.BookingDate,
                Status = BookingStatus.Pending,
                CreatedAt = DateTime.UtcNow.AddHours(-9)
            };

            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new List<Booking> { expiredBooking });

            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .Returns((ISpecification<Booking> specification) =>
                {
                    var matches = specification.Criteria == null
                        || specification.Criteria.Compile()(expiredBooking);
                    return Task.FromResult(matches ? expiredBooking : null);
                });

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
        }

        [Fact]
        public async Task CheckAvailabilityAsync_ExpiredPendingSlot_IsAvailable()
        {
            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());

            var expiredBooking = new Booking
            {
                Id = Guid.NewGuid(),
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1),
                Status = BookingStatus.Pending,
                CreatedAt = DateTime.UtcNow.AddHours(-9)
            };

            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .Returns((ISpecification<Booking> specification) =>
                {
                    var matches = specification.Criteria == null
                        || specification.Criteria.Compile()(expiredBooking);
                    return Task.FromResult(matches ? expiredBooking : null);
                });

            var result = await sut.CheckAvailabilityAsync(ProviderId, expiredBooking.BookingDate);

            Assert.True(result);
        }

        [Fact]
        public async Task ExpireOverdueBookingsAsync_DoesNotAffectConfirmedBooking()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            booking.CreatedAt = DateTime.UtcNow.AddHours(-9);
            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new List<Booking>());

            var expiredCount = await sut.ExpireOverdueBookingsAsync();

            Assert.Equal(0, expiredCount);
            Assert.Equal(BookingStatus.Confirmed, booking.Status);
        }

        [Fact]
        public async Task ExpireOverdueBookingsAsync_ConcurrentApprovalWins_DoesNotOverwriteConfirmedBooking()
        {
            var booking = CreatePendingBooking();
            booking.CreatedAt = DateTime.UtcNow.AddHours(-9);
            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new List<Booking> { booking });
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            var expiredCount = await sut.ExpireOverdueBookingsAsync();

            Assert.Equal(0, expiredCount);
            Assert.Equal(BookingStatus.Pending, booking.Status);
        }

        [Fact]
        public async Task CancelMyBookingAsync_ExpiredBooking_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Expired;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));
        }

        [Fact]
        public async Task BookAsync_FailedExpirationThenSuccessfulRetry_ReturnsPendingStatus()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            var overdueBooking = CreatePendingBooking();
            overdueBooking.CreatedAt = DateTime.UtcNow.AddHours(-9);
            overdueBooking.BookingDate = dto.BookingDate;

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());

            int getAllCallCount = 0;
            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(() =>
                {
                    getAllCallCount++;
                    return getAllCallCount == 1
                        ? new List<Booking> { overdueBooking }
                        : new List<Booking>();
                });

            int findCallCount = 0;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(() =>
                {
                    findCallCount++;
                    return findCallCount == 1 ? overdueBooking : null;
                });

            int saveCallCount = 0;
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .Returns(() =>
                {
                    saveCallCount++;
                    if (saveCallCount == 1)
                        throw new DbUpdateConcurrencyException("concurrency conflict");

                    return Task.FromResult(1);
                });

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
            Assert.True(saveCallCount >= 2);
        }

        [Fact]
        public async Task BookAsync_FailedExpirationRemainsSlotBlocking_ThrowsConflict()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            var overdueBooking = CreatePendingBooking();
            overdueBooking.CreatedAt = DateTime.UtcNow.AddHours(-9);
            overdueBooking.BookingDate = dto.BookingDate;

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());

            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new List<Booking> { overdueBooking });

            int findCallCount = 0;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(() =>
                {
                    findCallCount++;
                    return overdueBooking;
                });

            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            await Assert.ThrowsAsync<ConflictException>(() => sut.BookAsync(dto, PatientId));
        }

        [Fact]
        public async Task BookAsync_NeverConfiguredAvailability_AllowsBooking()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.UtcNow.AddDays(1)
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>());

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
        }

        [Fact]
        public async Task BookAsync_ConfiguredAvailabilityInsideInterval_AllowsBooking()
        {
            var bookingDate = DateTime.UtcNow.Date.AddDays(1).AddHours(10);
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = bookingDate
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>
                {
                    new ProviderAvailability { ProviderProfileId = ProviderId, DayOfWeek = bookingDate.DayOfWeek, StartTime = TimeSpan.FromHours(9), EndTime = TimeSpan.FromHours(12) }
                });

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(BookingStatus.Pending, result.Status);
        }

        [Fact]
        public async Task BookAsync_ConfiguredAvailabilityOutsideInterval_ThrowsConflict()
        {
            var bookingDate = DateTime.UtcNow.Date.AddDays(1).AddHours(14);
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = bookingDate
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>
                {
                    new ProviderAvailability { ProviderProfileId = ProviderId, DayOfWeek = bookingDate.DayOfWeek, StartTime = TimeSpan.FromHours(9), EndTime = TimeSpan.FromHours(12) }
                });

            await Assert.ThrowsAsync<ConflictException>(() => sut.BookAsync(dto, PatientId));
        }

        [Fact]
        public async Task BookAsync_ConfiguredAvailabilityDayOff_ThrowsConflict()
        {
            var bookingDate = DateTime.UtcNow.Date.AddDays(1).AddHours(10);
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = bookingDate
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>
                {
                    new ProviderAvailability { ProviderProfileId = ProviderId, DayOfWeek = (DayOfWeek)(((int)bookingDate.DayOfWeek + 1) % 7), StartTime = TimeSpan.FromHours(9), EndTime = TimeSpan.FromHours(12) }
                });

            await Assert.ThrowsAsync<ConflictException>(() => sut.BookAsync(dto, PatientId));
        }

        [Fact]
        public async Task BookAsync_ConfiguredAvailabilityWithConflictingBooking_ThrowsConflict()
        {
            var bookingDate = DateTime.UtcNow.Date.AddDays(1).AddHours(10);
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = bookingDate
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>
                {
                    new ProviderAvailability { ProviderProfileId = ProviderId, DayOfWeek = bookingDate.DayOfWeek, StartTime = TimeSpan.FromHours(9), EndTime = TimeSpan.FromHours(12) }
                });
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(CreatePendingBooking());

            await Assert.ThrowsAsync<ConflictException>(() => sut.BookAsync(dto, PatientId));
        }

        [Fact]
        public async Task BookAsync_UtcBookingDate_IsStoredUnchanged()
        {
            var bookingDate = new DateTime(2030, 1, 2, 10, 0, 0, DateTimeKind.Utc);
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = bookingDate
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(DateTimeKind.Utc, result.BookingDate.Kind);
            Assert.Equal(bookingDate, result.BookingDate);
        }

        [Fact]
        public async Task BookAsync_LocalBookingDate_IsConvertedToUtcOnceAndMatchesAvailability()
        {
            // Availability is configured in UTC components. A Local-kind value
            // for the same instant must still be accepted and stored as UTC.
            var utcBookingDate = new DateTime(2030, 1, 2, 10, 0, 0, DateTimeKind.Utc);
            var localBookingDate = utcBookingDate.ToLocalTime();
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = localBookingDate
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>
                {
                    new ProviderAvailability
                    {
                        ProviderProfileId = ProviderId,
                        DayOfWeek = utcBookingDate.DayOfWeek,
                        StartTime = TimeSpan.FromHours(9),
                        EndTime = TimeSpan.FromHours(12)
                    }
                });

            var result = await sut.BookAsync(dto, PatientId);

            Assert.Equal(DateTimeKind.Utc, result.BookingDate.Kind);
            Assert.Equal(utcBookingDate.Ticks, result.BookingDate.Ticks);
        }

        [Fact]
        public async Task CheckAvailabilityAsync_LocalBookingDate_UsesSameUtcInterpretation()
        {
            var utcBookingDate = new DateTime(2030, 1, 2, 10, 0, 0, DateTimeKind.Utc);
            var localBookingDate = utcBookingDate.ToLocalTime();

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);
            availabilityRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<ProviderAvailability>>()))
                .ReturnsAsync(new List<ProviderAvailability>
                {
                    new ProviderAvailability
                    {
                        ProviderProfileId = ProviderId,
                        DayOfWeek = utcBookingDate.DayOfWeek,
                        StartTime = TimeSpan.FromHours(9),
                        EndTime = TimeSpan.FromHours(12)
                    }
                });

            var available = await sut.CheckAvailabilityAsync(ProviderId, localBookingDate);

            Assert.True(available);
        }

        [Fact]
        public async Task BookAsync_UnspecifiedBookingDate_ThrowsBadRequest()
        {
            var dto = new CreateBookingDto
            {
                ProviderProfileId = ProviderId,
                BookingDate = DateTime.SpecifyKind(DateTime.UtcNow.AddDays(1), DateTimeKind.Unspecified)
            };

            await Assert.ThrowsAsync<BadRequestException>(() => sut.BookAsync(dto, PatientId));

            bookingRepositoryMock.Verify(r => r.AddAsync(It.IsAny<Booking>()), Times.Never);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task CheckAvailabilityAsync_UnspecifiedBookingDate_ThrowsBadRequest()
        {
            var bookingDate = DateTime.SpecifyKind(DateTime.UtcNow.AddDays(1), DateTimeKind.Unspecified);

            await Assert.ThrowsAsync<BadRequestException>(() => sut.CheckAvailabilityAsync(ProviderId, bookingDate));
        }

        // ----- Get My Bookings: date filters -----

        [Fact]
        public async Task GetMyBookingsAsync_FilterToday_ReturnsOnlyTodaysBookings()
        {
            var today = DateTime.UtcNow.Date;
            var todayBooking = CreateBooking(bookingDate: today.AddHours(10));
            var tomorrowBooking = CreateBooking(bookingDate: today.AddDays(1).AddHours(10));
            SetupPatientBookings(new[] { todayBooking, tomorrowBooking });

            var result = await sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "today");

            Assert.Single(result.Data);
            Assert.Equal(todayBooking.Id, result.Data[0].Id);
            Assert.Equal(1, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterToday_ExcludesBookingsOutsideToday()
        {
            var today = DateTime.UtcNow.Date;
            var todayBooking = CreateBooking(bookingDate: today.AddHours(9));
            var yesterdayBooking = CreateBooking(bookingDate: today.AddDays(-1).AddHours(9));
            var tomorrowBooking = CreateBooking(bookingDate: today.AddDays(1).AddHours(9));
            SetupPatientBookings(new[] { todayBooking, yesterdayBooking, tomorrowBooking });

            var result = await sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "today");

            var returnedIds = result.Data.Select(d => d.Id).ToList();
            Assert.Contains(todayBooking.Id, returnedIds);
            Assert.DoesNotContain(yesterdayBooking.Id, returnedIds);
            Assert.DoesNotContain(tomorrowBooking.Id, returnedIds);
            Assert.Equal(1, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterToday_ExcludesAnotherPatientsBookings()
        {
            var own = CreateBooking(bookingDate: DateTime.UtcNow.Date.AddHours(9));
            var otherPatientsBooking = CreateBooking(userId: "someone-else", bookingDate: DateTime.UtcNow.Date.AddHours(9));
            SetupPatientBookings(new[] { own, otherPatientsBooking });

            var result = await sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "today");

            Assert.Single(result.Data);
            Assert.Equal(own.Id, result.Data[0].Id);
            Assert.Equal(1, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterToday_PaginationWorks()
        {
            var today = DateTime.UtcNow.Date;
            var bookings = Enumerable.Range(0, 3)
                .Select(i => CreateBooking(bookingDate: today.AddHours(8).AddMinutes(i)))
                .ToList();
            SetupPatientBookings(bookings);

            var firstPage = await sut.GetMyBookingsAsync(PatientId, 1, 2, filter: "today");
            var secondPage = await sut.GetMyBookingsAsync(PatientId, 2, 2, filter: "today");

            Assert.Equal(3, firstPage.TotalCount);
            Assert.Equal(2, firstPage.Data.Count);
            Assert.Equal(1, secondPage.Data.Count);
            Assert.Empty(firstPage.Data.Select(d => d.Id).Intersect(secondPage.Data.Select(d => d.Id)));
        }

        [Fact]
        public async Task GetMyBookingsAsync_UnsupportedFilter_ThrowsBadRequest()
        {
            await Assert.ThrowsAsync<BadRequestException>(() => sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "week"));
        }

        // ----- Get My Bookings: next 7 days filter -----

        [Fact]
        public async Task GetMyBookingsAsync_FilterNext7Days_IncludesTodayAndWithinSevenDays()
        {
            var now = DateTime.UtcNow;
            var todayBooking = CreateBooking(bookingDate: now.Date);
            var inThreeDaysBooking = CreateBooking(bookingDate: now.AddDays(3));
            var beyondSevenDaysBooking = CreateBooking(bookingDate: now.AddDays(10));
            SetupPatientBookings(new[] { todayBooking, inThreeDaysBooking, beyondSevenDaysBooking });

            var result = await sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "next7days");

            var returnedIds = result.Data.Select(d => d.Id).ToList();
            Assert.Contains(todayBooking.Id, returnedIds);
            Assert.Contains(inThreeDaysBooking.Id, returnedIds);
            Assert.DoesNotContain(beyondSevenDaysBooking.Id, returnedIds);
            Assert.Equal(2, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterNext7Days_ExcludesBeyondSeventhDay()
        {
            var now = DateTime.UtcNow;
            var withinSixDays = CreateBooking(bookingDate: now.AddDays(6));
            var beyondSeventhDay = CreateBooking(bookingDate: now.AddDays(8));
            SetupPatientBookings(new[] { withinSixDays, beyondSeventhDay });

            var result = await sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "next7days");

            var returnedIds = result.Data.Select(d => d.Id).ToList();
            Assert.Contains(withinSixDays.Id, returnedIds);
            Assert.DoesNotContain(beyondSeventhDay.Id, returnedIds);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterNext7Days_ExcludesBookingsBeforeCurrentDay()
        {
            var now = DateTime.UtcNow;
            var pastBooking = CreateBooking(bookingDate: now.AddDays(-5));
            var upcomingBooking = CreateBooking(bookingDate: now.AddDays(2));
            SetupPatientBookings(new[] { pastBooking, upcomingBooking });

            var result = await sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "next7days");

            var returnedIds = result.Data.Select(d => d.Id).ToList();
            Assert.DoesNotContain(pastBooking.Id, returnedIds);
            Assert.Contains(upcomingBooking.Id, returnedIds);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterNext7Days_ExcludesAnotherPatientsBookings()
        {
            var own = CreateBooking(bookingDate: DateTime.UtcNow.AddDays(2));
            var otherPatientsBooking = CreateBooking(userId: "someone-else", bookingDate: DateTime.UtcNow.AddDays(2));
            SetupPatientBookings(new[] { own, otherPatientsBooking });

            var result = await sut.GetMyBookingsAsync(PatientId, 1, 10, filter: "next7days");

            Assert.Single(result.Data);
            Assert.Equal(own.Id, result.Data[0].Id);
            Assert.Equal(1, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterNext7Days_PaginationAndTotalCountAreCorrect()
        {
            var now = DateTime.UtcNow;
            var bookings = Enumerable.Range(0, 5)
                .Select(i => CreateBooking(bookingDate: now.AddDays(1).AddMinutes(i)))
                .ToList();
            SetupPatientBookings(bookings);

            var result = await sut.GetMyBookingsAsync(PatientId, 2, 2, filter: "next7days");

            Assert.Equal(5, result.TotalCount);
            Assert.Equal(2, result.Data.Count);
            Assert.Equal(2, result.PageNumber);
            Assert.Equal(2, result.PageSize);
        }

        // ----- Patient cancellation: 24 hour rule -----

        [Fact]
        public async Task CancelMyBookingAsync_MoreThan24HoursRemaining_AllowsCancellation()
        {
            var booking = CreateBooking(userId: PatientId, bookingDate: DateTime.UtcNow.AddDays(2), status: BookingStatus.Confirmed);
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await sut.CancelMyBookingAsync(booking.Id, PatientId);

            Assert.Equal(BookingStatus.Cancelled, booking.Status);
            bookingRepositoryMock.Verify(r => r.Update(booking), Times.Once);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(PatientId, It.Is<CreateNotificationDto>(d => d.Title == "Booking Cancelled")), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(ProviderUserId, It.Is<CreateNotificationDto>(d => d.Title == "Booking Cancelled")), Times.Once);
            cacheServiceMock.Verify(c => c.RemoveAsync(It.IsAny<string>()), Times.Exactly(3));
            cacheServiceMock.Verify(c => c.RemoveAsync($"Get_MyBookings_userId:{PatientId}"), Times.Once);
        }

        [Fact]
        public async Task CancelMyBookingAsync_LessThan24HoursRemaining_ThrowsConflictWithoutMutating()
        {
            var booking = CreateBooking(userId: PatientId, bookingDate: DateTime.UtcNow.AddHours(2), status: BookingStatus.Confirmed);
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));

            Assert.Equal(BookingStatus.Confirmed, booking.Status);
            bookingRepositoryMock.Verify(r => r.Update(It.IsAny<Booking>()), Times.Never);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
            cacheServiceMock.Verify(c => c.RemoveAsync(It.IsAny<string>()), Times.Never);
        }

        [Fact]
        public async Task CancelMyBookingAsync_PastBooking_ThrowsConflictWithoutMutating()
        {
            var booking = CreateBooking(userId: PatientId, bookingDate: DateTime.UtcNow.AddDays(-1), status: BookingStatus.Confirmed);
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));

            Assert.Equal(BookingStatus.Confirmed, booking.Status);
            bookingRepositoryMock.Verify(r => r.Update(It.IsAny<Booking>()), Times.Never);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task CancelMyBookingAsync_AnotherPatientsBooking_ThrowsForbidden()
        {
            var booking = CreateBooking(userId: "someone-else", status: BookingStatus.Confirmed);
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.CancelMyBookingAsync(booking.Id, PatientId));

            Assert.Equal(BookingStatus.Confirmed, booking.Status);
            bookingRepositoryMock.Verify(r => r.Update(It.IsAny<Booking>()), Times.Never);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }
    }
}
