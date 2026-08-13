import 'user.dart';

/// Conversation entre deux utilisateurs (1 étudiant + 1 enseignant).
class Conversation {
  final String id;
  final User otherUser;
  final Message? lastMessage;
  final int unreadCount;
  final DateTime updatedAt;

  const Conversation({
    required this.id,
    required this.otherUser,
    this.lastMessage,
    this.unreadCount = 0,
    required this.updatedAt,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        otherUser: User.fromJson(json['otherUser'] as Map<String, dynamic>),
        lastMessage: json['lastMessage'] != null
            ? Message.fromJson(json['lastMessage'] as Map<String, dynamic>)
            : null,
        unreadCount: json['unreadCount'] as int? ?? 0,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

/// Message individuel dans une conversation.
class Message {
  final String id;
  final String conversationId;
  final User sender;
  final String content;
  final DateTime sentAt;
  final bool read;

  const Message({
    required this.id,
    required this.conversationId,
    required this.sender,
    required this.content,
    required this.sentAt,
    this.read = false,
  });

  bool isMine(String currentUserId) => sender.id == currentUserId;

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        conversationId: json['conversationId'] as String,
        sender: User.fromJson(json['sender'] as Map<String, dynamic>),
        content: json['content'] as String,
        sentAt: DateTime.parse(json['sentAt'] as String),
        read: json['read'] as bool? ?? false,
      );
}