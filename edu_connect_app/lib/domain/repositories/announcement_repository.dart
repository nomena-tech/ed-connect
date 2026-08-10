import '../entities/announcement.dart';

class AnnouncementFilter {
  final String? subject;
  final AnnouncementPriority? priority;
  final String? search;

  const AnnouncementFilter({this.subject, this.priority, this.search});

  Map<String, dynamic> toQuery() => {
        if (subject != null) 'subject': subject,
        if (priority != null) 'priority': priority!.apiValue,
        if (search != null) 'q': search,
      };
}

abstract class AnnouncementRepository {
  Future<List<Announcement>> list({AnnouncementFilter? filter});
  Future<Announcement> getById(String id);
  Future<Announcement> create({
    required String title,
    required String content,
    required String subject,
    AnnouncementPriority priority,
    DateTime? expiresAt,
  });
  Future<Announcement> update(
    String id, {
    String? title,
    String? content,
    AnnouncementPriority? priority,
  });
  Future<void> delete(String id);
}