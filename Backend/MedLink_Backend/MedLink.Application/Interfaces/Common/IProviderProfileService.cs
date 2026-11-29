using MedLink.Application.DTOs.Common.ProviderDTOs.Locations;
using MedLink.Application.DTOs.Common.ProviderDTOs.Profile;
using MedLink.Application.DTOs.Common.ProviderDTOs.Services;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace MedLink.Application.Interfaces.Common
{
    public interface IProviderProfileService
    {
        Task<GetProviderProfileDto> GetPublicProfileAsync(Guid providerProfileId);
        Task<GetProviderProfileDto> GetMyProfileAsync(string userId);
        Task<GetProviderProfileDto> UpdateMyProfileAsync(string userId, EditProviderProfileDto dto);

        Task<IReadOnlyList<GetProviderLocationDto>> GetMyLocationsAsync(string userId);
        Task<GetProviderLocationDto> AddLocationAsync(string userId, AddProviderLocationDto dto);
        Task<GetProviderLocationDto> UpdateLocationAsync(string userId, Guid locationId, EditProviderLocationDto dto);
        Task DeleteLocationAsync(string userId, Guid locationId);

        Task<IReadOnlyList<GetProviderServiceDto>> GetMyServicesAsync(string userId);
        Task<GetProviderServiceDto> AddServiceAsync(string userId, AddProviderServiceDto dto);
        Task<GetProviderServiceDto> UpdateServiceAsync(string userId, Guid serviceId, EditProviderServiceDto dto);
        Task DeleteServiceAsync(string userId, Guid serviceId);
    }
}