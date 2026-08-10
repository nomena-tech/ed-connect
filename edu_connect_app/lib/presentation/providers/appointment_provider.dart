import 'package:flutter/foundation.dart';

import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';

class AppointmentProvider extends ChangeNotifier {
  AppointmentProvider(this._repo);

  final AppointmentRepository _repo;

  List<Appointment> _appointments = [];
  bool _loading = false;
  String? _error;
  AppointmentFilter _filter = const AppointmentFilter();

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _loading;
  String? get error => _error;
  AppointmentFilter get filter => _filter;

  List<Appointment> get upcoming => _appointments
      .where((a) =>
          a.startAt.isAfter(DateTime.now()) &&
          a.status != AppointmentStatus.cancelled &&
          a.status != AppointmentStatus.declined)
      .toList()
    ..sort((a, b) => a.startAt.compareTo(b.startAt));

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _appointments = await _repo.list(filter: _filter);
    } catch (e) {
      _error = e.toString();
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> setFilter(AppointmentFilter filter) async {
    _filter = filter;
    await load();
  }

  Future<bool> create({
    required String teacherId,
    required String subject,
    String? topic,
    required DateTime startAt,
    required DateTime endAt,
    String? location,
    String? notes,
  }) async {
    try {
      final appt = await _repo.create(
        teacherId: teacherId,
        subject: subject,
        topic: topic,
        startAt: startAt,
        endAt: endAt,
        location: location,
        notes: notes,
      );
      _appointments = [appt, ..._appointments];
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStatus(String id, AppointmentStatus status) async {
    try {
      final updated = await _repo.updateStatus(id, status);
      final idx = _appointments.indexWhere((a) => a.id == id);
      if (idx >= 0) _appointments[idx] = updated;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}