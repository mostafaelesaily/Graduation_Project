using MedLink.Application.DTOs.Common.PaginatedDTOs;
using MedLink.Application.DTOs.Common.ProviderDTOs;
using MedLink.Application.DTOs.Common.ProviderDTOs.Requests;
using MedLink.Domain.Enums;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace MedLink.Application.Interfaces.Common
{
    public interface IAdminService
    {
        Task<PaginatedResultDto<GetProviderRequestDto>> GetAllProviderRequest(
            int pageNum,
            int pageSize,
            string? search = null,
            VerificationStatus? status = null);
        Task AcceptProviderAsync(Guid providerId);
        Task RejectProviderAsync(Guid providerId);
    }
}