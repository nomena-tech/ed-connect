import '../entities/appointment.dart';

class AppointmentFilter {
  final AppointmentStatus? status;
  final DateTime? fromDate;
  final DateTime? toDate;
  final String? teacherId;
  final String? studentId;

  const AppointmentFilter({
    this.status,
    this.fromDate,
    this.toDate,
    this.teacherId,
    this.studentId,
  });

  Map<String, dynamic> toQuery() => {
        if (status != null) 'status': status!.apiValue,
        if (fromDate != null) 'from': fromDate!.toIso8601String(),
        if (toDate != null) 'to': toDate!.toIso8601String(),
        if (teacherId != null) 'teacherId': teacherId,
        if (studentId != null) 'studentId': studentId,
      };
}

abstract class AppointmentRepository {
  Future<List<Appointment>> list({AppointmentFilter? filter});
  Future<Appointment> getById(String id);
  Future<Appointment> create({
    required String teacherId,
    required String subject,
    String? topic,
    required DateTime startAt,
    required DateTime endAt,
    String? location,
    String? notes,
  });
  Future<Appointment> updateStatus(String id, AppointmentStatus status);
  Future<void> delete(String id);
}