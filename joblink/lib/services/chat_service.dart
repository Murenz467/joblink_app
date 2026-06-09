import 'package:dio/dio.dart';
import '../models/chat_models.dart';
import 'api_client.dart';

class ChatService {
  ChatService(this._api);

  final ApiClient _api;

  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await _api.dio.get('/chat/');
      final list = response.data as List;
      return list
          .map((e) => ConversationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<List<ChatMessage>> getMessages(int conversationId) async {
    try {
      final response =
          await _api.dio.get('/chat/$conversationId/messages/');
      final list = response.data as List;
      return list
          .map((e) => ChatMessage.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<ChatMessage> sendMessage(int conversationId, String content) async {
    try {
      final response = await _api.dio.post(
        '/chat/$conversationId/send/',
        data: {'content': content.trim()},
      );
      return ChatMessage.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<ConversationModel> startConversation(int userId) async {
    try {
      final response = await _api.dio.post(
        '/chat/start/',
        data: {'user_id': userId},
      );
      return ConversationModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }
}
