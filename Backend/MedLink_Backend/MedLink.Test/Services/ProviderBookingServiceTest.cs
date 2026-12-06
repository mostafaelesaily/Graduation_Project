using System;
using AutoMapper;
using MedLink.Application.DTOs.Common.BookingDTOs;
using MedLink.Application.DTOs.Common.NotificationDTOs;
using MedLink.Application.DTOs.Common.PaginatedDTOs;
using MedLink.Application.Exceptions;
using MedLink.Application.Interfaces.Common;
using MedLink.Application.Services.Common;
using MedLink.Application.Specifications.ProviderProfiles;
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
    public class ProviderBookingServiceTest
    {
        private readonly Mock<IMapper> mapperMock = new();
        private readonly Mock<ILogger<ProviderBookingService>> loggerMock = new();
        private readonly Mock<UserManager<AppUser>> userManagerMock;
        private readonly Mock<INotificationService> notificationServiceMock = new();
        private readonly Mock<ICacheService> cacheServiceMock = new();
        private readonly Mock<IUnitOfWork> unitOfWorkMock = new();
        private readonly Mock<IGenaricRepo<Booking>> bookingRepositoryMock = new();
        private readonly Mock<IGenaricRepo<ProviderProfile>> providerRepositoryMock = new();

        private readonly ProviderBookingService sut;

        private static readonly Guid ProviderId = Guid.NewGuid();
        private const string ProviderUserId = "provider-user";
        private const string PatientId = "patient-user";

        public ProviderBookingServiceTest()
        {
            var storeMock = new Mock<IUserStore<AppUser>>();
            userManagerMock = new Mock<UserManager<AppUser>>(
                storeMock.Object, null!, null!, null!, null!, null!, null!, null!, null!);

            unitOfWorkMock.Setup(u => u.Repository<Booking>()).Returns(bookingRepositoryMock.Object);
            unitOfWorkMock.Setup(u => u.Repository<ProviderProfile>()).Returns(providerRepositoryMock.Object);
            bookingRepositoryMock.Setup(r => r.GetAllAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(new List<Booking>());
            unitOfWorkMock.Setup(u => u.SaveChangesAsync()).ReturnsAsync(1);
            unitOfWorkMock.Setup(u => u.BeginTransactionAsync()).Returns(Task.CompletedTask);
            unitOfWorkMock.Setup(u => u.CommitTransactionAsync()).Returns(Task.CompletedTask);
            unitOfWorkMock.Setup(u => u.RollbackTransactionAsync()).Returns(Task.CompletedTask);

            cacheServiceMock.Setup(c => c.RemoveAsync(It.IsAny<string>())).Returns(Task.CompletedTask);
            // GetOrSetAsync just invokes the factory directly, bypassing the real cache,
            // which is enough to exercise ProviderBookingService's own logic in isolation.
            cacheServiceMock
                .Setup(c => c.GetOrSetAsync<PaginatedResultDto<GetBookingDto>>(
                    It.IsAny<string>(),
                    It.IsAny<Func<Task<PaginatedResultDto<GetBookingDto>?>>>(),
                    null,
                    null))
                .Returns<string, Func<Task<PaginatedResultDto<GetBookingDto>?>>, TimeSpan?, TimeSpan?>(
                    (_, factory, _, _) => factory());
            cacheServiceMock
                .Setup(c => c.GetOrSetAsync<ProviderBookingStatisticsDto>(
                    It.IsAny<string>(),
                    It.IsAny<Func<Task<ProviderBookingStatisticsDto?>>>(),
                    null,
                    null))
                .Returns<string, Func<Task<ProviderBookingStatisticsDto?>>, TimeSpan?, TimeSpan?>(
                    (_, factory, _, _) => factory());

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

            userManagerMock.Setup(x => x.FindByIdAsync(It.IsAny<string>()))
                .ReturnsAsync((string id) => new AppUser { Id = id });
            userManagerMock.Setup(x => x.IsInRoleAsync(It.IsAny<AppUser>(), It.IsAny<string>()))
                .ReturnsAsync(false);

            sut = new ProviderBookingService(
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
            Guid? providerProfileId = null,
            string userId = PatientId,
            DateTime? bookingDate = null,
            string? userName = null,
            string? phoneNumber = null,
            string? email = null,
            BookingStatus status = BookingStatus.Confirmed)
        {
            return new Booking
            {
                Id = Guid.NewGuid(),
                UserId = userId,
                ProviderProfileId = providerProfileId ?? ProviderId,
                BookingDate = bookingDate ?? DateTime.UtcNow.AddDays(1),
                Status = status,
                User = new AppUser
                {
                    Id = userId,
                    UserName = userName,
                    PhoneNumber = phoneNumber,
                    Email = email
                },
                ProviderProfile = CreateApprovedProvider()
            };
        }

        // Makes the mocked repositories behave like the real query pipeline:
        // the specification criteria are evaluated against the in-memory set, and
        // paging is applied last. This lets the listing tests assert real filtering
        // behaviour instead of only asserting that a specification was passed.
        private void SetupProviderBookings(IEnumerable<Booking> bookings)
        {
            var all = bookings.ToList();

            providerRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<ProviderProfile>>()))
                .ReturnsAsync(CreateApprovedProvider());
            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(CreateApprovedProvider());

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
        public async Task ApproveBookingAsync_OwningProvider_PersistsConfirmedAndNotifiesPatient()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            var result = await sut.ApproveBookingAsync(booking.Id, ProviderUserId);

            Assert.Equal(BookingStatus.Confirmed, result.Status);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(PatientId, It.Is<CreateNotificationDto>(d => d.Title == "Booking Confirmed")), Times.Once);
        }

        [Fact]
        public async Task ApproveBookingAsync_NonOwner_ThrowsForbidden()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.ApproveBookingAsync(booking.Id, "other-provider"));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task ApproveBookingAsync_PatientCannotApprove()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.ApproveBookingAsync(booking.Id, PatientId));
        }

        [Fact]
        public async Task ApproveBookingAsync_AlreadyConfirmed_DoesNotNotify()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.ApproveBookingAsync(booking.Id, ProviderUserId));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task RejectBookingAsync_OwningProvider_PersistsRejectedAndNotifiesPatient()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await sut.RejectBookingAsync(booking.Id, ProviderUserId);

            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Once);
            notificationServiceMock.Verify(n => n.SendToUserAsync(PatientId, It.Is<CreateNotificationDto>(d => d.Title == "Booking Rejected")), Times.Once);
        }

        [Fact]
        public async Task RejectBookingAsync_NonOwner_ThrowsForbidden()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.RejectBookingAsync(booking.Id, "other-provider"));
        }

        [Fact]
        public async Task ApproveBookingAsync_NotificationFailureAfterCommit_StillReturnsConfirmedBooking()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);
            notificationServiceMock.Setup(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()))
                .ThrowsAsync(new Exception("signalr down"));

            var result = await sut.ApproveBookingAsync(booking.Id, ProviderUserId);

            Assert.Equal(BookingStatus.Confirmed, result.Status);
        }

        [Fact]
        public async Task ApproveBookingAsync_ConcurrencyConflict_ThrowsConflictAndDoesNotNotify()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            await Assert.ThrowsAsync<ConflictException>(() => sut.ApproveBookingAsync(booking.Id, ProviderUserId));
            unitOfWorkMock.Verify(u => u.RollbackTransactionAsync(), Times.Never);
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task RejectBookingAsync_ConcurrencyConflict_ThrowsConflictAndDoesNotNotify()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            await Assert.ThrowsAsync<ConflictException>(() => sut.RejectBookingAsync(booking.Id, ProviderUserId));
            notificationServiceMock.Verify(n => n.SendToUserAsync(It.IsAny<string>(), It.IsAny<CreateNotificationDto>()), Times.Never);
        }

        [Fact]
        public async Task GetBookingsByProviderIdAsync_AnotherProvidersBookings_ThrowsForbidden()
        {
            var otherProvider = new ProviderProfile
            {
                Id = ProviderId,
                userId = "other-provider",
                verificationStatus = VerificationStatus.Approved
            };

            providerRepositoryMock.Setup(r => r.GetByIdAsync(ProviderId))
                .ReturnsAsync(otherProvider);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.GetBookingsByProviderIdAsync(ProviderId, PatientId, 1, 10));
        }

        [Fact]
        public async Task ApproveBookingAsync_BeforeDeadline_BecomesConfirmed()
        {
            var booking = CreatePendingBooking();
            booking.CreatedAt = DateTime.UtcNow;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            var result = await sut.ApproveBookingAsync(booking.Id, ProviderUserId);

            Assert.Equal(BookingStatus.Confirmed, result.Status);
        }

        [Fact]
        public async Task ApproveBookingAsync_AfterDeadline_ThrowsConflictAndMarksExpired()
        {
            var booking = CreatePendingBooking();
            booking.CreatedAt = DateTime.UtcNow.AddHours(-9);
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.ApproveBookingAsync(booking.Id, ProviderUserId));
            Assert.Equal(BookingStatus.Expired, booking.Status);
        }

        [Fact]
        public async Task ApproveBookingAsync_ConcurrencyConflict_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            await Assert.ThrowsAsync<ConflictException>(() => sut.ApproveBookingAsync(booking.Id, ProviderUserId));
        }

        [Fact]
        public async Task GetBookingByIdAsync_NonOwner_ThrowsForbidden()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.GetBookingByIdAsync(booking.Id, "other-provider"));
        }

        [Fact]
        public async Task CompleteBookingAsync_OwningProvider_PersistsCompleted()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            var result = await sut.CompleteBookingAsync(booking.Id, ProviderUserId);

            Assert.Equal(BookingStatus.Completed, result.Status);
            Assert.Equal(BookingStatus.Completed, booking.Status);
            bookingRepositoryMock.Verify(r => r.Update(booking), Times.Once);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Once);
        }

        [Fact]
        public async Task CompleteBookingAsync_BookingNotFound_ThrowsNotFound()
        {
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            await Assert.ThrowsAsync<NotFoundException>(() => sut.CompleteBookingAsync(Guid.NewGuid(), ProviderUserId));
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task CompleteBookingAsync_NonOwner_ThrowsForbidden()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.CompleteBookingAsync(booking.Id, "other-provider"));
            Assert.Equal(BookingStatus.Confirmed, booking.Status);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task CompleteBookingAsync_NotConfirmed_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CompleteBookingAsync(booking.Id, ProviderUserId));
            Assert.Equal(BookingStatus.Pending, booking.Status);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task CompleteBookingAsync_ConcurrencyConflict_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            await Assert.ThrowsAsync<ConflictException>(() => sut.CompleteBookingAsync(booking.Id, ProviderUserId));
        }

        [Fact]
        public async Task CancelBookingAsync_OwningProvider_PersistsCancelled()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await sut.CancelBookingAsync(booking.Id, ProviderUserId);

            Assert.Equal(BookingStatus.Cancelled, booking.Status);
            bookingRepositoryMock.Verify(r => r.Update(booking), Times.Once);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Once);
            notificationServiceMock.Verify(
                n => n.SendToUserAsync(PatientId, It.Is<CreateNotificationDto>(d => d.Title == "Booking Cancelled")),
                Times.Once);
        }

        [Fact]
        public async Task CancelBookingAsync_BookingNotFound_ThrowsNotFound()
        {
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync((Booking)null);

            await Assert.ThrowsAsync<NotFoundException>(() => sut.CancelBookingAsync(Guid.NewGuid(), ProviderUserId));
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task CancelBookingAsync_NonOwner_ThrowsForbidden()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ForbiddenException>(() => sut.CancelBookingAsync(booking.Id, "other-provider"));
            Assert.Equal(BookingStatus.Confirmed, booking.Status);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task CancelBookingAsync_InvalidStatus_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelBookingAsync(booking.Id, ProviderUserId));
            Assert.Equal(BookingStatus.Pending, booking.Status);
            unitOfWorkMock.Verify(u => u.SaveChangesAsync(), Times.Never);
        }

        [Fact]
        public async Task CancelBookingAsync_ConcurrencyConflict_ThrowsConflict()
        {
            var booking = CreatePendingBooking();
            booking.Status = BookingStatus.Confirmed;
            bookingRepositoryMock.Setup(r => r.FindAsync(It.IsAny<ISpecification<Booking>>()))
                .ReturnsAsync(booking);
            unitOfWorkMock.Setup(u => u.SaveChangesAsync())
                .ThrowsAsync(new DbUpdateConcurrencyException("concurrency conflict"));

            await Assert.ThrowsAsync<ConflictException>(() => sut.CancelBookingAsync(booking.Id, ProviderUserId));
        }

        // ----- Date filtering -----

        [Fact]
        public async Task GetMyBookingsAsync_FilterToday_ReturnsOnlyTodaysBookings()
        {
            var today = DateTime.UtcNow.Date;
            var todayBooking = CreateBooking(bookingDate: today.AddHours(10));
            var tomorrowBooking = CreateBooking(bookingDate: today.AddDays(1).AddHours(10));
            SetupProviderBookings(new[] { todayBooking, tomorrowBooking });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, filter: "today");

            Assert.Single(result.Data);
            Assert.Equal(todayBooking.Id, result.Data[0].Id);
            Assert.Equal(1, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_FilterNextSevenDays_ReturnsBookingsWithinSevenDays()
        {
            var now = DateTime.UtcNow;
            var within = CreateBooking(bookingDate: now.AddDays(3));
            var outside = CreateBooking(bookingDate: now.AddDays(10));
            SetupProviderBookings(new[] { within, outside });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, filter: "next7days");

            Assert.Single(result.Data);
            Assert.Equal(within.Id, result.Data[0].Id);
            Assert.Equal(1, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_DateRange_IncludesEntireFirstAndLastDay()
        {
            var atStart = CreateBooking(bookingDate: new DateTime(2030, 1, 2, 0, 0, 0));
            var atEnd = CreateBooking(bookingDate: new DateTime(2030, 1, 4, 23, 59, 59));
            var before = CreateBooking(bookingDate: new DateTime(2030, 1, 1, 23, 59, 59));
            var after = CreateBooking(bookingDate: new DateTime(2030, 1, 5, 0, 0, 0));
            SetupProviderBookings(new[] { atStart, atEnd, before, after });

            var result = await sut.GetMyBookingsAsync(
                ProviderUserId,
                1,
                10,
                startDate: new DateTime(2030, 1, 2),
                endDate: new DateTime(2030, 1, 4));

            var returnedIds = result.Data.Select(d => d.Id).ToList();
            Assert.Equal(2, result.TotalCount);
            Assert.Contains(atStart.Id, returnedIds);
            Assert.Contains(atEnd.Id, returnedIds);
            Assert.DoesNotContain(before.Id, returnedIds);
            Assert.DoesNotContain(after.Id, returnedIds);
        }

        [Fact]
        public async Task GetMyBookingsAsync_InvalidDateRange_ThrowsBadRequest()
        {
            SetupProviderBookings(Array.Empty<Booking>());

            await Assert.ThrowsAsync<BadRequestException>(() => sut.GetMyBookingsAsync(
                ProviderUserId,
                1,
                10,
                startDate: new DateTime(2030, 1, 5),
                endDate: new DateTime(2030, 1, 2)));
        }

        // ----- Search -----

        [Fact]
        public async Task GetMyBookingsAsync_SearchByFullPatientName_ReturnsMatchingBooking()
        {
            var match = CreateBooking(userName: "Ahmed Ali");
            var other = CreateBooking(userName: "Mona Hassan");
            SetupProviderBookings(new[] { match, other });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, search: "Ahmed Ali");

            Assert.Single(result.Data);
            Assert.Equal(match.Id, result.Data[0].Id);
        }

        [Fact]
        public async Task GetMyBookingsAsync_SearchByPartialPatientName_ReturnsMatchingBooking()
        {
            var match = CreateBooking(userName: "Ahmed Ali");
            var other = CreateBooking(userName: "Mona Hassan");
            SetupProviderBookings(new[] { match, other });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, search: "Ahme");

            Assert.Single(result.Data);
            Assert.Equal(match.Id, result.Data[0].Id);
        }

        [Fact]
        public async Task GetMyBookingsAsync_SearchByFullPhoneNumber_ReturnsMatchingBooking()
        {
            var match = CreateBooking(phoneNumber: "+201234567890");
            var other = CreateBooking(phoneNumber: "+209876543210");
            SetupProviderBookings(new[] { match, other });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, search: "+201234567890");

            Assert.Single(result.Data);
            Assert.Equal(match.Id, result.Data[0].Id);
        }

        [Fact]
        public async Task GetMyBookingsAsync_SearchByPartialPhoneNumber_ReturnsMatchingBooking()
        {
            var match = CreateBooking(phoneNumber: "+201234567890");
            var other = CreateBooking(phoneNumber: "+209876543210");
            SetupProviderBookings(new[] { match, other });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, search: "12345");

            Assert.Single(result.Data);
            Assert.Equal(match.Id, result.Data[0].Id);
        }

        [Fact]
        public async Task GetMyBookingsAsync_WhitespaceSearch_ReturnsAllBookings()
        {
            var first = CreateBooking(userName: "Ahmed Ali");
            var second = CreateBooking(userName: "Mona Hassan");
            SetupProviderBookings(new[] { first, second });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, search: "   ");

            Assert.Equal(2, result.TotalCount);
            Assert.Equal(2, result.Data.Count);
        }

        [Fact]
        public async Task GetMyBookingsAsync_Search_DoesNotReturnOtherProvidersBookings()
        {
            var own = CreateBooking(userName: "Ahmed Ali");
            var otherProviders = CreateBooking(
                providerProfileId: OtherProviderId,
                userId: "other-patient",
                userName: "Ahmed Ali");
            SetupProviderBookings(new[] { own, otherProviders });

            var result = await sut.GetMyBookingsAsync(ProviderUserId, 1, 10, search: "Ahmed");

            Assert.Single(result.Data);
            Assert.Equal(own.Id, result.Data[0].Id);
        }

        // ----- Combined filters and pagination -----

        [Fact]
        public async Task GetMyBookingsAsync_SearchAndDateRange_ApplyTogether()
        {
            var match = CreateBooking(
                bookingDate: new DateTime(2030, 2, 10, 9, 0, 0),
                userName: "Ahmed Ali");
            var wrongDate = CreateBooking(
                bookingDate: new DateTime(2030, 3, 10, 9, 0, 0),
                userName: "Ahmed Ali");
            var wrongName = CreateBooking(
                bookingDate: new DateTime(2030, 2, 11, 9, 0, 0),
                userName: "Mona Hassan");
            SetupProviderBookings(new[] { match, wrongDate, wrongName });

            var result = await sut.GetMyBookingsAsync(
                ProviderUserId,
                1,
                10,
                startDate: new DateTime(2030, 2, 1),
                endDate: new DateTime(2030, 2, 28),
                search: "Ahmed");

            Assert.Single(result.Data);
            Assert.Equal(match.Id, result.Data[0].Id);
            Assert.Equal(1, result.TotalCount);
        }

        [Fact]
        public async Task GetMyBookingsAsync_Pagination_AppliesAfterFiltering()
        {
            var bookings = Enumerable.Range(0, 5)
                .Select(i => CreateBooking(
                    bookingDate: new DateTime(2030, 3, 10, 8, 0, 0).AddMinutes(i),
                    userName: "Ahmed Ali"))
                .ToList();
            bookings.Add(CreateBooking(
                bookingDate: new DateTime(2030, 4, 10, 8, 0, 0),
                userName: "Ahmed Ali"));
            SetupProviderBookings(bookings);

            var firstPage = await sut.GetMyBookingsAsync(
                ProviderUserId,
                1,
                2,
                startDate: new DateTime(2030, 3, 1),
                endDate: new DateTime(2030, 3, 31),
                search: "Ahmed");
            var secondPage = await sut.GetMyBookingsAsync(
                ProviderUserId,
                2,
                2,
                startDate: new DateTime(2030, 3, 1),
                endDate: new DateTime(2030, 3, 31),
                search: "Ahmed");

            Assert.Equal(5, firstPage.TotalCount);
            Assert.Equal(2, firstPage.Data.Count);
            Assert.Equal(5, secondPage.TotalCount);
            Assert.Equal(2, secondPage.Data.Count);
            Assert.Empty(firstPage.Data.Select(d => d.Id).Intersect(secondPage.Data.Select(d => d.Id)));
        }

        [Fact]
        public async Task GetMyBookingsAsync_ThirdPage_ReturnsRemainingRecordWithoutDuplicates()
        {
            var bookings = Enumerable.Range(0, 5)
                .Select(i => CreateBooking(
                    bookingDate: new DateTime(2030, 5, 10, 8, 0, 0).AddMinutes(i),
                    userName: "Ahmed Ali"))
                .ToList();
            SetupProviderBookings(bookings);

            var page1 = await sut.GetMyBookingsAsync(ProviderUserId, 1, 2, search: "Ahmed");
            var page2 = await sut.GetMyBookingsAsync(ProviderUserId, 2, 2, search: "Ahmed");
            var page3 = await sut.GetMyBookingsAsync(ProviderUserId, 3, 2, search: "Ahmed");

            var pagedIds = page1.Data
                .Concat(page2.Data)
                .Concat(page3.Data)
                .Select(d => d.Id)
                .ToList();

            Assert.Equal(5, pagedIds.Count);
            Assert.Equal(5, pagedIds.Distinct().Count());
            Assert.Single(page3.Data);
            Assert.Equal(5, page1.TotalCount);
        }
    }
}
