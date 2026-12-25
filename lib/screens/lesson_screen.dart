import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/comparison_table.dart';
import '../widgets/flat_card.dart';
import '../widgets/inline_code_text.dart';
import '../widgets/status_badge.dart';
import '../widgets/worked_example_card.dart';
import 'quiz_screen.dart';

class LessonScreen extends StatelessWidget {
  const LessonScreen({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final palette = context.palette;
    final isCompleted = store.isLessonCompleted(lesson.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          lesson.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: StatusBadge(
                label: lesson.trackId.shortLabel,
                foreground: palette.accentText,
                background: palette.accent.withValues(alpha: 0.12),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.xxl,
        ),
        children: [
          Text(
            lesson.title,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              StatusBadge(
                label: '${lesson.estimatedMinutes} min read',
                icon: Icons.schedule_outlined,
              ),
              StatusBadge(
                label: '${lesson.workedExamples.length} worked '
                    '${lesson.workedExamples.length == 1 ? 'example' : 'examples'}',
                icon: Icons.route_outlined,
              ),
              StatusBadge(
                label: '${lesson.quiz.length} quiz Qs',
                icon: Icons.quiz_outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),

          // 1. Why This Matters
          FlatCard(
            accentLeftColor: palette.accent,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WHY THIS MATTERS',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: palette.accentText,
                      ),
                ),
                const SizedBox(height: AppSpacing.xs),
                InlineCodeText(lesson.whyItMatters),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // 2. Core Concepts
          for (final section in lesson.sections) ...[
            Text(
              section.heading,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (section.intro != null) ...[
              const SizedBox(height: 6),
              InlineCodeText(
                section.intro!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            for (final item in section.items) ...[
              FlatCard(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InlineCodeText(
                      item.term,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontSize: 15,
                            color: palette.textPrimary,
                          ),
                    ),
                    const SizedBox(height: 6),
                    InlineCodeText(
                      item.explanation,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            color: palette.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.md),
          ],

          // 3. Comparison Tables
          if (lesson.comparisonTables.isNotEmpty) ...[
            Text(
              'Reference Tables',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final table in lesson.comparisonTables) ...[
              ComparisonTable(table: table),
              const SizedBox(height: AppSpacing.md),
            ],
          ],

          // 4. Worked Examples
          if (lesson.workedExamples.isNotEmpty) ...[
            Text(
              'Worked Troubleshooting Scenarios',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final example in lesson.workedExamples) ...[
              WorkedExampleCard(example: example),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.surface,
          border: Border(top: BorderSide(color: palette.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isCompactWidth = constraints.maxWidth < 330;
                return Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => store.toggleLessonCompleted(lesson.id),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompactWidth ? 10 : 14,
                          ),
                          foregroundColor: isCompleted
                              ? palette.successText
                              : palette.textPrimary,
                          side: BorderSide(
                            color:
                                isCompleted ? palette.success : palette.border,
                          ),
                          backgroundColor: isCompleted
                              ? palette.success.withValues(alpha: 0.1)
                              : null,
                        ),
                        icon: Icon(
                          isCompleted
                              ? Icons.check_circle
                              : Icons.check_circle_outline,
                          size: 18,
                        ),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            isCompleted
                                ? (isCompactWidth ? 'Done' : 'Completed')
                                : (isCompactWidth
                                    ? 'Complete'
                                    : 'Mark Complete'),
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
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
                        style: FilledButton.styleFrom(
                          padding: EdgeInsets.symmetric(
                            horizontal: isCompactWidth ? 10 : 14,
                          ),
                        ),
                        icon: const Icon(Icons.quiz_outlined, size: 18),
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            isCompactWidth ? 'Quiz' : 'Take Quiz',
                            maxLines: 1,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
