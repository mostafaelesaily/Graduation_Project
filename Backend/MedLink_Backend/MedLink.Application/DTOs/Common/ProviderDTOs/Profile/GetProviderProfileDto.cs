using MedLink.Application.DTOs.Common.ProviderDTOs.Availability;
using MedLink.Domain.Enums;
using System;
using System.Collections.Generic;

namespace MedLink.Application.DTOs.Common.ProviderDTOs.Profile
{
    public class GetProviderProfileDto
    {
        public Guid ProviderProfileId { get; set; }
        public ProviderType ProviderType { get; set; }
        public VerificationStatus VerificationStatus { get; set; }
        public DateTime CreatedAt { get; set; }
        public string? Bio { get; set; }

        public string UserName { get; set; } = string.Empty;
        public string Email { get; set; } = string.Empty;
        public string? PhoneNumber { get; set; }

        public IReadOnlyList<ProviderProfileServiceDto> Services { get; set; } = new List<ProviderProfileServiceDto>();
        public IReadOnlyList<ProviderProfileLocationDto> Locations { get; set; } = new List<ProviderProfileLocationDto>();
        public IReadOnlyList<GetAvailabilityDto> Availability { get; set; } = new List<GetAvailabilityDto>();
        public IReadOnlyList<ProviderProfileReviewDto> Reviews { get; set; } = new List<ProviderProfileReviewDto>();

        public double AverageRating { get; set; }
        public int TotalReviews { get; set; }
        public int TotalBookings { get; set; }
    }

    public class ProviderProfileServiceDto
    {
        public Guid Id { get; set; }
        public string ServiceName { get; set; } = string.Empty;
        public string? Description { get; set; }
        public bool IsActive { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    public class ProviderProfileLocationDto
    {
        public Guid Id { get; set; }
        public string? BranchName { get; set; }
        public string Address { get; set; } = string.Empty;
        public double? Latitude { get; set; }
        public double? Longitude { get; set; }
        public string PostalCode { get; set; } = string.Empty;
        public string ServicePhoneNumber { get; set; } = string.Empty;
        public bool IsActive { get; set; }
    }

    public class ProviderProfileReviewDto
    {
        public Guid Id { get; set; }
        public decimal Rating { get; set; }
        public string Comment { get; set; } = string.Empty;
        public DateTime CreatedAt { get; set; }
        public string PatientUserName { get; set; } = string.Empty;
    }
}