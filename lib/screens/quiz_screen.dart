import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../state/app_store.dart';
import '../theme/app_tokens.dart';
import '../widgets/flat_card.dart';
import '../widgets/inline_code_text.dart';
import '../widgets/progress_bar.dart';
import '../widgets/status_badge.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({
    super.key,
    required this.title,
    required this.lessonId,
    required this.questions,
  });

  final String title;
  final String lessonId;
  final List<QuizQuestion> questions;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  int? _selectedOption;
  int _correctCount = 0;
  bool _finished = false;
  bool _saved = false;

  QuizQuestion get _currentQuestion => widget.questions[_currentIndex];
  bool get _answered => _selectedOption != null;
  bool get _isLastQuestion => _currentIndex >= widget.questions.length - 1;

  void _selectOption(int index) {
    if (_answered) return;
    setState(() {
      _selectedOption = index;
      if (index == _currentQuestion.correctIndex) {
        _correctCount += 1;
      }
    });
  }

  Future<void> _nextQuestion(AppStore store) async {
    if (!_isLastQuestion) {
      setState(() {
        _currentIndex += 1;
        _selectedOption = null;
      });
      return;
    }

    setState(() => _finished = true);
    if (!_saved) {
      _saved = true;
      await store.recordQuizAttempt(
        lessonId: widget.lessonId,
        score: _correctCount,
        total: widget.questions.length,
      );
    }
  }

  void _retry() {
    setState(() {
      _currentIndex = 0;
      _selectedOption = null;
      _correctCount = 0;
      _finished = false;
      _saved = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final palette = context.palette;

    if (_finished) {
      final total = widget.questions.length;
      final pct = total == 0 ? 0 : ((_correctCount / total) * 100).round();
      final passed = pct >= 80;
      final toneColor = passed ? palette.success : palette.warning;
      final toneTextColor = passed ? palette.successText : palette.warningText;

      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Results')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              FlatCard(
                accentLeftColor: toneColor,
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Icon(
                      passed
                          ? Icons.verified_outlined
                          : Icons.school_outlined,
                      size: 40,
                      color: toneTextColor,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '$pct%',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontSize: 40,
                            color: toneTextColor,
                          ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '$_correctCount of $total Correct',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    ProgressBar(
                      value: total == 0 ? 0 : _correctCount / total,
                      color: toneColor,
                      height: 8,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      passed
                          ? 'Solid recall — ready to apply this on the desk.'
                          : 'Review the lesson scenarios and retry to lock it in.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _retry,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      icon: const Icon(Icons.replay, size: 18),
                      label: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Retry', maxLines: 1),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('Done', maxLines: 1),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final question = _currentQuestion;
    final progress = (_currentIndex + 1) / widget.questions.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            runSpacing: 4,
            children: [
              Text(
                'Question ${_currentIndex + 1} of ${widget.questions.length}',
                style: Theme.of(context).textTheme.labelMedium,
              ),
              StatusBadge(
                label: 'Score $_correctCount',
                foreground: palette.accentText,
                background: palette.accent.withValues(alpha: 0.12),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ProgressBar(value: progress, color: palette.accent),
          const SizedBox(height: AppSpacing.lg),
          InlineCodeText(
            question.prompt,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontSize: 17,
                  height: 1.45,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (int i = 0; i < question.options.length; i++) ...[
            _OptionTile(
              label: String.fromCharCode(65 + i),
              text: question.options[i],
              isSelected: _selectedOption == i,
              isCorrectOption: i == question.correctIndex,
              revealed: _answered,
              onTap: () => _selectOption(i),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (_answered) ...[
            const SizedBox(height: AppSpacing.sm),
            FlatCard(
              accentLeftColor: _selectedOption == question.correctIndex
                  ? palette.success
                  : palette.danger,
              color: (_selectedOption == question.correctIndex
                      ? palette.success
                      : palette.danger)
                  .withValues(alpha: 0.08),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _selectedOption == question.correctIndex
                            ? Icons.check_circle_outline
                            : Icons.error_outline,
                        size: 18,
                        color: _selectedOption == question.correctIndex
                            ? palette.successText
                            : palette.dangerText,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        _selectedOption == question.correctIndex
                            ? 'Correct'
                            : 'Incorrect',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: _selectedOption == question.correctIndex
                                  ? palette.successText
                                  : palette.dangerText,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  InlineCodeText(
                    question.explanation,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: 14,
                          height: 1.5,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _nextQuestion(store),
                icon: Icon(
                  _isLastQuestion
                      ? Icons.assessment_outlined
                      : Icons.arrow_forward,
                  size: 18,
                ),
                label: Text(_isLastQuestion ? 'See Results' : 'Next Question'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.text,
    required this.isSelected,
    required this.isCorrectOption,
    required this.revealed,
    required this.onTap,
  });

  final String label;
  final String text;
  final bool isSelected;
  final bool isCorrectOption;
  final bool revealed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Color borderColor = palette.border;
    Color bgColor = palette.surface;
    Color badgeColor = palette.textSecondary;
    Color badgeTint = palette.textSecondary;

    if (revealed) {
      if (isCorrectOption) {
        borderColor = palette.success;
        bgColor = palette.success.withValues(alpha: 0.12);
        badgeColor = palette.successText;
        badgeTint = palette.success;
      } else if (isSelected) {
        borderColor = palette.danger;
        bgColor = palette.danger.withValues(alpha: 0.12);
        badgeColor = palette.dangerText;
        badgeTint = palette.danger;
      }
    }

    return FlatCard(
      onTap: revealed ? null : onTap,
      color: bgColor,
      borderColor: borderColor,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: badgeTint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.tag),
                border: Border.all(color: badgeTint.withValues(alpha: 0.4)),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: badgeColor,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: InlineCodeText(
                text,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: 14.5,
                      height: 1.4,
                    ),
              ),
            ),
            if (revealed && isCorrectOption)
              Icon(Icons.check, size: 18, color: palette.success),
            if (revealed && isSelected && !isCorrectOption)
              Icon(Icons.close, size: 18, color: palette.danger),
          ],
        ),
      ),
    );
  }
}
