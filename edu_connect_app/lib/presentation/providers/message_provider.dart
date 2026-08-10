import 'package:flutter/foundation.dart';

import '../../domain/entities/message.dart';
import '../../domain/repositories/message_repository.dart';

class MessageProvider extends ChangeNotifier {
  MessageProvider(this._repo);

  final MessageRepository _repo;

  List<Conversation> _conversations = [];
  Map<String, List<Message>> _messagesByConversation = {};
  bool _loading = false;
  String? _error;

  List<Conversation> get conversations => _conversations;
  bool get isLoading => _loading;
  String? get error => _error;

  int get totalUnread =>
      _conversations.fold(0, (sum, c) => sum + c.unreadCount);

  List<Message> messagesOf(String conversationId) =>
      _messagesByConversation[conversationId] ?? const [];

  Future<void> loadConversations() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _conversations = await _repo.listConversations();
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadMessages(String conversationId) async {
    try {
      _messagesByConversation[conversationId] =
          await _repo.listMessages(conversationId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> sendMessage(String conversationId, String content) async {
    if (content.trim().isEmpty) return;
    final message = await _repo.sendMessage(conversationId, content.trim());
    final list = _messagesByConversation[conversationId] ?? [];
    _messagesByConversation[conversationId] = [...list, message];
    notifyListeners();
  }

  Future<Conversation?> openConversation(String otherUserId) async {
    try {
      final conversation = await _repo.openConversation(otherUserId);
      final existing = _conversations.indexWhere((c) => c.id == conversation.id);
      if (existing >= 0) {
        _conversations[existing] = conversation;
      } else {
        _conversations = [conversation, ..._conversations];
      }
      notifyListeners();
      return conversation;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> markAsRead(String conversationId) async {
    await _repo.markAsRead(conversationId);
    final idx = _conversations.indexWhere((c) => c.id == conversationId);
    if (idx >= 0) {
      final c = _conversations[idx];
      _conversations[idx] = Conversation(
        id: c.id,
        otherUser: c.otherUser,
        lastMessage: c.lastMessage,
        unreadCount: 0,
        updatedAt: c.updatedAt,
      );
      notifyListeners();
    }
  }
}