using MedLink.Application.Constants;
using MedLink.Application.DTOs.Common.ProviderDTOs.Locations;
using MedLink.Application.DTOs.Common.ProviderDTOs.Profile;
using MedLink.Application.DTOs.Common.ProviderDTOs.Services;
using MedLink.Application.Interfaces.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System;
using System.Security.Claims;
using System.Threading.Tasks;

namespace MedLink.Presentation.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class ProviderProfileController : ControllerBase
    {
        private readonly IProviderProfileService providerProfileService;

        public ProviderProfileController(IProviderProfileService providerProfileService)
        {
            this.providerProfileService = providerProfileService;
        }

        private string CurrentUserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

        [HttpGet("{providerProfileId:guid}")]
        [AllowAnonymous]
        public async Task<IActionResult> GetPublicProfile([FromRoute] Guid providerProfileId)
        {
            var result = await providerProfileService.GetPublicProfileAsync(providerProfileId);
            return Ok(result);
        }

        [HttpGet("me")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> GetMyProfile()
        {
            var result = await providerProfileService.GetMyProfileAsync(CurrentUserId);
            return Ok(result);
        }

        [HttpPut("me")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> UpdateMyProfile([FromBody] EditProviderProfileDto dto)
        {
            var result = await providerProfileService.UpdateMyProfileAsync(CurrentUserId, dto);
            return Ok(result);
        }

        [HttpGet("me/locations")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> GetMyLocations()
        {
            var result = await providerProfileService.GetMyLocationsAsync(CurrentUserId);
            return Ok(result);
        }

        [HttpPost("me/locations")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> AddLocation([FromBody] AddProviderLocationDto dto)
        {
            var result = await providerProfileService.AddLocationAsync(CurrentUserId, dto);
            return Ok(result);
        }

        [HttpPut("me/locations/{locationId:guid}")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> UpdateLocation([FromRoute] Guid locationId, [FromBody] EditProviderLocationDto dto)
        {
            var result = await providerProfileService.UpdateLocationAsync(CurrentUserId, locationId, dto);
            return Ok(result);
        }

        [HttpDelete("me/locations/{locationId:guid}")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> DeleteLocation([FromRoute] Guid locationId)
        {
            await providerProfileService.DeleteLocationAsync(CurrentUserId, locationId);
            return NoContent();
        }

        [HttpGet("me/services")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> GetMyServices()
        {
            var result = await providerProfileService.GetMyServicesAsync(CurrentUserId);
            return Ok(result);
        }

        [HttpPost("me/services")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> AddService([FromBody] AddProviderServiceDto dto)
        {
            var result = await providerProfileService.AddServiceAsync(CurrentUserId, dto);
            return Ok(result);
        }

        [HttpPut("me/services/{serviceId:guid}")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> UpdateService([FromRoute] Guid serviceId, [FromBody] EditProviderServiceDto dto)
        {
            var result = await providerProfileService.UpdateServiceAsync(CurrentUserId, serviceId, dto);
            return Ok(result);
        }

        [HttpDelete("me/services/{serviceId:guid}")]
        [Authorize(Roles = Roles.Provider)]
        public async Task<IActionResult> DeleteService([FromRoute] Guid serviceId)
        {
            await providerProfileService.DeleteServiceAsync(CurrentUserId, serviceId);
            return NoContent();
        }
    }
}