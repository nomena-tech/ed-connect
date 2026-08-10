/// Constantes globales de l'application.
class AppConstants {
  AppConstants._();

  // ── Identité ──────────────────────────────────────────────────────────
  static const String appName = 'EduConnect';
  static const String appTagline = 'Le pont entre étudiants et enseignants';
  static const String appVersion = '1.0.0';

  // ── API ──────────────────────────────────────────────────────────────
  /// URL de base de l'API. À remplacer lors du déploiement.
  /// Pour l'émulateur Android : http://10.0.2.2:4000/api
  /// Pour iOS simulator / web : http://localhost:4000/api
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:4000/api');

  static const Duration apiTimeout = Duration(seconds: 30);

  // ── Stockage local ───────────────────────────────────────────────────
  static const String storageAuthToken = 'auth_token';
  static const String storageRefreshToken = 'refresh_token';
  static const String storageUserData = 'user_data';
  static const String storageThemeMode = 'theme_mode';

  // ── Pagination ──────────────────────────────────────────────────────
  static const int defaultPageSize = 20;

  // ── Rôles ────────────────────────────────────────────────────────────
  static const String roleStudent = 'student';
  static const String roleTeacher = 'teacher';
  static const String roleAdmin = 'admin';

  // ── Notifications ───────────────────────────────────────────────────
  static const String notificationsChannelId = 'edu_connect_channel';
  static const String notificationsChannelName = 'EduConnect';
}

/// Dimensions et espacements standards (grille 4pt).
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Rayons de bordures standards.
class AppRadius {
  AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;
}

/// Durées d'animation standards.
class AppDurations {
  AppDurations._();

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}
