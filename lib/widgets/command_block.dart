import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import 'flat_card.dart';
import 'inline_code_text.dart';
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
  bool _copiedCommand = false;
  bool _copiedExample = false;
  Timer? _commandTimer;
  Timer? _exampleTimer;

  @override
  void dispose() {
    _commandTimer?.cancel();
    _exampleTimer?.cancel();
    super.dispose();
  }

  Future<void> _copyCommand(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    _commandTimer?.cancel();
    setState(() => _copiedCommand = true);
    _commandTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _copiedCommand = false);
    });
  }

  Future<void> _copyExample(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    _exampleTimer?.cancel();
    setState(() => _copiedExample = true);
    _exampleTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _copiedExample = false);
    });
  }

  ({Color fg, Color tint}) _platformColors(AppPalette palette) {
    return switch (widget.command.platform) {
      OsPlatform.windows => (fg: palette.accentText, tint: palette.accent),
      OsPlatform.linux => (fg: palette.warningText, tint: palette.warning),
      OsPlatform.macos => (fg: palette.textPrimary, tint: palette.textPrimary),
      OsPlatform.crossPlatform => (
          fg: palette.successText,
          tint: palette.success,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final platformColors = _platformColors(palette);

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
                      foreground: platformColors.fg,
                      background: platformColors.tint.withValues(alpha: 0.12),
                      borderColor: platformColors.tint.withValues(alpha: 0.35),
                    ),
                    StatusBadge(label: widget.command.category.label),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _copyCommand(widget.command.command),
                tooltip: _copiedCommand ? 'Command copied' : 'Copy command',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: Icon(
                  _copiedCommand
                      ? Icons.check
                      : Icons.content_copy_outlined,
                  size: 18,
                  color: _copiedCommand
                      ? palette.successText
                      : palette.textSecondary,
                ),
              ),
              IconButton(
                onPressed: widget.onToggleBookmark,
                tooltip: widget.isBookmarked ? 'Remove bookmark' : 'Bookmark',
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                icon: Icon(
                  widget.isBookmarked
                      ? Icons.bookmark
                      : Icons.bookmark_border_outlined,
                  color: widget.isBookmarked
                      ? palette.warningText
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
          const SizedBox(height: AppSpacing.sm),
          Text(
            widget.command.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: 14,
                  height: 1.48,
                ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Text(
                'EXAMPLE',
                style: Theme.of(context).textTheme.labelSmall,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _copyExample(widget.command.exampleUsage),
                style: TextButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: _copiedExample
                      ? palette.successText
                      : palette.accentText,
                ),
                icon: Icon(
                  _copiedExample ? Icons.check : Icons.content_copy_outlined,
                  size: 16,
                ),
                label: Text(
                  _copiedExample ? 'Copied' : 'Copy',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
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
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(
                    Icons.info_outline,
                    size: 14,
                    color: palette.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: InlineCodeText(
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
