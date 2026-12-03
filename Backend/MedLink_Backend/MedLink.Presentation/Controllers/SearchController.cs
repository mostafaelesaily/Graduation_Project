using MedLink.Application.DTOs.Common.MedicalSearchDTOs;
using MedLink.Application.Interfaces.Common;
using Microsoft.AspNetCore.Mvc;

namespace MedLink.Presentation.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class SearchController : ControllerBase
    {
        private readonly IMedicalSearchService _medicalSearchService;
        private readonly IAISearchService _aiSearchService;

        public SearchController(
            IMedicalSearchService medicalSearchService,
            IAISearchService aiSearchService)
        {
            _medicalSearchService = medicalSearchService;
            _aiSearchService = aiSearchService;
        }

        /// <summary>
        /// Performs unified medical search - searches both internal MedLink providers and external providers
        /// </summary>
        /// <param name="request">Medical search request with keyword, location, and radius</param>
        /// <returns>Unified search results containing both internal and external providers</returns>
        [HttpPost("[action]")]
        public async Task<IActionResult> UnifiedMedicalSearch([FromBody] MedicalSearchRequestDto request)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var result = await _medicalSearchService.SearchAsync(request);
            return Ok(result);
        }

        /// <summary>
        /// Performs AI-enhanced medical search - extracts keywords from patient description, then searches both internal and external providers
        /// </summary>
        /// <param name="request">AI search request with patient description, location, and radius</param>
        /// <returns>Unified search results containing both internal and external providers</returns>
        [HttpPost("[action]")]
        public async Task<IActionResult> AISearch([FromBody] AISearchRequestDto request)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var result = await _aiSearchService.SearchByDescriptionAsync(request);
            return Ok(result);
        }
    }
}
