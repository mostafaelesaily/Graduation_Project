using MedLink.Application.Constants;
using MedLink.Domain.Entities.Common;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Medical_History;
using MedLink.Domain.Entities.Provider;
using MedLink.Domain.Enums;
using MedLink.infrastructure.Data;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;

namespace MedLink.infrastructure.Seed
{
    /// <summary>
    /// Seeds development/testing data into every table of the database
    /// (users, providers, bookings, reviews, medical records, notifications...).
    /// Accounts are seeded as three separate, single-role groups - a patient
    /// never also holds the Provider role and vice versa:
    ///   - 1 Admin account (Admin role only)
    ///   - 10 Patient accounts (User role only)
    ///   - 10 Provider accounts (Provider role only), each with its own
    ///     ProviderProfile/location/service/availability
    /// The patient accounts book/review the provider accounts to populate the
    /// transactional tables. Safe to run multiple times: users are matched by
    /// email, roles/fields are backfilled if missing, and the transactional
    /// data (bookings/reviews/records/notifications) is only inserted once.
    /// </summary>
    public static class DatabaseSeeder
    {
        private const string DefaultPassword = "Seed@12345";

        private record PatientAccountSeed(string Email, string UserName, string PhoneNumber, string PreferredLanguage);

        private record ProviderAccountSeed(
            string Email, string UserName, string PhoneNumber,
            string ServiceName, string ServiceDescription, ProviderType ProviderType,
            double Latitude, double Longitude, string Address,
            string Bio, string PreferredLanguage);

        private static readonly PatientAccountSeed[] PatientAccounts =
        {
            new("patient1@medlink.com", "Sara Ahmed", "01400000001", "English"),
            new("patient2@medlink.com", "Omar Hassan", "01400000002", "Arabic"),
            new("patient3@medlink.com", "Mona Ali", "01400000003", "English"),
            new("patient4@medlink.com", "Youssef Ibrahim", "01400000004", "Arabic"),
            new("patient5@medlink.com", "Layla Mahmoud", "01400000005", "English"),
            new("patient6@medlink.com", "Karim Adel", "01400000006", "Arabic"),
            new("patient7@medlink.com", "Nour Samir", "01400000007", "English"),
            new("patient8@medlink.com", "Tarek Fathy", "01400000008", "Arabic"),
            new("patient9@medlink.com", "Dina Wael", "01400000009", "English"),
            new("patient10@medlink.com", "Ahmed Reda", "01400000010", "Arabic"),
        };

        private static readonly ProviderAccountSeed[] ProviderAccounts =
        {
            new("user1@medlink.com", "user1", "01300000001", "Nile Clinic", "General outpatient clinic", ProviderType.Clinic, 30.0444, 31.2357, "Downtown, Cairo",
                "Nile Clinic has served Downtown Cairo for over a decade, offering friendly outpatient care for the whole family.", "English"),
            new("user2@medlink.com", "user2", "01300000002", "Al Salam Hospital", "Multi-specialty hospital", ProviderType.Hospital, 30.0626, 31.2497, "Heliopolis, Cairo",
                "Al Salam Hospital brings together specialists across cardiology, surgery and internal medicine under one roof.", "Arabic"),
            new("user3@medlink.com", "user3", "01300000003", "MedLab Diagnostics", "Medical testing laboratory", ProviderType.Lab, 30.0131, 31.2089, "Giza",
                "MedLab Diagnostics delivers fast, accurate lab results using modern equipment and certified technicians.", "English"),
            new("user4@medlink.com", "user4", "01300000004", "Zahra Clinic", "General medical clinic", ProviderType.Clinic, 30.0500, 31.2400, "Nasr City, Cairo",
                "Zahra Clinic is a community clinic focused on preventive care and same-day appointments.", "Arabic"),
            new("user5@medlink.com", "user5", "01300000005", "Dar El Shifa Hospital", "General hospital", ProviderType.Hospital, 30.0410, 31.2300, "Mohandessin, Giza",
                "Dar El Shifa Hospital provides round-the-clock emergency and general hospital services in Mohandessin.", "English"),
            new("user6@medlink.com", "user6", "01300000006", "BioCheck Laboratory", "Medical testing laboratory", ProviderType.Lab, 30.0300, 31.2500, "Maadi, Cairo",
                "BioCheck Laboratory specializes in blood work, allergy panels and routine diagnostic screening.", "Arabic"),
            new("user7@medlink.com", "user7", "01300000007", "Sunrise Family Clinic", "Family medicine clinic", ProviderType.Clinic, 30.0600, 31.2200, "6th of October City, Giza",
                "Sunrise Family Clinic offers warm, patient-centered family medicine for all ages.", "English"),
            new("user8@medlink.com", "user8", "01300000008", "Cairo Specialized Hospital", "Multi-specialty hospital", ProviderType.Hospital, 30.0450, 31.2600, "Mokattam, Cairo",
                "Cairo Specialized Hospital combines advanced diagnostics with specialized inpatient and outpatient care.", "Arabic"),
            new("user9@medlink.com", "user9", "01300000009", "PrecisionDx Lab", "Medical testing laboratory", ProviderType.Lab, 31.2001, 29.9187, "Alexandria",
                "PrecisionDx Lab is Alexandria's trusted name for precise, timely diagnostic testing.", "English"),
            new("user10@medlink.com", "user10", "01300000010", "New Horizon Clinic", "General outpatient clinic", ProviderType.Clinic, 30.0620, 31.2200, "Zamalek, Cairo",
                "New Horizon Clinic welcomes new patients with a modern facility and a caring outpatient team.", "Arabic"),
        };

