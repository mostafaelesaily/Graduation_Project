using AutoMapper;
using MedLink.Application.DTOs.Common.ProviderDTOs;
using MedLink.Application.DTOs.Common.ProviderDTOs.Availability;
using MedLink.Application.DTOs.Common.ProviderDTOs.Profile;
using MedLink.Application.DTOs.Common.ProviderDTOs.Requests;
using MedLink.Application.DTOs.Common.ProviderDTOs.Locations;
using MedLink.Application.DTOs.Common.ProviderDTOs.Services;
using MedLink.Domain.Entities.Common;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Provider;

namespace MedLink.Application.Mapping
{
    public class ProviderMappingProfile : Profile
    {
        public ProviderMappingProfile()
        {
            CreateMap<ProviderProfile, GetProviderRequestDto>()
                .ForMember(dest => dest.ProviderId,
                    opt => opt.MapFrom(src => src.Id))
                .ForMember(dest => dest.ServiceName,
                    opt => opt.MapFrom(src => string.Join(", ", src.ProviderServices.Select(service => service.ServiceName))))
                .ForMember(dest => dest.UserName,
                    opt => opt.MapFrom(src => src.user != null ? src.user.UserName : null))
                .ForMember(dest => dest.Email,
                    opt => opt.MapFrom(src => src.user != null ? src.user.Email : null))
                .ForMember(dest => dest.PhoneNumber,
                    opt => opt.MapFrom(src => src.user != null ? src.user.PhoneNumber : null))
                .ForMember(dest => dest.Status,
                    opt => opt.MapFrom(src => src.verificationStatus))
                .ForMember(dest => dest.LicenseImageUrl,
                    opt => opt.Ignore());

            CreateMap<ProviderAvailability, GetAvailabilityDto>();
            CreateMap<GetAvailabilityDto, ProviderAvailability>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfileId, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfile, opt => opt.Ignore());

            CreateMap<ProviderLocations, GetProviderLocationDto>();
            CreateMap<AddProviderLocationDto, ProviderLocations>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfileId, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfile, opt => opt.Ignore())
                .ForMember(dest => dest.IsActive, opt => opt.MapFrom(src => true));
            CreateMap<EditProviderLocationDto, ProviderLocations>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfileId, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfile, opt => opt.Ignore());

            CreateMap<ProviderService, GetProviderServiceDto>();
            CreateMap<AddProviderServiceDto, ProviderService>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfileId, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfile, opt => opt.Ignore());
            CreateMap<EditProviderServiceDto, ProviderService>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfileId, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfile, opt => opt.Ignore());

            CreateMap<ProviderProfile, GetProviderProfileDto>()
                .ForMember(dest => dest.ProviderProfileId, opt => opt.MapFrom(src => src.Id))
                .ForMember(dest => dest.UserName, opt => opt.MapFrom(src => src.user != null ? src.user.UserName : null))
                .ForMember(dest => dest.Email, opt => opt.MapFrom(src => src.user != null ? src.user.Email : null))
                .ForMember(dest => dest.PhoneNumber, opt => opt.MapFrom(src => src.user != null ? src.user.PhoneNumber : null))
                .ForMember(dest => dest.Services, opt => opt.MapFrom(src => src.ProviderServices))
                .ForMember(dest => dest.Locations, opt => opt.MapFrom(src => src.ProviderLocations))
                .ForMember(dest => dest.Availability, opt => opt.MapFrom(src => src.ProviderAvailabilities))
                .ForMember(dest => dest.Reviews, opt => opt.MapFrom(src => src.user != null ? src.user.ProviderReviews : null))
                .ForMember(dest => dest.AverageRating, opt => opt.Ignore())
                .ForMember(dest => dest.TotalReviews, opt => opt.Ignore())
                .ForMember(dest => dest.TotalBookings, opt => opt.Ignore());

            CreateMap<ProviderService, ProviderProfileServiceDto>();
            CreateMap<ProviderLocations, ProviderProfileLocationDto>();
            CreateMap<Review, ProviderProfileReviewDto>()
                .ForMember(dest => dest.PatientUserName, opt => opt.MapFrom(src => src.Patient != null ? src.Patient.UserName : null));

            CreateMap<EditProviderProfileDto, ProviderProfile>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.userId, opt => opt.Ignore())
                .ForMember(dest => dest.user, opt => opt.Ignore())
                .ForMember(dest => dest.NationalIdNumber, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderType, opt => opt.Ignore())
                .ForMember(dest => dest.TaxNumber, opt => opt.Ignore())
                .ForMember(dest => dest.LicenseFileId, opt => opt.Ignore())
                .ForMember(dest => dest.verificationStatus, opt => opt.Ignore())
                .ForMember(dest => dest.CreatedAt, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderLocations, opt => opt.Ignore())
                .ForMember(dest => dest.StoredFiles, opt => opt.Ignore())
                .ForMember(dest => dest.Bookings, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderServices, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderAvailabilities, opt => opt.Ignore());

            CreateMap<EditProviderProfileDto, AppUser>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.UserName, opt =>
                {
                    opt.MapFrom(src => src.UserName);
                    opt.Condition(src => src.UserName != null);
                })
                .ForMember(dest => dest.PhoneNumber, opt =>
                {
                    opt.MapFrom(src => src.PhoneNumber);
                    opt.Condition(src => src.PhoneNumber != null);
                })
                .ForMember(dest => dest.IsActive, opt => opt.Ignore())
                .ForMember(dest => dest.Email, opt => opt.Ignore())
                .ForMember(dest => dest.PasswordHash, opt => opt.Ignore())
                .ForMember(dest => dest.SecurityStamp, opt => opt.Ignore())
                .ForMember(dest => dest.ConcurrencyStamp, opt => opt.Ignore())
                .ForMember(dest => dest.EmailConfirmed, opt => opt.Ignore())
                .ForMember(dest => dest.PhoneNumberConfirmed, opt => opt.Ignore())
                .ForMember(dest => dest.TwoFactorEnabled, opt => opt.Ignore())
                .ForMember(dest => dest.LockoutEnd, opt => opt.Ignore())
                .ForMember(dest => dest.LockoutEnabled, opt => opt.Ignore())
                .ForMember(dest => dest.AccessFailedCount, opt => opt.Ignore())
                .ForMember(dest => dest.RefreshTokens, opt => opt.Ignore())
                .ForMember(dest => dest.Notifications, opt => opt.Ignore())
                .ForMember(dest => dest.Bookings, opt => opt.Ignore())
                .ForMember(dest => dest.MedicalRecords, opt => opt.Ignore())
                .ForMember(dest => dest.PatientReviews, opt => opt.Ignore())
                .ForMember(dest => dest.ProviderReviews, opt => opt.Ignore())
                .ForMember(dest => dest.providerProfile, opt => opt.Ignore());
        }
    }
}
