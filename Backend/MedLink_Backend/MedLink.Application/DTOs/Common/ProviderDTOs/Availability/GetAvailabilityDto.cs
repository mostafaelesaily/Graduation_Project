using System;

namespace MedLink.Application.DTOs.Common.ProviderDTOs.Availability
{
    public class GetAvailabilityDto
    {
        public DayOfWeek DayOfWeek { get; set; }
        public TimeSpan StartTime { get; set; }
        public TimeSpan EndTime { get; set; }
    }
}