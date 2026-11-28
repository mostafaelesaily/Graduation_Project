using MedLink.Application.DTOs.Common.PatientDTOs.Profile;
using MedLink.Application.Interfaces.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using System.Threading.Tasks;

namespace MedLink.Presentation.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize]
    public class PatientProfileController : ControllerBase
    {
        private readonly IPatientProfileService patientProfileService;

        public PatientProfileController(IPatientProfileService patientProfileService)
        {
            this.patientProfileService = patientProfileService;
        }

        private string CurrentUserId => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

        [HttpGet("me")]
        [Authorize(Roles = "User")]
        public async Task<IActionResult> GetMyProfile()
        {
            var result = await patientProfileService.GetMyProfileAsync(CurrentUserId);
            return Ok(result);
        }

        [HttpPut("me")]
        [Authorize(Roles = "User")]
        public async Task<IActionResult> UpdateMyProfile([FromBody] EditPatientProfileDto dto)
        {
            var result = await patientProfileService.UpdateMyProfileAsync(CurrentUserId, dto);
            return Ok(result);
        }
    }
}