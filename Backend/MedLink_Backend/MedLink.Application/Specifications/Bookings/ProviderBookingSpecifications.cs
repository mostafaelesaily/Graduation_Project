using MedLink.Domain.Entities.Common;
using MedLink.Domain.Enums;
using System;
using System.Linq.Expressions;

namespace MedLink.Application.Specifications.Bookings
{
    // Used by the provider booking-management flow: listing/searching a
    // provider's own bookings, bulk operations, and dashboard statistics.
    public class ProviderTodayBookingsSpecification : BaseSpecification<Booking>
    {
        public ProviderTodayBookingsSpecification(Guid providerProfileId, DateTime dayStart)
            : base(b => b.ProviderProfileId == providerProfileId
                        && b.BookingDate >= dayStart
                        && b.BookingDate < dayStart.AddDays(1))
        {
        }
    }

    public class ProviderNextSevenDaysBookingsSpecification : BaseSpecification<Booking>
    {
        public ProviderNextSevenDaysBookingsSpecification(Guid providerProfileId, DateTime start, DateTime endExclusive)
            : base(b => b.ProviderProfileId == providerProfileId
                        && b.BookingDate >= start
                        && b.BookingDate < endExclusive
                        && b.Status != BookingStatus.Cancelled
                        && b.Status != BookingStatus.Expired)
        {
        }
    }

    public class ProviderPendingBookingsSpecification : BaseSpecification<Booking>
    {
        public ProviderPendingBookingsSpecification(Guid providerProfileId)
            : base(b => b.ProviderProfileId == providerProfileId
                        && b.Status == BookingStatus.Pending)
        {
        }
    }

    public class ProviderCancelledBookingsSpecification : BaseSpecification<Booking>
    {
        public ProviderCancelledBookingsSpecification(Guid providerProfileId)
            : base(b => b.ProviderProfileId == providerProfileId
                        && b.Status == BookingStatus.Cancelled)
        {
        }
    }

    public class BookingsByProviderSpecification : BaseSpecification<Booking>
    {
        private static Expression<Func<Booking, bool>> BuildCriteria(
            Guid providerProfileId,
            string? filter,
            DateTime? startDate,
            DateTime? endDate,
            string? search)
        {
            // Treat the supplied bounds as whole calendar dates:
            // [startDate 00:00, endDate + 1 day 00:00) so the entire end day is included.
            var startInclusive = startDate?.Date;
            var endExclusive = endDate?.Date.AddDays(1);

            var normalizedFilter = string.IsNullOrWhiteSpace(filter) ? null : filter.Trim();
            var normalizedSearch = string.IsNullOrWhiteSpace(search) ? null : search.Trim();

            return b => b.ProviderProfileId == providerProfileId
                        && (normalizedFilter == null
                            || normalizedFilter == "upcoming" && b.BookingDate >= DateTime.UtcNow && b.Status != BookingStatus.Cancelled && b.Status != BookingStatus.Expired && b.Status != BookingStatus.Rejected
                            || normalizedFilter == "today" && b.BookingDate >= DateTime.UtcNow.Date && b.BookingDate < DateTime.UtcNow.Date.AddDays(1)
                            || normalizedFilter == "past" && b.BookingDate < DateTime.UtcNow
                            || normalizedFilter == "cancelled" && b.Status == BookingStatus.Cancelled
                            || normalizedFilter == "next7days" && b.BookingDate >= DateTime.UtcNow && b.BookingDate < DateTime.UtcNow.AddDays(7) && b.Status != BookingStatus.Cancelled && b.Status != BookingStatus.Expired && b.Status != BookingStatus.Rejected)
                        && (!startInclusive.HasValue || b.BookingDate >= startInclusive.Value)
                        && (!endExclusive.HasValue || b.BookingDate < endExclusive.Value)
                        && (normalizedSearch == null
                            || (b.User != null && b.User.UserName != null && b.User.UserName.Contains(normalizedSearch))
                            || (b.User != null && b.User.PhoneNumber != null && b.User.PhoneNumber.Contains(normalizedSearch))
                            || (b.User != null && b.User.Email != null && b.User.Email.Contains(normalizedSearch))
                            || (b.Notes != null && b.Notes.Contains(normalizedSearch)));
        }

        public BookingsByProviderSpecification(
            Guid providerProfileId,
            string? filter = null,
            DateTime? startDate = null,
            DateTime? endDate = null,
            string? search = null)
            : base(BuildCriteria(providerProfileId, filter, startDate, endDate, search))
        {
            AddInclude(b => b.User);
            AddInclude(b => b.ProviderProfile);
            AddOrderByDescending(b => b.CreatedAt);
            // Stable tie-breaker so paging never returns duplicate/skipped rows.
            AddThenByDescending(b => b.Id);
        }

        public BookingsByProviderSpecification(
            Guid providerProfileId,
            int pageNumber,
            int pageSize,
            string? filter = null,
            DateTime? startDate = null,
            DateTime? endDate = null,
            string? search = null)
            : this(providerProfileId, filter, startDate, endDate, search)
        {
            ApplyPaging((pageNumber - 1) * pageSize, pageSize);
        }
    }
}
