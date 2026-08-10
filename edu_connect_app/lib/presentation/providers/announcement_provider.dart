import 'package:flutter/foundation.dart';

import '../../domain/entities/announcement.dart';
import '../../domain/repositories/announcement_repository.dart';

class AnnouncementProvider extends ChangeNotifier {
  AnnouncementProvider(this._repo);

  final AnnouncementRepository _repo;

  List<Announcement> _announcements = [];
  bool _loading = false;
  String? _error;
  AnnouncementFilter _filter = const AnnouncementFilter();

  List<Announcement> get announcements => _announcements;
  bool get isLoading => _loading;
  String? get error => _error;
  AnnouncementFilter get filter => _filter;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _announcements = await _repo.list(filter: _filter);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> setFilter(AnnouncementFilter filter) async {
    _filter = filter;
    await load();
  }

  Future<bool> create({
    required String title,
    required String content,
    required String subject,
    AnnouncementPriority priority = AnnouncementPriority.normal,
    DateTime? expiresAt,
  }) async {
    try {
      final created = await _repo.create(
        title: title,
        content: content,
        subject: subject,
        priority: priority,
        expiresAt: expiresAt,
      );
      _announcements = [created, ..._announcements];
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> delete(String id) async {
    try {
      await _repo.delete(id);
      _announcements = _announcements.where((a) => a.id != id).toList();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}