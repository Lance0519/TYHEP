import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/flat_card.dart';
import '../widgets/status_badge.dart';
import 'quiz_screen.dart';

class QuizTab extends StatelessWidget {
  const QuizTab({super.key});

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[local.month - 1]} ${local.day}';
  }

  void _launchMixedQuiz(
    BuildContext context, {
    required String title,
    required String lessonId,
    required List<QuizQuestion> pool,
    int count = 10,
  }) {
    final shuffled = List<QuizQuestion>.from(pool)..shuffle(Random());
    final selected = shuffled.take(min(count, shuffled.length)).toList();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          title: title,
          lessonId: lessonId,
          questions: selected,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final palette = context.palette;
    final allQuestions = store.curriculum.allQuizQuestions;

    return Scaffold(
      appBar: AppBar(title: const Text('Active Recall Quizzes')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FlatCard(
            accentLeftColor: palette.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quick Review (All Lessons)',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '10 randomized questions drawn from the full '
                  '${allQuestions.length}-question bank across OS, Networking, '
                  'CLI, and Helpdesk.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _launchMixedQuiz(
                      context,
                      title: 'Quick Review (Mixed)',
                      lessonId: AppStore.quickReviewLessonId,
                      pool: allQuestions,
                      count: 10,
                    ),
                    icon: const Icon(Icons.shuffle, size: 18),
                    label: const Text('Start 10-Question Quick Review'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final track in store.curriculum.tracks)
                      OutlinedButton(
                        onPressed: () {
                          final pool = store.curriculum.lessons
                              .where((l) => l.trackId == track.id)
                              .expand((l) => l.quiz)
                              .toList();
                          _launchMixedQuiz(
                            context,
                            title: '${track.id.label} Drill',
                            lessonId: 'drill-${track.id.value}',
                            pool: pool,
                            count: 8,
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: Text('${track.id.shortLabel} Drill'),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'Lesson Quizzes',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final lesson in store.curriculum.lessons) ...[
            _QuizLessonRow(
              lesson: lesson,
              best: store.bestAttemptForLesson(lesson.id),
              last: store.lastAttemptForLesson(lesson.id),
              attemptCount: store.attemptsForLesson(lesson.id).length,
              formatDate: _formatDate,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => QuizScreen(
                      title: lesson.title,
                      lessonId: lesson.id,
                      questions: lesson.quiz,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
    );
  }
}

class _QuizLessonRow extends StatelessWidget {
  const _QuizLessonRow({
    required this.lesson,
    required this.best,
    required this.last,
    required this.attemptCount,
    required this.formatDate,
    required this.onTap,
  });

  final Lesson lesson;
  final QuizAttemptRecord? best;
  final QuizAttemptRecord? last;
  final int attemptCount;
  final String Function(DateTime) formatDate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return FlatCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  children: [
                    StatusBadge(
                      label: lesson.trackId.shortLabel,
                      foreground: palette.accentText,
                      background: palette.accent.withValues(alpha: 0.12),
                    ),
                    if (best != null)
                      StatusBadge(
                        label: 'Best ${best!.score}/${best!.total} (${best!.percentage}%)',
                        foreground: best!.percentage >= 80
                            ? palette.successText
                            : palette.warningText,
                        background: (best!.percentage >= 80
                                ? palette.success
                                : palette.warning)
                            .withValues(alpha: 0.12),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  lesson.title,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  last != null
                      ? '$attemptCount ${attemptCount == 1 ? 'attempt' : 'attempts'} · Last ${formatDate(last!.completedAt)}'
                      : '${lesson.quiz.length} questions · Not attempted',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.play_arrow_outlined, color: palette.accentText),
        ],
      ),
    );
  }
}
