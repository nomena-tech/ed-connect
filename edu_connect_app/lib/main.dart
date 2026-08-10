import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/network/secure_storage.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/announcement_repository_impl.dart';
import 'data/repositories/appointment_repository_impl.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/document_repository_impl.dart';
import 'data/repositories/message_repository_impl.dart';
import 'data/repositories/question_repository_impl.dart';
import 'presentation/providers/announcement_provider.dart';
import 'presentation/providers/appointment_provider.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/document_provider.dart';
import 'presentation/providers/message_provider.dart';
import 'presentation/providers/question_provider.dart';
import 'presentation/screens/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await _configureLocalNotifications();
  runApp(const EduConnectApp());
}

/// Configure le canal de notifications locales (FCM-style fallback).
Future<void> _configureLocalNotifications() async {
  try {
    final plugin = FlutterLocalNotificationsPlugin();
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await plugin.initialize(initSettings);
    await plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            AppConstants.notificationsChannelId,
            AppConstants.notificationsChannelName,
            description: 'Notifications EduConnect',
            importance: Importance.high,
          ),
        );
  } catch (_) {
    // Les notifications locales sont optionnelles — l'app reste fonctionnelle.
  }
}

class EduConnectApp extends StatelessWidget {
  const EduConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    // ── Couche réseau & stockage (singletons) ──────────────────────────
    final api = ApiClient();
    final storage = SecureStorage();

    // ── Repositories ───────────────────────────────────────────────────
    final authRepo = AuthRepositoryImpl(api, storage);
    final questionRepo = QuestionRepositoryImpl(api);
    final messageRepo = MessageRepositoryImpl(api);
    final documentRepo = DocumentRepositoryImpl(api);
    final announcementRepo = AnnouncementRepositoryImpl(api);
    final appointmentRepo = AppointmentRepositoryImpl(api);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepo)),
        ChangeNotifierProvider(create: (_) => QuestionProvider(questionRepo)),
        ChangeNotifierProvider(create: (_) => MessageProvider(messageRepo)),
        ChangeNotifierProvider(create: (_) => DocumentProvider(documentRepo)),
        ChangeNotifierProvider(
          create: (_) => AnnouncementProvider(announcementRepo),
        ),
        ChangeNotifierProvider(
          create: (_) => AppointmentProvider(appointmentRepo),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const AppRouter(),
      ),
    );
  }
}