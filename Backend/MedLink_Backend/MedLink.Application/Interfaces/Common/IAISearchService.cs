using MedLink.Application.DTOs.Common.MedicalSearchDTOs;

namespace MedLink.Application.Interfaces.Common
{
    public interface IAISearchService
    {
        /// <summary>
        /// Performs AI-enhanced medical search - extracts keywords from description, then searches both internal and external providers
        /// </summary>
        Task<UnifiedMedicalSearchResponseDto> SearchByDescriptionAsync(
            AISearchRequestDto request,
            CancellationToken cancellationToken = default);
    }
}
