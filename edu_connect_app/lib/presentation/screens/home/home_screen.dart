import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/document_provider.dart';
import '../../providers/message_provider.dart';
import '../../providers/question_provider.dart';
import '../../widgets/user_avatar.dart';
import '../announcements/announcements_screen.dart';
import '../appointments/appointments_screen.dart';
import '../documents/documents_screen.dart';
import '../messages/messages_screen.dart';
import '../profile/profile_screen.dart';
import '../questions/questions_screen.dart';

/// Écran principal après login. Contient la NavigationBar et le drawer.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final _tabs = const [
    QuestionsScreen(),
    MessagesScreen(),
    DocumentsScreen(),
    AnnouncementsScreen(),
    AppointmentsScreen(),
  ];

  final _titles = const [
    'Questions',
    'Messages',
    'Documents',
    'Annonces',
    'Rendez-vous',
  ];

  final _icons = const [
    Icons.help_outline_rounded,
    Icons.chat_bubble_outline_rounded,
    Icons.folder_outlined,
    Icons.campaign_outlined,
    Icons.event_outlined,
  ];

  @override
  void initState() {
    super.initState();
    // Pré-charge les données globales après login.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<QuestionProvider>().load();
      context.read<MessageProvider>().loadConversations();
      context.read<DocumentProvider>().load();
      context.read<AnnouncementProvider>().load();
      context.read<AppointmentProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.session?.user;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => _showNotifications(context),
          ),
        ],
      ),
      drawer: _AppDrawer(user: user),
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (var i = 0; i < _tabs.length; i++)
            NavigationDestination(
              icon: Icon(_icons[i]),
              selectedIcon: Icon(_icons[i], color: AppColors.primary),
              label: _titles[i],
            ),
        ],
      ),
      floatingActionButton: _index == 0 || _index == 4
          ? FloatingActionButton.extended(
              onPressed: () => _onFab(context),
              icon: Icon(_index == 0
                  ? Icons.add_rounded
                  : Icons.event_available_rounded),
              label: Text(_index == 0 ? 'Poser' : 'Réserver'),
            )
          : null,
    );
  }

  void _onFab(BuildContext context) {
    // Stub — l'écran dédié de création s'ouvre dans la sous-page.
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Notifications', style: AppTypography.headlineSmall),
            const SizedBox(height: AppSpacing.md),
            const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.xl),
                child: Text('Aucune nouvelle notification'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({required this.user});

  final dynamic user;

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UserAvatar(
                    initials: auth.session?.user.initials ?? '?',
                    userId: auth.session?.user.id,
                    size: 64,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    auth.session?.user.fullName ?? '—',
                    style: AppTypography.headlineSmall.copyWith(
                      color: AppColors.textInverse,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    auth.session?.user.role.label ?? '',
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textInverse.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ListTile(
              leading: const Icon(Icons.person_outline_rounded),
              title: const Text('Mon profil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const ProfileScreen(),
                ));
              },
            ),
            const ListTile(
              leading: Icon(Icons.settings_outlined),
              title: Text('Paramètres'),
            ),
            const ListTile(
              leading: Icon(Icons.help_outline_rounded),
              title: Text('Aide & support'),
            ),
            const Spacer(),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
              title: const Text('Se déconnecter',
                  style: TextStyle(color: AppColors.danger)),
              onTap: () async {
                Navigator.pop(context);
                await context.read<AuthProvider>().logout();
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }
}