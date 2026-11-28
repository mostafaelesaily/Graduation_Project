using AutoMapper;
using MedLink.Application.DTOs.Common.PatientDTOs.Profile;
using MedLink.Application.Exceptions;
using MedLink.Application.Interfaces.Common;
using MedLink.Domain.Entities.Common.Identity;
using Microsoft.AspNetCore.Identity;
using System;
using System.Threading.Tasks;

namespace MedLink.Application.Services.Common
{
    public class PatientProfileService : IPatientProfileService
    {
        private readonly UserManager<AppUser> userManager;
        private readonly IMapper mapper;

        public PatientProfileService(UserManager<AppUser> userManager, IMapper mapper)
        {
            this.userManager = userManager;
            this.mapper = mapper;
        }

        public async Task<GetPatientProfileDto> GetMyProfileAsync(string userId)
        {
            var user = await userManager.FindByIdAsync(userId);
            if (user is null)
                throw new NotFoundException("User not found.");

            return mapper.Map<GetPatientProfileDto>(user);
        }

        public async Task<GetPatientProfileDto> UpdateMyProfileAsync(string userId, EditPatientProfileDto dto)
        {
            if (dto is null)
                throw new BadRequestException("Profile payload is required.");

            var user = await userManager.FindByIdAsync(userId);
            if (user is null)
                throw new NotFoundException("User not found.");

            if (dto.UserName is not null)
                user.UserName = dto.UserName;
            if (dto.PhoneNumber is not null)
                user.PhoneNumber = dto.PhoneNumber;
            if (dto.PreferredLanguage is not null)
                user.PreferredLanguage = dto.PreferredLanguage;

            var result = await userManager.UpdateAsync(user);
            if (!result.Succeeded)
            {
                var errors = string.Join(", ", result.Errors.Select(e => e.Description));
                throw new BadRequestException("Profile update failed. Errors: " + errors);
            }

            return mapper.Map<GetPatientProfileDto>(user);
        }
    }
}