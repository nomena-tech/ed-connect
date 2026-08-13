import 'user.dart';

/// Statut d'un rendez-vous.
enum AppointmentStatus {
  pending,
  confirmed,
  declined,
  cancelled,
  completed;

  String get apiValue => name;

  static AppointmentStatus fromApi(String? v) => switch (v) {
        'confirmed' => AppointmentStatus.confirmed,
        'declined' => AppointmentStatus.declined,
        'cancelled' => AppointmentStatus.cancelled,
        'completed' => AppointmentStatus.completed,
        _ => AppointmentStatus.pending,
      };

  String get label => switch (this) {
        AppointmentStatus.pending => 'En attente',
        AppointmentStatus.confirmed => 'Confirmé',
        AppointmentStatus.declined => 'Refusé',
        AppointmentStatus.cancelled => 'Annulé',
        AppointmentStatus.completed => 'Terminé',
      };
}

/// Créneau de rendez-vous entre un étudiant et un enseignant.
class Appointment {
  final String id;
  final User teacher;
  final User? student;
  final String subject;
  final String? topic;
  final DateTime startAt;
  final DateTime endAt;
  final AppointmentStatus status;
  final String? location;
  final String? notes;

  const Appointment({
    required this.id,
    required this.teacher,
    this.student,
    required this.subject,
    this.topic,
    required this.startAt,
    required this.endAt,
    this.status = AppointmentStatus.pending,
    this.location,
    this.notes,
  });

  Duration get duration => endAt.difference(startAt);

  factory Appointment.fromJson(Map<String, dynamic> json) => Appointment(
        id: json['id'] as String,
        teacher: User.fromJson(json['teacher'] as Map<String, dynamic>),
        student: json['student'] != null
            ? User.fromJson(json['student'] as Map<String, dynamic>)
            : null,
        subject: json['subject'] as String,
        topic: json['topic'] as String?,
        startAt: DateTime.parse(json['startAt'] as String),
        endAt: DateTime.parse(json['endAt'] as String),
        status: AppointmentStatus.fromApi(json['status'] as String?),
        location: json['location'] as String?,
        notes: json['notes'] as String?,
      );
}