import 'user.dart';

/// Annonce publiée (par un enseignant) à destination des étudiants.
class Announcement {
  final String id;
  final String title;
  final String content;
  final String subject;
  final User author;
  final AnnouncementPriority priority;
  final DateTime publishedAt;
  final DateTime? expiresAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.content,
    required this.subject,
    required this.author,
    this.priority = AnnouncementPriority.normal,
    required this.publishedAt,
    this.expiresAt,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) => Announcement(
        id: json['id'] as String,
        title: json['title'] as String,
        content: json['content'] as String,
        subject: json['subject'] as String,
        author: User.fromJson(json['author'] as Map<String, dynamic>),
        priority: AnnouncementPriority.fromApi(json['priority'] as String?),
        publishedAt: DateTime.parse(json['publishedAt'] as String),
        expiresAt: json['expiresAt'] != null
            ? DateTime.parse(json['expiresAt'] as String)
            : null,
      );
}

enum AnnouncementPriority {
  low,
  normal,
  high,
  urgent;

  String get apiValue => name;

  static AnnouncementPriority fromApi(String? v) => switch (v) {
        'high' => AnnouncementPriority.high,
        'urgent' => AnnouncementPriority.urgent,
        'low' => AnnouncementPriority.low,
        _ => AnnouncementPriority.normal,
      };

  String get label => switch (this) {
        AnnouncementPriority.low => 'Info',
        AnnouncementPriority.normal => 'Normal',
        AnnouncementPriority.high => 'Important',
        AnnouncementPriority.urgent => 'Urgent',
      };
}