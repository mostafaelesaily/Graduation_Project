using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;

namespace MedLink.Application.DTOs.Common.ProviderDTOs.Availability
{
    public class EditAvailabilityDto
    {
        [Required]
        public List<GetAvailabilityDto> Intervals { get; set; } = new();
    }
}