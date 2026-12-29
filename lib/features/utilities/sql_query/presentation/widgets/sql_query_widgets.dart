import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/sql_query.dart';

/// Quick preset chips + recent query chips above the SQL editor.
class SqlQueryPresetBar extends StatelessWidget {
  const SqlQueryPresetBar({
    super.key,
    required this.presets,
    required this.history,
    required this.onSelectSql,
  });

  final List<SqlQueryPreset> presets;
  final List<String> history;
  final ValueChanged<String> onSelectSql;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      spacing: AppSizes.spaceXs,
      runSpacing: AppSizes.spaceXs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Presets :',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: posColors.cardContent,
          ),
        ),
        for (final preset in presets)
          ActionChip(
            label: Text(preset.label),
            onPressed: () => onSelectSql(preset.sql),
            visualDensity: VisualDensity.compact,
            backgroundColor: posColors.fieldBackground,
            side: BorderSide(color: posColors.fieldBorder),
            labelStyle: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: posColors.cardContent,
            ),
          ),
        if (history.isNotEmpty) ...[
          const SizedBox(width: AppSizes.spaceSm),
          PopupMenuButton<String>(
            tooltip: 'Recent SQL Queries',
            onSelected: onSelectSql,
            itemBuilder: (context) => [
              for (final sql in history)
                PopupMenuItem<String>(
                  value: sql,
                  child: Text(
                    sql,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
            ],
            child: Container(
              height: 30,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
              decoration: BoxDecoration(
                color: posColors.editBg,
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                border: Border.all(
                  color: posColors.editIcon.withValues(alpha: 0.4),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.history_rounded, size: 15, color: posColors.editIcon),
                  const SizedBox(width: AppSizes.spaceXs),
                  Text(
                    'History (${history.length})',
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: posColors.cardContent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Multiline monospace SQL editor card with explicit focus border.
class SqlQueryEditorBox extends StatefulWidget {
  const SqlQueryEditorBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.height,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final double height;

  @override
  State<SqlQueryEditorBox> createState() => _SqlQueryEditorBoxState();
}

class _SqlQueryEditorBoxState extends State<SqlQueryEditorBox> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted && _focused != widget.focusNode.hasFocus) {
      setState(() => _focused = widget.focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocusChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.focusNode.requestFocus(),
      child: Container(
        height: widget.height,
        padding: const EdgeInsets.all(AppSizes.spaceSm),
        decoration: BoxDecoration(
          color: posColors.fieldBackground,
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          border: Border.all(
            color: _focused ? posColors.accent : posColors.fieldBorder,
            width: _focused ? 1.5 : 1.0,
          ),
        ),
        child: TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          expands: true,
          maxLines: null,
          minLines: null,
          textAlignVertical: TextAlignVertical.top,
          keyboardType: TextInputType.multiline,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13.5,
            height: 1.35,
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            isCollapsed: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            hintText:
                "SELECT * FROM items;\n-- Available tables: items, bills, salesmen, audit_logs, bill_setup",
            hintStyle: TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// Renders SQL query output rows inside reusable virtualized `AppDataTable`.
class SqlQueryResultTable extends StatelessWidget {
  const SqlQueryResultTable({
    super.key,
    required this.result,
    required this.selectedRowId,
    required this.onSelectRow,
  });

  final SqlQueryResult result;
  final String? selectedRowId;
  final ValueChanged<String> onSelectRow;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    final columns = [
      for (final col in result.columns)
        AppDataColumn(label: col, flex: 1),
    ];

    final rows = [
      for (int i = 0; i < result.rows.length; i++)
        AppDataRow(id: 'row_$i', cells: result.rows[i]),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceSm,
            vertical: AppSizes.spaceXs,
          ),
          decoration: BoxDecoration(
            color: result.isWriteQuery ? posColors.cancelBg : posColors.addBg,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(
              color: (result.isWriteQuery
                      ? posColors.cancelIcon
                      : posColors.addIcon)
                  .withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Icon(
                result.isWriteQuery
                    ? Icons.edit_note_rounded
                    : Icons.check_circle_outline_rounded,
                size: 16,
                color: result.isWriteQuery
                    ? posColors.cancelIcon
                    : posColors.addIcon,
              ),
              const SizedBox(width: AppSizes.spaceXs),
              Expanded(
                child: Text(
                  result.statusMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: posColors.cardContent,
                  ),
                ),
              ),
              Text(
                '${result.executionMs} ms',
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: result.isWriteQuery
                      ? posColors.cancelIcon
                      : posColors.addIcon,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Expanded(
          child: AppDataTable(
            columns: columns,
            rows: rows,
            selectedId: selectedRowId ?? (rows.isNotEmpty ? rows.first.id : null),
            onSelect: onSelectRow,
            emptyMessage: 'Query returned 0 rows.',
          ),
        ),
      ],
    );
  }
}

/// Formats `SqlQueryResult` into Excel-friendly CSV.
String formatSqlResultCsv(SqlQueryResult result) {
  String esc(String raw) => '"${raw.replaceAll('"', '""')}"';
  final buffer = StringBuffer()
    ..writeln(result.columns.map(esc).join(','));
  for (final row in result.rows) {
    buffer.writeln(row.map(esc).join(','));
  }
  return buffer.toString();
}
