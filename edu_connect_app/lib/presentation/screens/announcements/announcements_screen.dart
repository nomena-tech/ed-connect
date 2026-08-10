import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/announcement.dart';
import '../../providers/announcement_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/user_avatar.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnnouncementProvider>();
    final auth = context.watch<AuthProvider>();

    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.announcements.isEmpty) {
      return const EmptyState(
        icon: Icons.campaign_outlined,
        title: 'Aucune annonce',
        subtitle: 'Les enseignants publieront bientôt des informations.',
      );
    }

    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.md),
        itemCount: provider.announcements.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, i) {
          final a = provider.announcements[i];
          return _AnnouncementCard(
            announcement: a,
            canDelete:
                auth.session?.user.id == a.author.id || auth.isTeacher,
            onDelete: () => provider.delete(a.id),
          );
        },
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({
    required this.announcement,
    required this.canDelete,
    required this.onDelete,
  });

  final Announcement announcement;
  final bool canDelete;
  final VoidCallback onDelete;

  Color _priorityColor() => switch (announcement.priority) {
        AnnouncementPriority.urgent => AppColors.danger,
        AnnouncementPriority.high => AppColors.warning,
        AnnouncementPriority.normal => AppColors.primary,
        AnnouncementPriority.low => AppColors.textTertiary,
      };

  IconData _priorityIcon() => switch (announcement.priority) {
        AnnouncementPriority.urgent => Icons.priority_high_rounded,
        AnnouncementPriority.high => Icons.campaign_rounded,
        AnnouncementPriority.normal => Icons.info_outline_rounded,
        AnnouncementPriority.low => Icons.low_priority_rounded,
      };

  @override
  Widget build(BuildContext context) {
    final color = _priorityColor();
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bandeau coloré latéral + priorité
          Container(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
            ),
            child: Row(
              children: [
                Icon(_priorityIcon(), color: color, size: 18),
                const SizedBox(width: 6),
                Text(
                  announcement.priority.label.toUpperCase(),
                  style: AppTypography.labelSmall.copyWith(
                    color: color,
                    letterSpacing: 0.8,
                  ),
                ),
                const Spacer(),
                if (canDelete)
                  IconButton(
                    icon: const Icon(Icons.more_horiz_rounded, size: 18),
                    onPressed: () => _showActions(context),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(announcement.title, style: AppTypography.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(announcement.content, style: AppTypography.bodyMedium),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    UserAvatar(
                      initials: announcement.author.initials,
                      userId: announcement.author.id,
                      size: 28,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            announcement.author.fullName,
                            style: AppTypography.labelMedium,
                          ),
                          Text(
                            announcement.subject,
                            style: AppTypography.labelSmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      _formatDate(announcement.publishedAt),
                      style: AppTypography.labelSmall,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.danger),
              title: const Text('Supprimer',
                  style: TextStyle(color: AppColors.danger)),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    final now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) {
      return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }
}