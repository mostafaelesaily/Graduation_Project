import 'package:medlink/Features/AiChatBot/Data/Models/suggested_action_model.dart';
import 'package:medlink/Features/AiChatBot/Domain/Entities/chatbot_response_entity.dart';

class ChatbotResponseModel extends ChatbotResponseEntity {
  ChatbotResponseModel({
    required super.reply,
    required super.language,
    super.disclaimer,
    super.suggestedAction,
    super.urgency,
    super.specialty,
  });

  factory ChatbotResponseModel.fromJson(Map<String, dynamic> json) {
    return ChatbotResponseModel(
      reply: json['reply'] ?? '',
      language: json['language'] ?? 'en',
      disclaimer: json['disclaimer'],
      suggestedAction: json['suggested_action'] != null
          ? SuggestedActionModel.fromJson(json['suggested_action'])
          : null,
      urgency: json['urgency'],
      specialty: json['specialty'],
    );
  }
}
