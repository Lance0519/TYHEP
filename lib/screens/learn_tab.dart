import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/flat_card.dart';
import '../widgets/progress_bar.dart';
import '../widgets/status_badge.dart';
import 'lesson_screen.dart';

class LearnTab extends StatefulWidget {
  const LearnTab({super.key});

  @override
  State<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends State<LearnTab> {
  TrackId? _selectedTrack;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Lesson> _filteredLessons(List<Lesson> allLessons) {
    final query = _searchQuery.trim().toLowerCase();
    return allLessons.where((lesson) {
      if (_selectedTrack != null && lesson.trackId != _selectedTrack) {
        return false;
      }
      if (query.isEmpty) return true;
      return lesson.title.toLowerCase().contains(query) ||
          lesson.whyItMatters.toLowerCase().contains(query) ||
          lesson.trackId.label.toLowerCase().contains(query);
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final palette = context.palette;
    final lessons = _filteredLessons(store.curriculum.lessons);

    final isCompactWidth = MediaQuery.sizeOf(context).width < 360;

    return Scaffold(
      appBar: AppBar(
        title: const Text('NetOps Field Manual'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: isCompactWidth
                  ? Tooltip(
                      message: '100% Offline Ready',
                      child: Container(
                        width: 32,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: palette.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.tag),
                          border: Border.all(
                            color: palette.success.withValues(alpha: 0.35),
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          Icons.offline_pin_outlined,
                          size: 16,
                          color: palette.successText,
                        ),
                      ),
                    )
                  : StatusBadge(
                      label: 'OFFLINE',
                      foreground: palette.successText,
                      background: palette.success.withValues(alpha: 0.12),
                      borderColor: palette.success.withValues(alpha: 0.35),
                      icon: Icons.offline_pin_outlined,
                    ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          FlatCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Study Progress',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${store.completedCount} of ${store.totalLessons} Lessons Completed',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: store.completedCount == store.totalLessons &&
                                    store.totalLessons > 0
                                ? palette.successText
                                : palette.accentText,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ProgressBar(value: store.completionRatio, height: 8),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${store.curriculum.tracks.length} tracks · '
                  '${store.curriculum.allQuizQuestions.length} quiz questions · '
                  '${store.curriculum.cheatsheet.length} CLI commands',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _searchController,
            onChanged: (value) => setState(() => _searchQuery = value),
            decoration: InputDecoration(
              hintText: 'Search lessons (e.g., DNS, UEFI, VLAN, AD)...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                      icon: const Icon(Icons.close, size: 18),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _TrackFilterChip(
                  label: 'All (${store.totalLessons})',
                  selected: _selectedTrack == null,
                  onTap: () => setState(() => _selectedTrack = null),
                ),
                const SizedBox(width: AppSpacing.xs),
                for (final track in store.curriculum.tracks) ...[
                  _TrackFilterChip(
                    label: track.id.label,
                    selected: _selectedTrack == track.id,
                    onTap: () => setState(() => _selectedTrack = track.id),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (lessons.isEmpty)
            FlatCard(
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_outlined,
                    size: 28,
                    color: palette.textSecondary,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'No lessons match "$_searchQuery".',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            )
          else
            for (final lesson in lessons) ...[
              _LessonCard(
                lesson: lesson,
                status: store.statusForLesson(lesson.id),
                bestAttempt: store.bestAttemptForLesson(lesson.id),
                onTap: () {
                  store.openLesson(lesson.id);
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => LessonScreen(lesson: lesson),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
        ],
      ),
    );
  }
}

class _TrackFilterChip extends StatelessWidget {
  const _TrackFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: selected
          ? palette.accent.withValues(alpha: 0.16)
          : palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.code),
        side: BorderSide(
          color: selected ? palette.accent : palette.border,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: selected ? palette.accentText : palette.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.status,
    required this.bestAttempt,
    required this.onTap,
  });

  final Lesson lesson;
  final LessonStatus status;
  final QuizAttemptRecord? bestAttempt;
  final VoidCallback onTap;

  Color _statusFg(AppPalette palette) {
    return switch (status) {
      LessonStatus.completed => palette.successText,
      LessonStatus.inProgress => palette.warningText,
      LessonStatus.notStarted => palette.textSecondary,
    };
  }

  Color _statusTint(AppPalette palette) {
    return switch (status) {
      LessonStatus.completed => palette.success,
      LessonStatus.inProgress => palette.warning,
      LessonStatus.notStarted => palette.textSecondary,
    };
  }

  IconData _statusIcon() {
    return switch (status) {
      LessonStatus.completed => Icons.check_circle_outline,
      LessonStatus.inProgress => Icons.timelapse_outlined,
      LessonStatus.notStarted => Icons.radio_button_unchecked,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final statusFg = _statusFg(palette);
    final statusTint = _statusTint(palette);

    return FlatCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              StatusBadge(
                label: '${lesson.trackId.shortLabel} · ${lesson.order}',
                foreground: palette.accentText,
                background: palette.accent.withValues(alpha: 0.12),
                borderColor: palette.accent.withValues(alpha: 0.3),
              ),
              StatusBadge(
                label: status.label,
                foreground: statusFg,
                background: statusTint.withValues(alpha: 0.12),
                borderColor: statusTint.withValues(alpha: 0.3),
                icon: _statusIcon(),
              ),
              if (bestAttempt != null)
                StatusBadge(
                  label: 'Quiz ${bestAttempt!.score}/${bestAttempt!.total}',
                  foreground: bestAttempt!.percentage >= 80
                      ? palette.successText
                      : palette.warningText,
                  background: (bestAttempt!.percentage >= 80
                          ? palette.success
                          : palette.warning)
                      .withValues(alpha: 0.12),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            lesson.title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            lesson.whyItMatters,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_outlined,
                          size: 14,
                          color: palette.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${lesson.estimatedMinutes} min read',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.quiz_outlined,
                          size: 14,
                          color: palette.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${lesson.quiz.length} questions',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: palette.textSecondary,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
