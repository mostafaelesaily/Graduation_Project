import 'package:medlink/Features/AiChatBot/Data/DataSources/chatbot_remote_data_soruce.dart';
import 'package:medlink/Features/AiChatBot/Data/Models/chatbot_response_model.dart';
import 'package:medlink/Features/AiChatBot/Domain/Repos/chatbot_repository.dart';

class ChatbotRepositoryImpl implements ChatbotRepository {
  final ChatbotRemoteDataSource chatbotRemoteDataSource;

  ChatbotRepositoryImpl({required this.chatbotRemoteDataSource});

  @override
  Future<ChatbotResponseModel> sendMessage(String message) async {
    return await chatbotRemoteDataSource.sendMessage(message);
  }

  @override
  Future<void> resetConversation() async {
    await chatbotRemoteDataSource.resetConversation();
  }
}
