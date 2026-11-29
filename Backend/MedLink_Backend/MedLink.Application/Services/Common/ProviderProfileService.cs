using AutoMapper;
using MedLink.Application.DTOs.Common.ProviderDTOs.Locations;
using MedLink.Application.DTOs.Common.ProviderDTOs.Profile;
using MedLink.Application.DTOs.Common.ProviderDTOs.Services;
using MedLink.Application.Exceptions;
using MedLink.Application.Interfaces.Common;
using MedLink.Application.Specifications.ProviderProfiles;
using MedLink.Domain.Entities.Common.Identity;
using MedLink.Domain.Entities.Provider;
using Microsoft.AspNetCore.Identity;
using System;
using System.Linq;
using System.Threading.Tasks;

namespace MedLink.Application.Services.Common
{
    public class ProviderProfileService : IProviderProfileService
    {
        private readonly IUnitOfWork unitOfWork;
        private readonly IMapper mapper;
        private readonly UserManager<AppUser> userManager;

        public ProviderProfileService(IUnitOfWork unitOfWork, IMapper mapper, UserManager<AppUser> userManager)
        {
            this.unitOfWork = unitOfWork;
            this.mapper = mapper;
            this.userManager = userManager;
        }

        public async Task<GetProviderProfileDto> GetPublicProfileAsync(Guid providerProfileId)
        {
            var profile = await unitOfWork.Repository<ProviderProfile>().FindAsync(
                new ProviderProfileDetailsSpecification(providerProfileId));

            if (profile is null)
                throw new NotFoundException("Provider profile not found.");

            var dto = mapper.Map<GetProviderProfileDto>(profile);
            dto.AverageRating = profile.user?.ProviderReviews?.Any() == true
                ? (double)profile.user.ProviderReviews.Average(r => r.Rating)
                : 0;
            dto.TotalReviews = profile.user?.ProviderReviews?.Count ?? 0;
            dto.TotalBookings = profile.Bookings?.Count ?? 0;
            return dto;
        }

        public async Task<GetProviderProfileDto> GetMyProfileAsync(string userId)
        {
            var profile = await unitOfWork.Repository<ProviderProfile>().FindAsync(
                new ProviderProfileDetailsSpecification(userId));

            if (profile is null)
                throw new NotFoundException("Provider profile not found.");

            var dto = mapper.Map<GetProviderProfileDto>(profile);
            dto.AverageRating = profile.user?.ProviderReviews?.Any() == true
                ? (double)profile.user.ProviderReviews.Average(r => r.Rating)
                : 0;
            dto.TotalReviews = profile.user?.ProviderReviews?.Count ?? 0;
            dto.TotalBookings = profile.Bookings?.Count ?? 0;
            return dto;
        }

        public async Task<GetProviderProfileDto> UpdateMyProfileAsync(string userId, EditProviderProfileDto dto)
        {
            if (dto is null)
                throw new BadRequestException("Profile payload is required.");

            var profile = await unitOfWork.Repository<ProviderProfile>().FindAsync(
                new ProviderProfileByUserSpecification(userId));

            if (profile is null)
                throw new NotFoundException("Provider profile not found.");

            var user = await userManager.FindByIdAsync(userId);
            if (user is null)
                throw new NotFoundException("User not found.");

            await unitOfWork.BeginTransactionAsync();
            try
            {
                mapper.Map(dto, profile);
                unitOfWork.Repository<ProviderProfile>().Update(profile);

                mapper.Map(dto, user);
                var identityResult = await userManager.UpdateAsync(user);
                if (!identityResult.Succeeded)
                {
                    var errors = string.Join(", ", identityResult.Errors.Select(e => e.Description));
                    throw new BadRequestException("Profile update failed. Errors: " + errors);
                }

                await unitOfWork.SaveChangesAsync();
                await unitOfWork.CommitTransactionAsync();
            }
            catch
            {
                await unitOfWork.RollbackTransactionAsync();
                throw;
            }

            return await GetMyProfileAsync(userId);
        }

        public async Task<IReadOnlyList<GetProviderLocationDto>> GetMyLocationsAsync(string userId)
        {
            var profile = await GetProviderProfileByUserIdAsync(userId);
            var locations = await unitOfWork.Repository<ProviderLocations>().GetAllAsync(
                new ProviderLocationsByProviderSpecification(profile.Id));
            return mapper.Map<IReadOnlyList<GetProviderLocationDto>>(locations);
        }

