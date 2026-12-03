namespace MedLink.Application.DTOs.Common.ReviewDTOs
{
    public class AddReviewRequestDto
    {
        public Guid BookingId { get; set; }
        public decimal Rating { get; set; } // 1-5
        public string Comment { get; set; }
    }
}
