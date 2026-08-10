/// Rôles utilisateurs supportés par l'application.
enum UserRole {
  student,
  teacher,
  admin;

  String get apiValue => name;

  static UserRole fromApi(String? value) {
    return switch (value) {
      'teacher' => UserRole.teacher,
      'admin' => UserRole.admin,
      _ => UserRole.student,
    };
  }

  String get label => switch (this) {
        UserRole.student => 'Étudiant',
        UserRole.teacher => 'Enseignant',
        UserRole.admin => 'Administrateur',
      };

  bool get canCreateAnnouncements =>
      this == UserRole.teacher || this == UserRole.admin;
  bool get canManageAppointments =>
      this == UserRole.teacher || this == UserRole.admin;
}

/// Utilisateur de la plateforme (étudiant ou enseignant).
class User {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final UserRole role;
  final String? avatarUrl;
  final String? department;
  final String? bio;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    this.avatarUrl,
    this.department,
    this.bio,
    required this.createdAt,
  });

  String get fullName => '$firstName $lastName';
  String get initials {
    final f = firstName.isNotEmpty ? firstName[0] : '';
    final l = lastName.isNotEmpty ? lastName[0] : '';
    return '$f$l'.toUpperCase();
  }

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        email: json['email'] as String,
        firstName: json['firstName'] as String? ?? '',
        lastName: json['lastName'] as String? ?? '',
        role: UserRole.fromApi(json['role'] as String?),
        avatarUrl: json['avatarUrl'] as String?,
        department: json['department'] as String?,
        bio: json['bio'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'firstName': firstName,
        'lastName': lastName,
        'role': role.apiValue,
        'avatarUrl': avatarUrl,
        'department': department,
        'bio': bio,
        'createdAt': createdAt.toIso8601String(),
      };

  User copyWith({
    String? firstName,
    String? lastName,
    String? avatarUrl,
    String? department,
    String? bio,
  }) =>
      User(
        id: id,
        email: email,
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        role: role,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        department: department ?? this.department,
        bio: bio ?? this.bio,
        createdAt: createdAt,
      );
}