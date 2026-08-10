import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../domain/entities/question.dart';
import '../../providers/auth_provider.dart';
import '../../providers/question_provider.dart';
import '../../widgets/user_avatar.dart';

class QuestionDetailScreen extends StatefulWidget {
  const QuestionDetailScreen({super.key, required this.questionId});

  final String questionId;

  @override
  State<QuestionDetailScreen> createState() => _QuestionDetailScreenState();
}

class _QuestionDetailScreenState extends State<QuestionDetailScreen> {
  final _answerCtrl = TextEditingController();
  Question? _question;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final q = await context.read<QuestionProvider>().getById(widget.questionId);
    if (!mounted) return;
    setState(() {
      _question = q;
      _loading = false;
    });
  }

  @override
  void dispose() {
    _answerCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitAnswer() async {
    if (_answerCtrl.text.trim().isEmpty) return;
    final ok = await context.read<QuestionProvider>().addAnswer(
          questionId: widget.questionId,
          content: _answerCtrl.text.trim(),
        );
    if (!mounted) return;
    if (ok) {
      _answerCtrl.clear();
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    final q = _question;
    if (q == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Question introuvable')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Question')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q.subject,
                        style: AppTypography.labelMedium.copyWith(
                          color: AppColors.textInverse.withValues(alpha: 0.9),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        q.title,
                        style: AppTypography.headlineSmall.copyWith(
                          color: AppColors.textInverse,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          UserAvatar(
                            initials: q.author.initials,
                            userId: q.author.id,
                            size: 28,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            q.author.fullName,
                            style: AppTypography.bodySmall.copyWith(
                              color: AppColors.textInverse.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(q.content, style: AppTypography.bodyLarge),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  '${q.answers.length} réponse${q.answers.length > 1 ? 's' : ''}',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                ...q.answers.map((a) => _AnswerCard(answer: a)),
              ],
            ),
          ),
          // Zone de saisie — visible pour tous (étudiants peuvent suggérer)
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md + MediaQuery.of(context).viewInsets.bottom,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _answerCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Votre réponse…',
                    ),
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.newline,
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                IconButton.filled(
                  onPressed: _submitAnswer,
                  icon: const Icon(Icons.send_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({required this.answer});

  final Answer answer;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: answer.accepted
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.border,
          width: answer.accepted ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                initials: answer.author.initials,
                userId: answer.author.id,
                size: 32,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                answer.author.fullName,
                style: AppTypography.titleMedium,
              ),
              if (answer.accepted) ...[
                const SizedBox(width: AppSpacing.xs),
                Icon(Icons.verified_rounded,
                    color: AppColors.success, size: 18),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(answer.content, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }
}