using System.ComponentModel.DataAnnotations;

namespace MedLink.Application.DTOs.Common.PatientDTOs.Profile
{
    public class EditPatientProfileDto
    {
        [MaxLength(100)]
        public string? UserName { get; set; }

        [MaxLength(30)]
        public string? PhoneNumber { get; set; }

        [MaxLength(20)]
        public string? PreferredLanguage { get; set; }
    }
}