import 'dart:convert';

import '../../core/network/api_client.dart';
import '../../core/network/secure_storage.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._api, this._storage);

  final ApiClient _api;
  final SecureStorage _storage;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final res = await _api.post('/auth/login', body: {
      'email': email,
      'password': password,
    });
    return _persistSession(res);
  }

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    String? department,
  }) async {
    final res = await _api.post('/auth/register', body: {
      'email': email,
      'password': password,
      'firstName': firstName,
      'lastName': lastName,
      'role': role.apiValue,
      if (department != null) 'department': department,
    });
    return _persistSession(res);
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _storage.readRefreshToken();
    try {
      if (refreshToken != null) {
        await _api.post('/auth/logout', body: {'refreshToken': refreshToken});
      }
    } catch (_) {
      // Le logout serveur peut échouer silencieusement — on vide le local.
    }
    _api.setBearerToken(null);
    await _storage.clear();
  }

  @override
  Future<AuthSession?> currentSession() async {
    final token = await _storage.readAuthToken();
    final userJson = await _storage.readUserData();
    final refresh = await _storage.readRefreshToken();
    if (token == null || userJson == null) return null;
    _api.setBearerToken(token);
    return AuthSession(
      token: token,
      refreshToken: refresh ?? '',
      user: User.fromJson(jsonDecode(userJson) as Map<String, dynamic>),
    );
  }

  @override
  Future<User> updateProfile({
    String? firstName,
    String? lastName,
    String? department,
    String? bio,
  }) async {
    final res = await _api.patch('/auth/me', body: {
      if (firstName != null) 'firstName': firstName,
      if (lastName != null) 'lastName': lastName,
      if (department != null) 'department': department,
      if (bio != null) 'bio': bio,
    });
    final user = User.fromJson(res['data'] as Map<String, dynamic>);
    await _storage.writeUserData(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _api.post('/auth/change-password', body: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
    });
  }

  Future<AuthSession> _persistSession(dynamic res) async {
    final data = res['data'] as Map<String, dynamic>;
    final token = data['token'] as String;
    final refresh = data['refreshToken'] as String? ?? '';
    final user = User.fromJson(data['user'] as Map<String, dynamic>);

    await _storage.writeAuthToken(token);
    await _storage.writeRefreshToken(refresh);
    await _storage.writeUserData(jsonEncode(user.toJson()));
    _api.setBearerToken(token);

    return AuthSession(token: token, refreshToken: refresh, user: user);
  }
}
