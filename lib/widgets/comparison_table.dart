import 'package:material_ui/material_ui.dart';

import '../models/content.dart';
import '../theme/app_tokens.dart';

class ComparisonTable extends StatelessWidget {
  const ComparisonTable({super.key, required this.table});

  final ComparisonTableData table;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: palette.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (table.title != null)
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
              child: Text(
                table.title!,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 42,
              dataRowMinHeight: 44,
              dataRowMaxHeight: 84,
              columnSpacing: 20,
              horizontalMargin: 14,
              dividerThickness: 1,
              headingRowColor: WidgetStateProperty.all(
                palette.surfaceElevated.withValues(alpha: 0.65),
              ),
              border: TableBorder(
                horizontalInside: BorderSide(color: palette.border, width: 1),
                verticalInside: BorderSide(
                  color: palette.border.withValues(alpha: 0.55),
                  width: 1,
                ),
              ),
              columns: table.headers
                  .map(
                    (h) => DataColumn(
                      label: Text(
                        h,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: palette.textPrimary,
                        ),
                      ),
                    ),
                  )
                  .toList(growable: false),
              rows: table.rows
                  .map(
                    (row) => DataRow(
                      cells: List.generate(table.headers.length, (i) {
                        final text = i < row.length ? row[i] : '';
                        return DataCell(
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 210),
                            child: Text(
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
                          ),
                        );
                      }),
                    ),
                  )
                  .toList(growable: false),
            ),
          ),
        ],
      ),
    );
  }
}
