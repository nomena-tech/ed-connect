import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/appointment.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/empty_state.dart';

/// Vue principale : liste des rendez-vous + accès au calendrier.
class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  AppointmentStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentProvider>();
    final auth = context.watch<AuthProvider>();

    final filtered = _statusFilter == null
        ? provider.appointments
        : provider.appointments
            .where((a) => a.status == _statusFilter)
            .toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: provider.load,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _NextAppointmentCard(
                  next: provider.upcoming.isEmpty
                      ? null
                      : provider.upcoming.first,
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              sliver: SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      _FilterChip(
                        label: 'Tous',
                        selected: _statusFilter == null,
                        onTap: () => setState(() => _statusFilter = null),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      ...AppointmentStatus.values.map((s) => Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.xs),
                            child: _FilterChip(
                              label: s.label,
                              selected: _statusFilter == s,
                              onTap: () =>
                                  setState(() => _statusFilter = s),
                            ),
                          )),
                    ],
                  ),
                ),
              ),
            ),
            if (provider.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.event_outlined,
                  title: 'Aucun rendez-vous',
                  subtitle: auth.isTeacher
                      ? 'Vous pouvez créer un créneau pour vos étudiants.'
                      : 'Réservez un créneau avec un enseignant.',
                  action: ElevatedButton.icon(
                    onPressed: () => _showBookingSheet(context, auth.isTeacher),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(auth.isTeacher
                        ? 'Créer un créneau'
                        : 'Réserver'),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  0,
                  AppSpacing.md,
                  AppSpacing.xl,
                ),
                sliver: SliverList.separated(
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) => _AppointmentCard(
                    appointment: filtered[i],
                    currentUserId: auth.session?.user.id ?? '',
                    isTeacher: auth.isTeacher,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showBookingSheet(context, auth.isTeacher),
        icon: const Icon(Icons.add_rounded),
        label: Text(auth.isTeacher ? 'Créneau' : 'Réserver'),
      ),
    );
  }

  void _showBookingSheet(BuildContext context, bool isTeacher) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BookingSheet(isTeacher: isTeacher),
    );
  }
}

class _NextAppointmentCard extends StatelessWidget {
  const _NextAppointmentCard({this.next});

  final Appointment? next;

