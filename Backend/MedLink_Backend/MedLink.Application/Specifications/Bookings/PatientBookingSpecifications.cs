using MedLink.Domain.Entities.Common;
using MedLink.Domain.Enums;
using System;
using System.Linq.Expressions;

namespace MedLink.Application.Specifications.Bookings
{
    // Used by the patient booking flow (creating a booking, checking availability)
    // and by the background expiration process.
    public class BookingConflictSpecification : BaseSpecification<Booking>
    {
        public BookingConflictSpecification(Guid providerProfileId, DateTime bookingDate, DateTime? asOfUtc = null)
            : base(b => b.ProviderProfileId == providerProfileId
                        && b.BookingDate == bookingDate
                        && b.Status != BookingStatus.Cancelled
                        && b.Status != BookingStatus.Rejected
                        && b.Status != BookingStatus.Expired
                        && !(b.Status == BookingStatus.Pending
                             && b.CreatedAt <= (asOfUtc ?? DateTime.UtcNow).AddHours(-8)))
        {
        }
    }

    public class OverduePendingBookingsSpecification : BaseSpecification<Booking>
    {
        public OverduePendingBookingsSpecification(
            Guid? providerProfileId = null,
            DateTime? bookingDate = null,
            DateTime? asOfUtc = null)
            : base(b => b.Status == BookingStatus.Pending
                        && (!providerProfileId.HasValue || b.ProviderProfileId == providerProfileId.Value)
                        && (!bookingDate.HasValue || b.BookingDate == bookingDate.Value)
                        && b.CreatedAt <= (asOfUtc ?? DateTime.UtcNow).AddHours(-8))
        {
        }
    }

    public class BookingsByUserSpecification : BaseSpecification<Booking>
    {
        private static Expression<Func<Booking, bool>> BuildCriteria(string userId, string? filter)
        {
            var normalizedFilter = string.IsNullOrWhiteSpace(filter) ? null : filter.Trim();

            if (normalizedFilter == "today")
            {
                return b => b.UserId == userId
                            && b.BookingDate >= DateTime.UtcNow.Date
                            && b.BookingDate < DateTime.UtcNow.Date.AddDays(1);
            }

            if (normalizedFilter == "next7days")
            {
                // Current day through the end of the seventh upcoming calendar day:
                // [today 00:00, today + 7 days).
                return b => b.UserId == userId
                            && b.BookingDate >= DateTime.UtcNow.Date
                            && b.BookingDate < DateTime.UtcNow.Date.AddDays(7);
            }

            return b => b.UserId == userId;
        }

        public BookingsByUserSpecification(string userId)
            : base(b => b.UserId == userId)
        {
            AddInclude(b => b.User);
            AddOrderByDescending(b => b.CreatedAt);
        }

        public BookingsByUserSpecification(string userId, string? filter, int pageNumber, int pageSize)
            : this(userId, filter)
        {
            ApplyPaging((pageNumber - 1) * pageSize, pageSize);
        }

        public BookingsByUserSpecification(string userId, string? filter)
            : base(BuildCriteria(userId, filter))
        {
            AddInclude(b => b.User);
            AddOrderByDescending(b => b.CreatedAt);
        }
    }
}
