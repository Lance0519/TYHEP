import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

class ProgressBar extends StatelessWidget {
  const ProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 6,
  });

  final double value;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final clamped = value.clamp(0.0, 1.0);
    final fillColor = color ??
        (clamped >= 1.0 ? palette.success : palette.accent);

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.tag),
      child: Container(
        height: height,
        width: double.infinity,
        color: palette.surfaceElevated,
        child: FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: clamped,
          child: Container(color: fillColor),
        ),
      ),
    );
  }
}
