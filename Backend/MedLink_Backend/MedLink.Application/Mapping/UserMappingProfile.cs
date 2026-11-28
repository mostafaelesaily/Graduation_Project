using AutoMapper;
using MedLink.Application.DTOs.Common.identity;
using MedLink.Application.DTOs.Common.PatientDTOs.Profile;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Provider;
using MedLink.Domain.Enums;
using System;
using System.Collections.Generic;
using System.Text;

namespace MedLink.Application.Mapping
{
    public class UserMappingProfile :  Profile
    {
        public UserMappingProfile()
        {
            CreateMap<AppUser, RegisterDto>();
            CreateMap<RegisterDto, AppUser>();
            CreateMap<AppUser,LoginDto>();
            CreateMap<LoginDto , AppUser>();

            CreateMap<RegisterProviderRequest, AppUser>()
           .ForMember(dest => dest.PasswordHash,
            opt => opt.Ignore())
           .ForMember(dest => dest.PhoneNumber,
            opt => opt.MapFrom(src => src.phoneNumber))
           .ForMember(dest => dest.IsActive,
            opt => opt.MapFrom(src => false));

            CreateMap<RegisterProviderRequest, ProviderProfile>()
                .ForMember(dest => dest.Id,
                    opt => opt.Ignore())
                .ForMember(dest => dest.userId,
                    opt => opt.Ignore())
                .ForMember(dest => dest.user,
                    opt => opt.Ignore())
                .ForMember(dest => dest.LicenseFileId,
                    opt => opt.Ignore())
                .ForMember(dest => dest.ProviderLocations,
                    opt => opt.Ignore())
                .ForMember(dest => dest.verificationStatus,
                    opt => opt.MapFrom(
                        src => VerificationStatus.Pending));

            CreateMap<RegisterProviderRequest, ProviderLocations>()
                .ForMember(dest => dest.Id, 
                    opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfileId,
                    opt => opt.Ignore())
                .ForMember(dest => dest.ProviderProfile,
                    opt => opt.Ignore());

            CreateMap<AppUser, GetPatientProfileDto>();
            CreateMap<EditPatientProfileDto, AppUser>()
                .ForMember(dest => dest.Id, opt => opt.Ignore())
                .ForMember(dest => dest.Email, opt => opt.Ignore())
                .ForMember(dest => dest.IsActive, opt => opt.Ignore())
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