  @override
  Widget build(BuildContext context) {
    if (next == null) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: const Icon(
                Icons.event_outlined,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aucun rendez-vous à venir',
                    style: AppTypography.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Planifiez votre prochain créneau.',
                    style: AppTypography.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final a = next!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'PROCHAIN RENDEZ-VOUS',
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.textInverse.withValues(alpha: 0.85),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            a.subject,
            style: AppTypography.headlineSmall.copyWith(
              color: AppColors.textInverse,
            ),
          ),
          if (a.topic != null) ...[
            const SizedBox(height: 2),
            Text(
              a.topic!,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textInverse.withValues(alpha: 0.85),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 18,
                color: AppColors.textInverse.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 6),
              Text(
                _formatRange(a.startAt, a.endAt),
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.textInverse,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatRange(DateTime start, DateTime end) {
    final sameDay = start.year == end.year &&
        start.month == end.month &&
        start.day == end.day;
    final startStr =
        '${start.day.toString().padLeft(2, '0')}/${start.month.toString().padLeft(2, '0')} '
        '${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
    if (!sameDay) {
      return '$startStr → …';
    }
    final endStr =
        '${end.hour.toString().padLeft(2, '0')}:${end.minute.toString().padLeft(2, '0')}';
    return '$startStr – $endStr';
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primarySurface,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.3)
            : AppColors.border,
      ),
      labelStyle: AppTypography.labelMedium.copyWith(
        color: selected ? AppColors.primary : AppColors.textPrimary,
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    required this.appointment,
    required this.currentUserId,
    required this.isTeacher,
  });

  final Appointment appointment;
  final String currentUserId;
  final bool isTeacher;

  Color _statusColor() => switch (appointment.status) {
        AppointmentStatus.pending => AppColors.warning,
        AppointmentStatus.confirmed => AppColors.success,
        AppointmentStatus.declined => AppColors.danger,
        AppointmentStatus.cancelled => AppColors.textTertiary,
        AppointmentStatus.completed => AppColors.primary,
      };

  @override
  Widget build(BuildContext context) {
    final other = appointment.teacher.id == currentUserId
        ? appointment.student
        : appointment.teacher;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    appointment.subject,
                    style: AppTypography.titleLarge,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor().withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    appointment.status.label,
                    style: AppTypography.labelSmall.copyWith(
                      color: _statusColor(),
                    ),
                  ),
                ),
              ],
            ),
            if (appointment.topic != null) ...[
              const SizedBox(height: 2),
              Text(appointment.topic!, style: AppTypography.bodySmall),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  _formatFullDate(appointment.startAt),
                  style: AppTypography.labelMedium,
                ),
                const SizedBox(width: AppSpacing.sm),
                Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${_h(appointment.startAt)} – ${_h(appointment.endAt)}',
                  style: AppTypography.labelMedium,
                ),
              ],
            ),
            if (other != null) ...[
              const SizedBox(height: 6),
              Text(
                'Avec ${other.fullName}',
                style: AppTypography.bodySmall,
              ),
            ],
            if (isTeacher && appointment.status == AppointmentStatus.pending) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context
                          .read<AppointmentProvider>()
                          .updateStatus(
                            appointment.id,
                            AppointmentStatus.declined,
                          ),
                      icon: const Icon(Icons.close_rounded, size: 16),
                      label: const Text('Refuser'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        side: BorderSide(color: AppColors.danger),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context
                          .read<AppointmentProvider>()
                          .updateStatus(
                            appointment.id,
                            AppointmentStatus.confirmed,
                          ),
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Confirmer'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatFullDate(DateTime d) {
    const months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String _h(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

class _BookingSheet extends StatefulWidget {
  const _BookingSheet({required this.isTeacher});

  final bool isTeacher;

  @override
  State<_BookingSheet> createState() => _BookingSheetState();
}

class _BookingSheetState extends State<_BookingSheet> {
  final _formKey = GlobalKey<FormState>();
  final _teacherId = TextEditingController();
  final _studentId = TextEditingController();
  final _subject = TextEditingController(text: 'Cours particulier');
  final _topic = TextEditingController();
  final _location = TextEditingController();
  DateTime _start = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _time = const TimeOfDay(hour: 14, minute: 0);

  @override
  void dispose() {
    _teacherId.dispose();
    _studentId.dispose();
    _subject.dispose();
    _topic.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null) setState(() => _start = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final start = DateTime(
      _start.year,
      _start.month,
      _start.day,
      _time.hour,
      _time.minute,
    );
    final end = start.add(const Duration(minutes: 30));
    final ok = await context.read<AppointmentProvider>().create(
          teacherId: _teacherId.text.trim(),
          subject: _subject.text.trim(),
          topic: _topic.text.trim().isEmpty ? null : _topic.text.trim(),
          startAt: start,
          endAt: end,
          location:
              _location.text.trim().isEmpty ? null : _location.text.trim(),
        );
    if (!mounted) return;
    if (ok) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.isTeacher ? 'Créer un créneau' : 'Réserver un créneau',
                style: AppTypography.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _teacherId,
                decoration: InputDecoration(
                  labelText: widget.isTeacher
                      ? 'ID étudiant (optionnel)'
                      : 'ID enseignant',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: widget.isTeacher
                    ? null
                    : (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _subject,
                decoration: const InputDecoration(
                  labelText: 'Sujet',
                  prefixIcon: Icon(Icons.subject_rounded),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Requis' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _topic,
                decoration: const InputDecoration(
                  labelText: 'Thème (optionnel)',
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        '${_start.day.toString().padLeft(2, '0')}/${_start.month.toString().padLeft(2, '0')}/${_start.year}',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickTime,
                      icon: const Icon(Icons.access_time_rounded),
                      label: Text(
                        '${_time.hour.toString().padLeft(2, '0')}:${_time.minute.toString().padLeft(2, '0')}',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(
                  labelText: 'Lieu (optionnel)',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: _submit,
                child: Text(widget.isTeacher ? 'Créer' : 'Réserver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}