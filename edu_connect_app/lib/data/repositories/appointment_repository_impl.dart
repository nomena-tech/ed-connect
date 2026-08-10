import '../../core/network/api_client.dart';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  AppointmentRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<Appointment>> list({AppointmentFilter? filter}) async {
    final res = await _api.get(
      '/appointments',
      query: filter?.toQuery(),
    );
    final data = res['data'] as List<dynamic>? ?? const [];
    return data
        .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Appointment> getById(String id) async {
    final res = await _api.get('/appointments/$id');
    return Appointment.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Appointment> create({
    required String teacherId,
    required String subject,
    String? topic,
    required DateTime startAt,
    required DateTime endAt,
    String? location,
    String? notes,
  }) async {
    final res = await _api.post('/appointments', body: {
      'teacherId': teacherId,
      'subject': subject,
      if (topic != null) 'topic': topic,
      'startAt': startAt.toIso8601String(),
      'endAt': endAt.toIso8601String(),
      if (location != null) 'location': location,
      if (notes != null) 'notes': notes,
    });
    return Appointment.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<Appointment> updateStatus(String id, AppointmentStatus status) async {
    final res = await _api.patch('/appointments/$id/status', body: {
      'status': status.apiValue,
    });
    return Appointment.fromJson(res['data'] as Map<String, dynamic>);
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('/appointments/$id');
  }
}
