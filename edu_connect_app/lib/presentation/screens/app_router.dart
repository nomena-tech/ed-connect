import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import 'auth/login_screen.dart';
import 'home/home_screen.dart';

/// Routeur racine : choisit entre splash, login et home en fonction de
/// l'état d'authentification courant.
class AppRouter extends StatelessWidget {
  const AppRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: switch (auth.status) {
        AuthStatus.unknown => const _SplashScreen(key: ValueKey('splash')),
        AuthStatus.authenticating => const _SplashScreen(key: ValueKey('authenticating')),
        AuthStatus.unauthenticated => const LoginScreen(key: ValueKey('login')),
        AuthStatus.authenticated => const HomeScreen(key: ValueKey('home')),
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B4FCC), Color(0xFF06B6D4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3B4FCC).withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(Icons.school_rounded,
                  color: Colors.white, size: 44),
            ),
            const SizedBox(height: 24),
            Text('EduConnect',
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Le pont entre étudiants et enseignants',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 48),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}