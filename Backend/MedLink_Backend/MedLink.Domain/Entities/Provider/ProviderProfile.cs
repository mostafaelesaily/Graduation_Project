using MedLink.Domain.Entities.Common;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Enums;
using System;
using System.Collections.Generic;
using System.Text;

namespace MedLink.Domain.Entities.Provider
{
    public class ProviderProfile
    {
        public Guid Id { get; set; } = Guid.NewGuid();
        public string userId { get; set; }
        public string NationalIdNumber { get; set; }
        public ProviderType ProviderType { get; set; }
        public string TaxNumber { get; set; }
        public Guid LicenseFileId { get; set; }
        public VerificationStatus verificationStatus { get; set; } = VerificationStatus.Pending;
        public string? Bio { get; set; }
        public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
        public AppUser user { get; set; }
        public ICollection<ProviderLocations> ProviderLocations { get; set; } = new List<ProviderLocations>();
        public ICollection<StoredFile> StoredFiles { get; set; } = new List<StoredFile>();
        public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
        public ICollection<ProviderService> ProviderServices { get; set; } = new List<ProviderService>();
        public ICollection<ProviderAvailability> ProviderAvailabilities { get; set; } = new List<ProviderAvailability>();

    }
}
