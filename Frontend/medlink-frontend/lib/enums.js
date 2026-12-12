// Values must match the backend's MedLink.Domain.Enums.BookingStatus
// (Backend/MedLink_Backend/MedLink.Domain/Enums/BookingStatus.cs), which is
// what the API serializes in GetBookingDto.status.
export const BookingStatus = {
  Pending: 0,
  Confirmed: 1,
  Cancelled: 2,
  Completed: 3,
  Rejected: 4,
  Expired: 5,
};

export function bookingStatusLabel(status) {
  switch (status) {
    case BookingStatus.Pending:
    case 'Pending':
      return 'Pending';
    case BookingStatus.Confirmed:
    case 'Confirmed':
      return 'Confirmed';
    case BookingStatus.Cancelled:
    case 'Cancelled':
      return 'Cancelled';
    case BookingStatus.Completed:
    case 'Completed':
      return 'Completed';
    case BookingStatus.Rejected:
    case 'Rejected':
      return 'Rejected';
    case BookingStatus.Expired:
    case 'Expired':
      return 'Expired';
    default:
      return String(status ?? 'Unknown');
  }
}
