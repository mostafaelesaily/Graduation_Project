import 'package:medlink/Features/AiChatBot/Domain/Entities/suggested_action_entity.dart';

class ChatbotState {
  final List<ChatMessage> messages;
  final bool isLoading;
  final String? errorMessage;

  const ChatbotState({
    required this.messages,
    this.isLoading = false,
    this.errorMessage,
  });

  ChatbotState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ChatbotState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;

  // Additional chatbot response information
  final String? language;
  final String? disclaimer;
  final SuggestedActionEntity? suggestedAction;
  final String? urgency;
  final String? specialty;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.language,
    this.disclaimer,
    this.suggestedAction,
    this.urgency,
    this.specialty,
  });
}
