import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

/// Column definition for [AppDataTable].
class AppDataColumn {
  const AppDataColumn({
    required this.label,
    this.flex = 1,
    this.width,
    this.alignment = Alignment.centerLeft,
  });

  final String label;
  final int flex;
  final double? width;
  final Alignment alignment;
}

/// Row model for [AppDataTable].
class AppDataRow {
  const AppDataRow({
    required this.id,
    required this.cells,
  });

  final String id;
  final List<String> cells;
}

/// Fast virtualized data table with selected-row tint, arrow-key navigation, and Enter to confirm.
class AppDataTable extends StatelessWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.selectedId,
    this.onSelect,
    this.onConfirm,
    this.emptyMessage = 'No records found.',
    this.autofocus = false,
  });

  final List<AppDataColumn> columns;
  final List<AppDataRow> rows;
  final String? selectedId;
  final ValueChanged<String>? onSelect;
  final ValueChanged<String>? onConfirm;
  final String emptyMessage;
  final bool autofocus;

  void _moveSelection(int delta) {
    final select = onSelect;
    if (select == null || rows.isEmpty) return;
    final currentIndex = rows.indexWhere((row) => row.id == selectedId);
    final nextIndex = currentIndex == -1
        ? 0
        : (currentIndex + delta).clamp(0, rows.length - 1);
    select(rows[nextIndex].id);
  }

  void _confirmSelection() {
    final select = onSelect;
    if (select == null || rows.isEmpty) return;
    final targetId = selectedId ?? rows.first.id;
    select(targetId);
    onConfirm?.call(targetId);
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _moveSelection(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _moveSelection(-1),
        const SingleActivator(LogicalKeyboardKey.enter): _confirmSelection,
      },
      child: Focus(
        autofocus: autofocus,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 36,
              decoration: BoxDecoration(
                color: posColors.cardBackground,
                border: Border(
                  bottom: BorderSide(color: posColors.cardBorder),
                ),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < columns.length; i++)
                    _buildHeaderCell(
                      context,
                      columns[i],
                      isLast: i == columns.length - 1,
                    ),
                ],
              ),
            ),
            Expanded(
              child: rows.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.spaceXl),
                        child: Text(
                          emptyMessage,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: rows.length,
                      itemBuilder: (context, index) {
                        final row = rows[index];
                        final select = onSelect;
                        final isSelected =
                            select != null && row.id == selectedId;
                        final rowContent = Container(
                          key: select == null ? ValueKey(row.id) : null,
                          height: AppSizes.masterLookupRowHeight,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? posColors.selectedRow
                                : Colors.transparent,
                            border: Border(
                              bottom: BorderSide(
                                color: posColors.cardBorder.withValues(
                                  alpha: 0.35,
                                ),
                              ),
                            ),
                          ),
                          child: Row(
                            children: [
                              for (var i = 0; i < columns.length; i++)
                                _buildBodyCell(
                                  context,
                                  columns[i],
                                  i < row.cells.length ? row.cells[i] : '',
                                  isSelected: isSelected,
                                  isLast: i == columns.length - 1,
                                ),
                            ],
                          ),
                        );
                        if (select == null) return rowContent;
                        return InkWell(
                          key: ValueKey(row.id),
                          onTap: () {
                            select(row.id);
                            onConfirm?.call(row.id);
                          },
                          hoverColor: posColors.cardHoverBackground,
                          child: rowContent,
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderCell(
    BuildContext context,
    AppDataColumn column, {
    required bool isLast,
  }) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    final cell = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
      alignment: column.alignment,
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: posColors.cardBorder.withValues(alpha: 0.6),
                ),
              ),
            ),
      child: Text(
        column.label.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.bodySmall?.copyWith(
          color: posColors.cardContent,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );

    if (column.width != null) {
      return SizedBox(width: column.width, child: cell);
    }
    return Expanded(flex: column.flex, child: cell);
  }

  Widget _buildBodyCell(
    BuildContext context,
    AppDataColumn column,
    String value, {
    required bool isSelected,
    required bool isLast,
  }) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final cell = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
      alignment: column.alignment,
      decoration: isLast
          ? null
          : BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: posColors.cardBorder.withValues(alpha: 0.35),
                ),
              ),
            ),
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: textTheme.bodyMedium?.copyWith(
          color: isSelected ? posColors.cardContent : colorScheme.onSurface,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );

    if (column.width != null) {
      return SizedBox(width: column.width, child: cell);
    }
    return Expanded(flex: column.flex, child: cell);
  }
}
