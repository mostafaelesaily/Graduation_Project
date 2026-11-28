using System.ComponentModel.DataAnnotations;

namespace MedLink.Application.DTOs.Common.ProviderDTOs.Services
{
    public class AddProviderServiceDto
    {
        [Required]
        [MaxLength(255)]
        public string ServiceName { get; set; } = string.Empty;

        [MaxLength(1000)]
        public string? Description { get; set; }

        public bool IsActive { get; set; } = true;
    }
}