        public static async Task SeedAsync(UserManager<AppUser> userManager, AppDbContext context)
        {
            var admin = await SeedUserAsync(userManager, "admin@medlink.com", "admin", "01100000000", new[] { Roles.Admin });

            // Patient-only accounts (User role only - never also Provider).
            var patients = new List<AppUser>();
            foreach (var seed in PatientAccounts)
            {
                var patient = await SeedUserAsync(
                    userManager, seed.Email, seed.UserName, seed.PhoneNumber,
                    new[] { Roles.User }, seed.PreferredLanguage);
                patients.Add(patient);
            }

            // Provider-only accounts (Provider role only - never also User).
            var providers = new List<(AppUser User, ProviderProfile Profile)>();
            foreach (var seed in ProviderAccounts)
            {
                var account = await SeedProviderAsync(
                    userManager, context,
                    email: seed.Email, userName: seed.UserName, phoneNumber: seed.PhoneNumber,
                    serviceName: seed.ServiceName, serviceDescription: seed.ServiceDescription,
                    providerType: seed.ProviderType, latitude: seed.Latitude, longitude: seed.Longitude, address: seed.Address,
                    bio: seed.Bio, preferredLanguage: seed.PreferredLanguage);
                providers.Add(account);
            }

            await SeedTransactionalDataAsync(context, admin, patients, providers);
        }

        private static async Task<AppUser> SeedUserAsync(
            UserManager<AppUser> userManager,
            string email,
            string userName,
            string phoneNumber,
            string[] roles,
            string? preferredLanguage = null)
        {
            var user = await userManager.FindByEmailAsync(email);
            if (user == null)
            {
                user = new AppUser
                {
                    UserName = userName,
                    Email = email,
                    EmailConfirmed = true,
                    PhoneNumber = phoneNumber,
                    IsActive = true,
                    PreferredLanguage = preferredLanguage
                };

                var result = await userManager.CreateAsync(user, DefaultPassword);
                if (!result.Succeeded)
                    throw new InvalidOperationException($"Failed to seed user '{email}': {string.Join(", ", result.Errors.Select(e => e.Description))}");
            }
            else if (preferredLanguage != null && user.PreferredLanguage != preferredLanguage)
            {
                // Account already existed (e.g. seeded before this field was added) - backfill it.
                user.PreferredLanguage = preferredLanguage;
                await userManager.UpdateAsync(user);
            }

            var existingRoles = await userManager.GetRolesAsync(user);
            foreach (var role in roles)
            {
                if (!existingRoles.Contains(role))
                    await userManager.AddToRoleAsync(user, role);
            }

            return user;
        }

