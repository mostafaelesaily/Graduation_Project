import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medlink/Features/AiChatBot/Domain/Repos/chatbot_repository.dart';

import 'chatbot_state.dart';

class ChatbotCubit extends Cubit<ChatbotState> {
  final ChatbotRepository repository;

  ChatbotCubit({required this.repository})
    : super(
        const ChatbotState(
          messages: [
            ChatMessage(
              text: 'Hello! 👋 How can I help you today?',
              isUser: false,
            ),
          ],
        ),
      );

  Future<void> sendMessage(String message) async {
    final text = message.trim();

    if (text.isEmpty || state.isLoading) return;

    // Add user's message immediately.
    final updatedMessages = [
      ...state.messages,
      ChatMessage(text: text, isUser: true),
    ];

    emit(
      state.copyWith(
        messages: updatedMessages,
        isLoading: true,
        clearError: true,
      ),
    );

    try {
      final response = await repository.sendMessage(text);

      // Add chatbot response.
      final botMessage = ChatMessage(
        text: response.reply,
        isUser: false,
        language: response.language,
        disclaimer: response.disclaimer,
        suggestedAction: response.suggestedAction,
        urgency: response.urgency,
        specialty: response.specialty,
      );
      emit(
        state.copyWith(
          messages: [...state.messages, botMessage],
          isLoading: false,
        ),
      );
    } catch (e) {
      print('CHATBOT ERROR: $e');
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Could not reach the assistant. Please try again.',
        ),
      );
    }
  }

  Future<void> resetConversation() async {
    if (state.isLoading) return;

    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      await repository.resetConversation();

      emit(
        const ChatbotState(
          messages: [
            ChatMessage(
              text: 'Hello! 👋 How can I help you today?',
              isUser: false,
            ),
          ],
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: 'Could not start a new conversation.',
        ),
      );
    }
  }
}
