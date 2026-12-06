using MedLink.Application.DTOs.Common.ReviewDTOs;
using MedLink.Application.Interfaces.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;

namespace MedLink.Presentation.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    [Authorize(Roles = "User")]
    public class ReviewController : ControllerBase
    {
        private readonly IReviewService _reviewService;

        public ReviewController(IReviewService reviewService)
        {
            _reviewService = reviewService;
        }

        /// <summary>
        /// Add a review for a provider after a completed booking (Patient only)
        /// </summary>
        /// <param name="request">Review data with rating and comment</param>
        /// <returns>Created review details</returns>
        [HttpPost("Add")]
        public async Task<IActionResult> AddReview([FromBody] AddReviewRequestDto request)
        {
            if (!ModelState.IsValid)
                return BadRequest(ModelState);

            var patientId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrWhiteSpace(patientId))
                return Unauthorized("Patient ID not found");

            var result = await _reviewService.AddReviewAsync(patientId, request);
            return Ok(result);
        }

        /// <summary>
        /// Get all reviews written by the current patient (paginated)
        /// </summary>
        /// <param name="pageNumber">Page number (default: 1)</param>
        /// <param name="pageSize">Page size (default: 10)</param>
        /// <returns>Paginated list of reviews written by the patient</returns>
        [HttpGet("MyReviews")]
        public async Task<IActionResult> GetMyReviews([FromQuery] int pageNumber = 1, [FromQuery] int pageSize = 10)
        {
            var patientId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            if (string.IsNullOrWhiteSpace(patientId))
                return Unauthorized("Patient ID not found");

            var result = await _reviewService.GetMyReviewsAsync(patientId, pageNumber, pageSize);
            return Ok(result);
        }
    }
}