        private static async Task<(AppUser User, ProviderProfile Profile)> SeedProviderAsync(
            UserManager<AppUser> userManager,
            AppDbContext context,
            string email,
            string userName,
            string phoneNumber,
            string serviceName,
            string serviceDescription,
            ProviderType providerType,
            double latitude,
            double longitude,
            string address,
            string bio,
            string preferredLanguage)
        {
            var user = await SeedUserAsync(userManager, email, userName, phoneNumber, new[] { Roles.Provider }, preferredLanguage);

            var existingProfile = await context.ProviderProfiles.FirstOrDefaultAsync(p => p.userId == user.Id);
            if (existingProfile != null)
            {
                // Profile already existed (e.g. seeded before Bio was added) - backfill it.
                if (existingProfile.Bio != bio)
                {
                    existingProfile.Bio = bio;
                    await context.SaveChangesAsync();
                }
                return (user, existingProfile);
            }

            var profile = new ProviderProfile
            {
                userId = user.Id,
                NationalIdNumber = Guid.NewGuid().ToString("N").Substring(0, 14),
                ProviderType = providerType,
                TaxNumber = Guid.NewGuid().ToString("N").Substring(0, 10),
                verificationStatus = VerificationStatus.Approved,
                Bio = bio
            };

            var licenseFile = new StoredFile
            {
                FileName = $"{userName}_license.pdf",
                FilePath = $"/seed/files/{userName}_license.pdf",
                FileType = "application/pdf",
                ProviderProfileId = profile.Id
            };
            profile.LicenseFileId = licenseFile.Id;

            context.ProviderProfiles.Add(profile);
            context.storedFiles.Add(licenseFile);

            context.providerLocations.Add(new ProviderLocations
            {
                ProviderProfileId = profile.Id,
                BranchName = $"{serviceName} - Main Branch",
                Address = address,
                Latitude = latitude,
                Longitude = longitude,
                PostalCode = "11511",
                ServicePhoneNumber = phoneNumber,
                IsActive = true
            });

            context.ProviderServices.Add(new ProviderService
            {
                ServiceName = serviceName,
                Description = serviceDescription,
                IsActive = true,
                ProviderProfileId = profile.Id
            });

            foreach (var day in new[] { DayOfWeek.Sunday, DayOfWeek.Monday, DayOfWeek.Tuesday, DayOfWeek.Wednesday, DayOfWeek.Thursday })
            {
                context.ProviderAvailabilities.Add(new ProviderAvailability
                {
                    ProviderProfileId = profile.Id,
                    DayOfWeek = day,
                    StartTime = new TimeSpan(9, 0, 0),
                    EndTime = new TimeSpan(17, 0, 0)
                });
            }

            await context.SaveChangesAsync();

            return (user, profile);
        }

