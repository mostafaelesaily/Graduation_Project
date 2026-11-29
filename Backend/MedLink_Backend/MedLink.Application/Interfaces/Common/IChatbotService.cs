using MedLink.Application.DTOs.Common.ChatbotDTOs;

namespace MedLink.Application.Interfaces.Common
{
    public interface IChatbotService
    {
        /// <summary>
        /// Sends a patient message to the MedLink AI assistant, attaching the patient's own
        /// medical history for context, and keeps a short-lived conversation memory (2 hours)
        /// in Redis. The assistant never performs a provider search itself.
        /// </summary>
        Task<ChatbotResponseDto> SendMessageAsync(
            string patientId,
            ChatbotRequestDto request,
            CancellationToken cancellationToken = default);

        /// <summary>
        /// Clears the patient's current conversation memory (starts a new chat).
        /// </summary>
        Task ResetConversationAsync(string patientId, CancellationToken cancellationToken = default);
    }
}
