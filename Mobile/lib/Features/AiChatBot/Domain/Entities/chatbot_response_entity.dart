import 'package:medlink/Features/AiChatBot/Domain/Entities/suggested_action_entity.dart';

class ChatbotResponseEntity {
  final String reply;
  final String language;
  final String? disclaimer;
  final SuggestedActionEntity? suggestedAction;
  final String? urgency;
  final String? specialty;

  ChatbotResponseEntity({
    required this.reply,
    required this.language,
    this.disclaimer,
    this.suggestedAction,
    this.urgency,
    this.specialty,
  });
}
