import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../constants/app_constants.dart';

/// Wrapper typé autour de [FlutterSecureStorage] pour lire/écrire
/// le token, le refresh token et les préférences utilisateur.
///
/// Sur Android, les valeurs sont chiffrées via EncryptedSharedPreferences.
/// Sur iOS, via le Keychain. Sur les autres plateformes, fallback en mémoire.
class SecureStorage {
  SecureStorage([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock,
              ),
            );

  final FlutterSecureStorage _storage;

  // ── Token JWT ───────────────────────────────────────────────────────
  Future<String?> readAuthToken() => _storage.read(key: AppConstants.storageAuthToken);
  Future<void> writeAuthToken(String token) =>
      _storage.write(key: AppConstants.storageAuthToken, value: token);
  Future<void> deleteAuthToken() => _storage.delete(key: AppConstants.storageAuthToken);

  Future<String?> readRefreshToken() => _storage.read(key: AppConstants.storageRefreshToken);
  Future<void> writeRefreshToken(String token) =>
      _storage.write(key: AppConstants.storageRefreshToken, value: token);
  Future<void> deleteRefreshToken() => _storage.delete(key: AppConstants.storageRefreshToken);

  // ── Données utilisateur (JSON sérialisé) ─────────────────────────────
  Future<String?> readUserData() => _storage.read(key: AppConstants.storageUserData);
  Future<void> writeUserData(String json) =>
      _storage.write(key: AppConstants.storageUserData, value: json);
  Future<void> deleteUserData() => _storage.delete(key: AppConstants.storageUserData);

  // ── Reset complet (logout) ──────────────────────────────────────────
  Future<void> clear() async {
    await Future.wait([
      deleteAuthToken(),
      deleteRefreshToken(),
      deleteUserData(),
    ]);
  }
}