        private static async Task SeedTransactionalDataAsync(
            AppDbContext context,
            AppUser admin,
            List<AppUser> patients,
            List<(AppUser User, ProviderProfile Profile)> providers)
        {
            var seededPatientIds = patients.Select(p => p.Id).ToArray();
            if (await context.Bookings.AnyAsync(b => seededPatientIds.Contains(b.UserId)))
                return;

            var today = DateTime.UtcNow.Date;
            var p = patients;   // p[i] is a patient AppUser
            var v = providers;  // v[j].User is the provider's AppUser, v[j].Profile is their clinic/hospital/lab

            context.Bookings.AddRange(
                new Booking { UserId = p[0].Id, ProviderProfileId = v[1].Profile.Id, BookingDate = today.AddDays(1).AddHours(10), Status = BookingStatus.Confirmed, Notes = "Routine checkup" },
                new Booking { UserId = p[1].Id, ProviderProfileId = v[2].Profile.Id, BookingDate = today.AddDays(2).AddHours(11), Status = BookingStatus.Pending, Notes = "First visit" },
                new Booking { UserId = p[2].Id, ProviderProfileId = v[0].Profile.Id, BookingDate = today.AddDays(-2).AddHours(9), Status = BookingStatus.Completed, Notes = "Follow-up consultation" },
                new Booking { UserId = p[0].Id, ProviderProfileId = v[2].Profile.Id, BookingDate = today.AddDays(3).AddHours(14), Status = BookingStatus.Pending, Notes = "Blood test" },
                new Booking { UserId = p[1].Id, ProviderProfileId = v[0].Profile.Id, BookingDate = today.AddDays(5).AddHours(9).AddMinutes(30), Status = BookingStatus.Cancelled, Notes = "Cancelled by patient" },
                new Booking { UserId = p[2].Id, ProviderProfileId = v[1].Profile.Id, BookingDate = today.AddDays(-5).AddHours(10), Status = BookingStatus.Rejected, Notes = "Provider unavailable" },
                new Booking { UserId = p[3].Id, ProviderProfileId = v[4].Profile.Id, BookingDate = today.AddDays(1).AddHours(11), Status = BookingStatus.Confirmed, Notes = "General consultation" },
                new Booking { UserId = p[4].Id, ProviderProfileId = v[5].Profile.Id, BookingDate = today.AddDays(4).AddHours(10).AddMinutes(30), Status = BookingStatus.Pending, Notes = "Lab referral" },
                new Booking { UserId = p[5].Id, ProviderProfileId = v[3].Profile.Id, BookingDate = today.AddDays(-3).AddHours(15), Status = BookingStatus.Completed, Notes = "Skin checkup" },
                new Booking { UserId = p[6].Id, ProviderProfileId = v[7].Profile.Id, BookingDate = today.AddDays(2).AddHours(9), Status = BookingStatus.Confirmed, Notes = "Cardiology consultation" },
                new Booking { UserId = p[7].Id, ProviderProfileId = v[8].Profile.Id, BookingDate = today.AddDays(6).AddHours(13), Status = BookingStatus.Pending, Notes = "Routine blood panel" },
                new Booking { UserId = p[8].Id, ProviderProfileId = v[6].Profile.Id, BookingDate = today.AddDays(-1).AddHours(16), Status = BookingStatus.Completed, Notes = "Dermatology follow-up" },
                new Booking { UserId = p[9].Id, ProviderProfileId = v[0].Profile.Id, BookingDate = today.AddDays(7).AddHours(10), Status = BookingStatus.Pending, Notes = "New patient visit" },
                new Booking { UserId = p[3].Id, ProviderProfileId = v[9].Profile.Id, BookingDate = today.AddDays(-4).AddHours(9), Status = BookingStatus.Cancelled, Notes = "Rescheduled by patient" }
            );

            context.Reviews.AddRange(
                new Review { PatientId = p[0].Id, ProviderId = v[1].User.Id, Rating = 4.5m, Comment = "Great service and friendly staff." },
                new Review { PatientId = p[1].Id, ProviderId = v[2].User.Id, Rating = 5m, Comment = "Excellent lab, highly recommend." },
                new Review { PatientId = p[2].Id, ProviderId = v[0].User.Id, Rating = 3.5m, Comment = "Good clinic, a bit slow with results." },
                new Review { PatientId = p[0].Id, ProviderId = v[2].User.Id, Rating = 4m, Comment = "Clean facility and professional staff." },
                new Review { PatientId = p[3].Id, ProviderId = v[4].User.Id, Rating = 4.5m, Comment = "Caring doctors and short wait time." },
                new Review { PatientId = p[4].Id, ProviderId = v[5].User.Id, Rating = 5m, Comment = "Accurate and fast lab results." },
                new Review { PatientId = p[5].Id, ProviderId = v[3].User.Id, Rating = 4m, Comment = "Friendly clinic staff." },
                new Review { PatientId = p[6].Id, ProviderId = v[7].User.Id, Rating = 4.5m, Comment = "Professional hospital staff." },
                new Review { PatientId = p[7].Id, ProviderId = v[8].User.Id, Rating = 3.5m, Comment = "Lab results took longer than expected." },
                new Review { PatientId = p[8].Id, ProviderId = v[6].User.Id, Rating = 5m, Comment = "Excellent dermatology care." },
                new Review { PatientId = p[9].Id, ProviderId = v[0].User.Id, Rating = 4m, Comment = "Welcoming clinic for new patients." },
                new Review { PatientId = p[3].Id, ProviderId = v[9].User.Id, Rating = 4.5m, Comment = "Would recommend to family." }
            );

            context.medicalRecords.AddRange(
                new MedicalRecord { PatientId = p[0].Id, Title = "Annual Checkup", Description = "General annual health checkup.", Diagnosis = "Healthy, no issues found.", Notes = "No concerns, follow up next year.", RecordDate = today.AddMonths(-1) },
                new MedicalRecord { PatientId = p[1].Id, Title = "Flu Treatment", Description = "Treatment for seasonal flu symptoms.", Diagnosis = "Seasonal Flu", Notes = "Prescribed rest and medication.", RecordDate = today.AddDays(-10) },
                new MedicalRecord { PatientId = p[2].Id, Title = "Blood Test Results", Description = "Routine blood panel analysis.", Diagnosis = "Results within normal ranges.", Notes = "No further action required.", RecordDate = today.AddDays(-20) },
                new MedicalRecord { PatientId = p[3].Id, Title = "Allergy Screening", Description = "Screening for seasonal allergies.", Diagnosis = "Mild pollen allergy detected.", Notes = "Prescribed antihistamines.", RecordDate = today.AddDays(-15) },
                new MedicalRecord { PatientId = p[4].Id, Title = "Cardiac Evaluation", Description = "Routine cardiac evaluation.", Diagnosis = "Normal ECG readings.", Notes = "No further action required.", RecordDate = today.AddDays(-8) },
                new MedicalRecord { PatientId = p[5].Id, Title = "Skin Biopsy", Description = "Biopsy of a suspicious skin lesion.", Diagnosis = "Benign mole.", Notes = "No treatment needed.", RecordDate = today.AddDays(-12) },
                new MedicalRecord { PatientId = p[6].Id, Title = "Physical Therapy Assessment", Description = "Assessment for lower back pain.", Diagnosis = "Mild lumbar strain.", Notes = "Recommended physical therapy.", RecordDate = today.AddDays(-6) },
                new MedicalRecord { PatientId = p[7].Id, Title = "Vaccination Record", Description = "Seasonal flu vaccination.", Diagnosis = "Vaccine administered successfully.", Notes = "No adverse reaction observed.", RecordDate = today.AddDays(-3) },
                new MedicalRecord { PatientId = p[8].Id, Title = "Diabetes Screening", Description = "Routine diabetes screening.", Diagnosis = "Blood sugar within normal range.", Notes = "Recheck in 6 months.", RecordDate = today.AddDays(-25) },
                new MedicalRecord { PatientId = p[9].Id, Title = "Eye Examination", Description = "Routine vision checkup.", Diagnosis = "Mild myopia detected.", Notes = "Prescribed corrective lenses.", RecordDate = today.AddDays(-18) },
                new MedicalRecord { PatientId = p[0].Id, Title = "Dental Checkup", Description = "Routine dental examination.", Diagnosis = "No cavities found.", Notes = "Recommended checkup in 6 months.", RecordDate = today.AddDays(-30) },
                new MedicalRecord { PatientId = p[2].Id, Title = "Nutrition Consultation", Description = "Dietary assessment and consultation.", Diagnosis = "Mild vitamin D deficiency.", Notes = "Prescribed supplements.", RecordDate = today.AddDays(-22) }
            );

            context.notifications.AddRange(
                new Notifications { UserId = admin.Id, Title = "Welcome to MedLink", Message = "Your admin account has been created." },
                new Notifications { UserId = p[0].Id, Title = "Booking Confirmed", Message = "Your booking with Al Salam Hospital has been confirmed." },
                new Notifications { UserId = p[1].Id, Title = "Booking Received", Message = "Your booking request has been received and is pending approval." },
                new Notifications { UserId = p[2].Id, Title = "Booking Rejected", Message = "Your booking request was rejected by the provider." },
                new Notifications { UserId = v[0].User.Id, Title = "New Booking Request", Message = "You have a new pending booking request on your clinic." },
                new Notifications { UserId = v[1].User.Id, Title = "Welcome to MedLink", Message = "Your provider account has been approved." },
                new Notifications { UserId = p[3].Id, Title = "Booking Confirmed", Message = "Your general consultation booking has been confirmed." },
                new Notifications { UserId = v[4].User.Id, Title = "New Booking Request", Message = "You have a new pending booking request on your hospital." },
                new Notifications { UserId = p[6].Id, Title = "Booking Confirmed", Message = "Your cardiology consultation has been confirmed." },
                new Notifications { UserId = v[7].User.Id, Title = "New Booking Request", Message = "You have a new pending booking request on your hospital." },
                new Notifications { UserId = p[9].Id, Title = "Booking Pending", Message = "Your booking request is awaiting provider approval." },
                new Notifications { UserId = v[6].User.Id, Title = "Review Received", Message = "A patient left a new review on your lab." }
            );

            await context.SaveChangesAsync();
        }
    }
}
