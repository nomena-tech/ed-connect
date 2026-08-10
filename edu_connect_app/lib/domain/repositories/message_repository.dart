import '../entities/message.dart';

abstract class MessageRepository {
  Future<List<Conversation>> listConversations();
  Future<List<Message>> listMessages(String conversationId, {int page = 1});
  Future<Message> sendMessage(String conversationId, String content);
  Future<Conversation> openConversation(String otherUserId);
  Future<void> markAsRead(String conversationId);
  Future<int> totalUnread();
}