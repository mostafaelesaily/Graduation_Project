using System.ComponentModel.DataAnnotations;

namespace MedLink.Application.DTOs.Common.ProviderDTOs.Profile
{
    public class EditProviderProfileDto
    {
        [MaxLength(100)]
        [MinLength(1)]
        public string? UserName { get; set; }

        [MaxLength(30)]
        [MinLength(1)]
        public string? PhoneNumber { get; set; }

        [MaxLength(2000)]
        public string? Bio { get; set; }
    }
}