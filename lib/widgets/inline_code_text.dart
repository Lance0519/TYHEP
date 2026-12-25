import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';

/// Renders inline `` `code` `` spans in monospace inside readable prose without
/// pulling in a heavy Markdown rendering package.
class InlineCodeText extends StatelessWidget {
  const InlineCodeText(
    this.text, {
    super.key,
    this.style,
  });

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final baseStyle = style ?? Theme.of(context).textTheme.bodyLarge!;
    final spans = <InlineSpan>[];

    final regex = RegExp(r'`([^`]+)`');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      final code = match.group(1) ?? '';
      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            margin: const EdgeInsets.symmetric(horizontal: 1),
            decoration: BoxDecoration(
              color: palette.surfaceElevated,
              borderRadius: BorderRadius.circular(AppRadius.tag),
              border: Border.all(color: palette.border, width: 0.8),
            ),
            child: Text(
              code,
              style: monoTextStyle(
                palette,
                fontSize: (baseStyle.fontSize ?? 15) - 2,
                color: palette.textPrimary,
                height: 1.25,
              ),
            ),
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    if (spans.isEmpty) {
      return Text(text, style: baseStyle);
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}
