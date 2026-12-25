import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

class FlatCard extends StatelessWidget {
  const FlatCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.color,
    this.borderColor,
    this.accentLeftColor,
    this.onTap,
    this.borderRadius = AppRadius.card,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final Color? accentLeftColor;
  final VoidCallback? onTap;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bgColor = color ?? palette.surface;
    final outlineColor = borderColor ?? palette.border;

    Widget content = Padding(padding: padding, child: child);
    if (accentLeftColor != null) {
      content = IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: accentLeftColor),
            Expanded(child: content),
          ],
        ),
      );
    }

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      side: BorderSide(color: outlineColor, width: 1),
    );

    if (onTap != null) {
      return Material(
        color: bgColor,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: content,
        ),
      );
    }

    return Material(
      color: bgColor,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
