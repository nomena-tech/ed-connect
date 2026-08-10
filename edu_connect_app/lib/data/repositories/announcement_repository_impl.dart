import '../../core/network/api_client.dart';
import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';

class AnnouncementRepositoryImpl implements AnnouncementRepository {
  AnnouncementRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Announcement>> list({AnnouncementFilter? filter}) async {
    final res = await _api.get(
      '/announcements',
      query: filter?.toQuery(),
    );
    final data = res['data'] as List<dynamic>? ?? const [];
    return data
        .map((e) => Announcement.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Announcement> getById(String id) async {
    final res = await _api.get('/announcements/$id');
    return Announcement.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Announcement> create({
    required String title,
    required String content,
    required String subject,
    AnnouncementPriority priority = AnnouncementPriority.normal,
    DateTime? expiresAt,
  }) async {
    final res = await _api.post('/announcements', body: {
      'title': title,
      'content': content,
      'subject': subject,
      'priority': priority.apiValue,
      if (expiresAt != null) 'expiresAt': expiresAt.toIso8601String(),
    });
    return Announcement.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Announcement> update(
    String id, {
    String? title,
    String? content,
    AnnouncementPriority? priority,
  }) async {
    final res = await _api.patch('/announcements/$id', body: {
      if (title != null) 'title': title,
      if (content != null) 'content': content,
      if (priority != null) 'priority': priority.apiValue,
    });
    return Announcement.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('/announcements/$id');
  }
}