        public async Task<GetProviderLocationDto> AddLocationAsync(string userId, AddProviderLocationDto dto)
        {
            if (dto is null)
                throw new BadRequestException("Location payload is required.");

            var profile = await GetProviderProfileByUserIdAsync(userId);

            var location = mapper.Map<ProviderLocations>(dto);
            location.ProviderProfileId = profile.Id;
            await unitOfWork.Repository<ProviderLocations>().AddAsync(location);
            await unitOfWork.SaveChangesAsync();

            return mapper.Map<GetProviderLocationDto>(location);
        }

        public async Task<GetProviderLocationDto> UpdateLocationAsync(string userId, Guid locationId, EditProviderLocationDto dto)
        {
            if (dto is null)
                throw new BadRequestException("Location payload is required.");

            var profile = await GetProviderProfileByUserIdAsync(userId);
            var location = await unitOfWork.Repository<ProviderLocations>().GetByIdAsync(locationId);
            if (location is null || location.ProviderProfileId != profile.Id)
                throw new NotFoundException("Location not found.");

            mapper.Map(dto, location);
            unitOfWork.Repository<ProviderLocations>().Update(location);
            await unitOfWork.SaveChangesAsync();

            return mapper.Map<GetProviderLocationDto>(location);
        }

        public async Task DeleteLocationAsync(string userId, Guid locationId)
        {
            var profile = await GetProviderProfileByUserIdAsync(userId);
            var location = await unitOfWork.Repository<ProviderLocations>().GetByIdAsync(locationId);
            if (location is null || location.ProviderProfileId != profile.Id)
                throw new NotFoundException("Location not found.");

            unitOfWork.Repository<ProviderLocations>().Delete(location);
            await unitOfWork.SaveChangesAsync();
        }

        public async Task<IReadOnlyList<GetProviderServiceDto>> GetMyServicesAsync(string userId)
        {
            var profile = await GetProviderProfileByUserIdAsync(userId);
            var services = await unitOfWork.Repository<ProviderService>().GetAllAsync(
                new ProviderServicesByProviderSpecification(profile.Id));
            return mapper.Map<IReadOnlyList<GetProviderServiceDto>>(services);
        }

        public async Task<GetProviderServiceDto> AddServiceAsync(string userId, AddProviderServiceDto dto)
        {
            if (dto is null)
                throw new BadRequestException("Service payload is required.");

            var profile = await GetProviderProfileByUserIdAsync(userId);

            var service = mapper.Map<ProviderService>(dto);
            service.ProviderProfileId = profile.Id;
            await unitOfWork.Repository<ProviderService>().AddAsync(service);
            await unitOfWork.SaveChangesAsync();

            return mapper.Map<GetProviderServiceDto>(service);
        }

        public async Task<GetProviderServiceDto> UpdateServiceAsync(string userId, Guid serviceId, EditProviderServiceDto dto)
        {
            if (dto is null)
                throw new BadRequestException("Service payload is required.");

            var profile = await GetProviderProfileByUserIdAsync(userId);
            var service = await unitOfWork.Repository<ProviderService>().GetByIdAsync(serviceId);
            if (service is null || service.ProviderProfileId != profile.Id)
                throw new NotFoundException("Service not found.");

            mapper.Map(dto, service);
            unitOfWork.Repository<ProviderService>().Update(service);
            await unitOfWork.SaveChangesAsync();

            return mapper.Map<GetProviderServiceDto>(service);
        }

        public async Task DeleteServiceAsync(string userId, Guid serviceId)
        {
            var profile = await GetProviderProfileByUserIdAsync(userId);
            var service = await unitOfWork.Repository<ProviderService>().GetByIdAsync(serviceId);
            if (service is null || service.ProviderProfileId != profile.Id)
                throw new NotFoundException("Service not found.");

            unitOfWork.Repository<ProviderService>().Delete(service);
            await unitOfWork.SaveChangesAsync();
        }

        private async Task<ProviderProfile> GetProviderProfileByUserIdAsync(string userId)
        {
            var profile = await unitOfWork.Repository<ProviderProfile>().FindAsync(
                new ProviderProfileByUserSpecification(userId));
            if (profile is null)
                throw new NotFoundException("Provider profile not found.");
            return profile;
        }
    }
}