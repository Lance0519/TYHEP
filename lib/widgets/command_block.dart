import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'flat_card.dart';
import 'status_badge.dart';

class CommandBlock extends StatefulWidget {
  const CommandBlock({
    super.key,
    required this.command,
    required this.isBookmarked,
    required this.onToggleBookmark,
  });

  final CheatSheetCommand command;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;

  @override
  State<CommandBlock> createState() => _CommandBlockState();
}

class _CommandBlockState extends State<CommandBlock> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyToClipboard(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    _resetTimer?.cancel();
    setState(() => _copied = true);
    _resetTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  Color _platformColor(AppPalette palette) {
    return switch (widget.command.platform) {
      OsPlatform.windows => palette.accent,
      OsPlatform.linux => palette.warning,
      OsPlatform.macos => palette.textPrimary,
      OsPlatform.crossPlatform => palette.success,
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final platformColor = _platformColor(palette);

    return FlatCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: 4,
                  children: [
                    StatusBadge(
                      label: widget.command.platform.label,
                      foreground: platformColor,
                      background: platformColor.withValues(alpha: 0.12),
                      borderColor: platformColor.withValues(alpha: 0.35),
                    ),
                    StatusBadge(label: widget.command.category.label),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onToggleBookmark,
                tooltip: widget.isBookmarked ? 'Remove bookmark' : 'Bookmark',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Icon(
                  widget.isBookmarked
                      ? Icons.bookmark
                      : Icons.bookmark_border_outlined,
                  color: widget.isBookmarked
                      ? palette.warning
                      : palette.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: palette.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.code),
              border: Border.all(color: palette.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: SelectableText(
                    widget.command.command,
                    style: monoTextStyle(
                      palette,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                TextButton.icon(
                  onPressed: () => _copyToClipboard(widget.command.exampleUsage),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    foregroundColor:
                        _copied ? palette.success : palette.accent,
                  ),
                  icon: Icon(
                    _copied ? Icons.check : Icons.content_copy_outlined,
                    size: 16,
                  ),
                  label: Text(
                    _copied ? 'Copied' : 'Copy',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.command.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 14,
                  height: 1.48,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'EXAMPLE',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: palette.bg,
              borderRadius: BorderRadius.circular(AppRadius.code),
              border: Border.all(color: palette.border),
            ),
            child: SelectableText(
              widget.command.exampleUsage,
              style: monoTextStyle(
                palette,
                fontSize: 12.5,
                color: palette.textSecondary,
              ),
            ),
          ),
          if (widget.command.notes != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 14,
                  color: palette.textSecondary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    widget.command.notes!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          height: 1.4,
                        ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
