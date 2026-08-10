import '../../core/network/api_client.dart';
import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';

class MessageRepositoryImpl implements MessageRepository {
  MessageRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Conversation>> listConversations() async {
    final res = await _api.get('/conversations');
    final data = res['data'] as List<dynamic>? ?? const [];
    return data
        .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Message>> listMessages(String conversationId, {int page = 1}) async {
    final res = await _api.get(
      '/conversations/$conversationId/messages',
      query: {'page': page},
    );
    final data = res['data'] as List<dynamic>? ?? const [];
    return data
        .map((e) => Message.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Message> sendMessage(String conversationId, String content) async {
    final res = await _api.post(
      '/conversations/$conversationId/messages',
      body: {'content': content},
    );
    return Message.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Conversation> openConversation(String otherUserId) async {
    final res = await _api.post('/conversations', body: {
      'otherUserId': otherUserId,
    });
    return Conversation.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> markAsRead(String conversationId) async {
    await _api.post('/conversations/$conversationId/read');
  }

  @override
  Future<int> totalUnread() async {
    final res = await _api.get('/conversations/unread-count');
    return res['data'] as int? ?? 0;
  }
}
