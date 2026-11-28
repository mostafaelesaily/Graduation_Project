using System;

namespace MedLink.Application.DTOs.Common.PatientDTOs.Profile
{
    public class GetPatientProfileDto
    {
        public string UserName { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string? PhoneNumber { get; set; }
        public string? PreferredLanguage { get; set; }
        public bool IsActive { get; set; }
    }
}