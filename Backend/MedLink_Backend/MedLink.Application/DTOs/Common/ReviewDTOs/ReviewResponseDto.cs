namespace MedLink.Application.DTOs.Common.ReviewDTOs
{
    public class ReviewResponseDto
    {
        public Guid ReviewId { get; set; }
        public decimal Rating { get; set; }
        public string Comment { get; set; }
        public DateTime CreatedAt { get; set; }
        public string ProviderName { get; set; }
        public string ProviderId { get; set; }
        public string PatientId { get; set; }
    }
}
