import '../entities/user.dart';

/// Résultat d'une authentification réussie.
class AuthSession {
  final String token;
  final String refreshToken;
  final User user;

  const AuthSession({
    required this.token,
    required this.refreshToken,
    required this.user,
  });
}

abstract class AuthRepository {
  Future<AuthSession> login({
    required String email,
    required String password,
  });

  Future<AuthSession> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    String? department,
  });

  Future<void> logout();

  Future<AuthSession?> currentSession();

  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? department,
    String? bio,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}