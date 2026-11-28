using MedLink.Application.DTOs.Common.PatientDTOs.Profile;
using System.Threading.Tasks;

namespace MedLink.Application.Interfaces.Common
{
    public interface IPatientProfileService
    {
        Task<GetPatientProfileDto> GetMyProfileAsync(string userId);
        Task<GetPatientProfileDto> UpdateMyProfileAsync(string userId, EditPatientProfileDto dto);
    }
}