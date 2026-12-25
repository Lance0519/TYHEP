import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme/app_tokens.dart';
import 'inline_code_text.dart';

class ComparisonTable extends StatelessWidget {
  const ComparisonTable({super.key, required this.table});

  final ComparisonTableData table;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colCount = table.headers.length;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: palette.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 400;
          final minColWidth = isNarrow
              ? (colCount >= 3 ? 132.0 : 148.0)
              : 164.0;
          final naturalWidth = minColWidth * colCount;
          final needsScroll = naturalWidth > constraints.maxWidth;
          final colWidth = needsScroll
              ? minColWidth
              : constraints.maxWidth / (colCount == 0 ? 1 : colCount);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (table.title != null || needsScroll)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: palette.surfaceElevated,
                    border: Border(
                      bottom: BorderSide(color: palette.border, width: 1),
                    ),
                  ),
                  child: Row(
                    children: [
                      if (table.title != null)
                        Expanded(
                          child: Text(
                            table.title!,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        )
                      else
                        const Spacer(),
                      if (needsScroll) ...[
                        const SizedBox(width: AppSpacing.xs),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Swipe',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: palette.accentText,
                              ),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.arrow_forward,
                              size: 12,
                              color: palette.accentText,
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: FixedColumnWidth(colWidth),
                  defaultVerticalAlignment: TableCellVerticalAlignment.top,
                  border: TableBorder(
                    horizontalInside: BorderSide(
                      color: palette.border,
                      width: 1,
                    ),
                    verticalInside: BorderSide(
                      color: palette.border.withValues(alpha: 0.55),
                      width: 1,
                    ),
                  ),
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: palette.surfaceElevated.withValues(alpha: 0.65),
                      ),
                      children: [
                        for (final header in table.headers)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Text(
                              header,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: palette.textPrimary,
                                height: 1.3,
                              ),
                            ),
                          ),
                      ],
                    ),
                    for (final row in table.rows)
                      TableRow(
                        children: List.generate(colCount, (i) {
                          final text = i < row.length ? row[i] : '';
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: InlineCodeText(
                              text,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: i == 0
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: i == 0
                                    ? palette.textPrimary
                                    : palette.textSecondary,
                                height: 1.35,
                              ),
                            ),
                          );
                        }),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
