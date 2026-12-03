import 'dart:convert';

import 'package:medlink/Core/Network/api_client.dart';
import 'package:medlink/Features/AiChatBot/Data/Models/chatbot_response_model.dart';

class ChatbotRemoteDataSource {
  final ApiClient client;

  ChatbotRemoteDataSource({required this.client});

  Future<ChatbotResponseModel> sendMessage(String message) async {
    const path = '/api/Chatbot/SendMessage';

    final response = await client.post(
      path,
      body: {'message': message},
      requiresAuth: true,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Send message failed: ${response.body}, response Code: ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid chatbot response format');
    }

    return ChatbotResponseModel.fromJson(decoded);
  }

  Future<void> resetConversation() async {
    const path = '/api/Chatbot/ResetConversation';

    final response = await client.post(path, requiresAuth: true);

    if (response.statusCode != 200 &&
        response.statusCode != 201 &&
        response.statusCode != 204) {
      throw Exception('Reset conversation failed: ${response.body}');
    }
  }
}
