import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme/app_tokens.dart';
import 'flat_card.dart';
import 'inline_code_text.dart';
import 'status_badge.dart';

class WorkedExampleCard extends StatefulWidget {
  const WorkedExampleCard({super.key, required this.example});

  final WorkedExample example;

  @override
  State<WorkedExampleCard> createState() => _WorkedExampleCardState();
}

class _WorkedExampleCardState extends State<WorkedExampleCard> {
  int _visibleSteps = 1;

  int get _totalSteps => widget.example.steps.length;
  bool get _allVisible => _visibleSteps >= _totalSteps;

  Color _tagColor(AppPalette palette, String tag) {
    final low = tag.toLowerCase();
    if (low.contains('user') || low.contains('l7') || low.contains('app')) {
      return palette.accent;
    }
    if (low.contains('kernel') ||
        low.contains('l3') ||
        low.contains('l4') ||
        low.contains('syscall') ||
        low.contains('system call')) {
      return palette.warning;
    }
    if (low.contains('hardware') ||
        low.contains('l1') ||
        low.contains('l2') ||
        low.contains('verif') ||
        low.contains('resolv')) {
      return palette.success;
    }
    if (low.contains('contain') ||
        low.contains('alert') ||
        low.contains('error')) {
      return palette.danger;
    }
    return palette.accent;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final stepsToShow = widget.example.steps.take(_visibleSteps).toList();

    return FlatCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.route_outlined,
                size: 18,
                color: palette.accent,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  widget.example.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.sm),
            decoration: BoxDecoration(
              color: palette.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.code),
              border: Border.all(color: palette.border),
            ),
            child: InlineCodeText(
              widget.example.scenario,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: palette.textPrimary,
                  ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          for (int i = 0; i < stepsToShow.length; i++) ...[
            _StepRow(
              step: stepsToShow[i],
              tagColor: stepsToShow[i].layerTag != null
                  ? _tagColor(palette, stepsToShow[i].layerTag!)
                  : palette.accent,
            ),
            if (i < stepsToShow.length - 1)
              Padding(
                padding: const EdgeInsets.only(left: 13),
                child: Container(
                  width: 1,
                  height: AppSpacing.sm,
                  color: palette.border,
                ),
              ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (!_allVisible)
                FilledButton.icon(
                  onPressed: () {
                    setState(() => _visibleSteps = _visibleSteps + 1);
                  },
                  icon: const Icon(Icons.arrow_forward, size: 18),
                  label: Text('Next Step ($_visibleSteps/$_totalSteps)'),
                ),
              if (!_allVisible)
                OutlinedButton(
                  onPressed: () {
                    setState(() => _visibleSteps = _totalSteps);
                  },
                  child: const Text('Show All Steps'),
                ),
              if (_visibleSteps > 1)
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() => _visibleSteps = 1);
                  },
                  icon: const Icon(Icons.replay, size: 18),
                  label: const Text('Reset'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.tagColor});

  final WorkedExampleStep step;
  final Color tagColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tagColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(AppRadius.tag),
            border: Border.all(color: tagColor.withValues(alpha: 0.5)),
          ),
          child: Text(
            '${step.stepNumber}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: tagColor,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    step.title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (step.layerTag != null)
                    StatusBadge(
                      label: step.layerTag!,
                      foreground: tagColor,
                      background: tagColor.withValues(alpha: 0.12),
                      borderColor: tagColor.withValues(alpha: 0.35),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              InlineCodeText(
                step.detail,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: palette.textSecondary,
                      fontSize: 14,
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
