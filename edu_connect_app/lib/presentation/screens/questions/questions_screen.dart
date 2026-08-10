import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/question.dart';
import '../../providers/question_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/search_filter.dart';
import 'question_detail_screen.dart';

/// Liste des questions — recherche, filtre par matière, CRUD.
class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuestionProvider>();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => provider.load(),
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                0,
              ),
              sliver: SliverToBoxAdapter(
                child: SearchField(
                  hint: 'Rechercher une question…',
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              sliver: SliverToBoxAdapter(
                child: FilterChipGroup<String>(
                  options: const [
                    'Toutes',
                    'Maths',
                    'Physique',
                    'Informatique',
                    'Histoire',
                  ],
                  labelOf: (s) => s,
                  selected: 'Toutes',
                  onSelected: (_) {},
                ),
              ),
            ),
            if (provider.isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: CircularProgressIndicator()),
              )
            else if (provider.error != null)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(child: Text(provider.error!)),
              )
            else if (provider.questions.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.help_outline_rounded,
                  title: 'Aucune question',
                  subtitle: 'Soyez le premier à en poser une.',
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
                  itemCount: provider.questions.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final q = provider.questions[i];
                    if (_search.isNotEmpty &&
                        !q.title.toLowerCase().contains(_search.toLowerCase())) {
                      return const SizedBox.shrink();
                    }
                    return _QuestionTile(question: q);
                  },
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Poser'),
      ),
    );
  }

  void _showCreateSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _CreateQuestionSheet(),
    );
  }
}

class _QuestionTile extends StatelessWidget {
  const _QuestionTile({required this.question});

  final Question question;

  Color _statusColor() => switch (question.status) {
        QuestionStatus.open => AppColors.warning,
        QuestionStatus.answered => AppColors.success,
        QuestionStatus.closed => AppColors.textTertiary,
      };

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => QuestionDetailScreen(questionId: question.id),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primarySurface,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Text(
                      question.subject,
                      style: AppTypography.labelSmall.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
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
                      question.status.label,
                      style: AppTypography.labelSmall.copyWith(
                        color: _statusColor(),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.visibility_outlined,
                    size: 14,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${question.views}',
                    style: AppTypography.labelSmall,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                question.title,
                style: AppTypography.titleMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                question.content,
                style: AppTypography.bodySmall,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Icon(
                    Icons.account_circle_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    question.author.fullName,
                    style: AppTypography.labelSmall,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Icon(
                    Icons.forum_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${question.answers.length}',
                    style: AppTypography.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CreateQuestionSheet extends StatefulWidget {
  const _CreateQuestionSheet();

  @override
  State<_CreateQuestionSheet> createState() => _CreateQuestionSheetState();
}

class _CreateQuestionSheetState extends State<_CreateQuestionSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _content = TextEditingController();
  String _subject = 'Informatique';

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context.read<QuestionProvider>().create(
          title: _title.text.trim(),
          content: _content.text.trim(),
          subject: _subject,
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
              Text('Poser une question',
                  style: AppTypography.headlineSmall),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                  labelText: 'Titre',
                  hintText: 'Soyez précis…',
                ),
                validator: (v) =>
                    (v == null || v.trim().length < 5) ? 'Au moins 5 caractères' : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _subject,
                decoration: const InputDecoration(labelText: 'Matière'),
                items: const [
                  DropdownMenuItem(value: 'Maths', child: Text('Mathématiques')),
                  DropdownMenuItem(value: 'Physique', child: Text('Physique')),
                  DropdownMenuItem(
                      value: 'Informatique', child: Text('Informatique')),
                  DropdownMenuItem(value: 'Histoire', child: Text('Histoire')),
                ],
                onChanged: (v) => setState(() => _subject = v ?? _subject),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _content,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Décrivez votre question…',
                ),
                validator: (v) =>
                    (v == null || v.trim().length < 10) ? 'Au moins 10 caractères' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton(
                onPressed: _submit,
                child: const Text('Publier'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}