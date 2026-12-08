import 'package:medlink/Features/AiChatBot/Domain/Entities/chatbot_response_entity.dart';

abstract class ChatbotRepository {
  Future<ChatbotResponseEntity> sendMessage(String message);
  Future<void> resetConversation();
}
