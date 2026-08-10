import 'package:flutter/foundation.dart';

import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';

/// États possibles de l'authentification.
enum AuthStatus { unknown, unauthenticated, authenticating, authenticated }

/// Gère l'état de la session : utilisateur courant, statut et actions
/// (login, register, logout).
class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo) {
    _bootstrap();
  }

  final AuthRepository _repo;

  AuthStatus _status = AuthStatus.unknown;
  AuthSession? _session;
  String? _errorMessage;

  AuthStatus get status => _status;
  AuthSession? get session => _session;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isTeacher => _session?.user.role == UserRole.teacher;
  bool get isStudent => _session?.user.role == UserRole.student;

  Future<void> _bootstrap() async {
    final saved = await _repo.currentSession();
    if (saved != null) {
      _session = saved;
      _status = AuthStatus.authenticated;
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    return _runAuth(() => _repo.login(email: email, password: password));
  }

  Future<bool> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required UserRole role,
    String? department,
  }) async {
    return _runAuth(() => _repo.register(
          email: email,
          password: password,
          firstName: firstName,
          lastName: lastName,
          role: role,
          department: department,
        ));
  }

  Future<bool> _runAuth(Future<AuthSession> Function() action) async {
    _status = AuthStatus.authenticating;
    _errorMessage = null;
    notifyListeners();
    try {
      _session = await action();
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _repo.logout();
    _session = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}