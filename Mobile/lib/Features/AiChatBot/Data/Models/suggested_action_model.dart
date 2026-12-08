import 'package:medlink/Features/AiChatBot/Domain/Entities/suggested_action_entity.dart';

class SuggestedActionModel extends SuggestedActionEntity {
  SuggestedActionModel({super.screen, super.label});

  factory SuggestedActionModel.fromJson(Map<String, dynamic> json) {
    return SuggestedActionModel(screen: json['screen'], label: json['label']);
  }
}
