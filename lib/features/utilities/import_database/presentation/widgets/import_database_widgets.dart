import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/import_database.dart';

/// Engine selector (`Sql` vs `Access`) + all 8 selective import checkboxes.
class ImportScopePanel extends StatelessWidget {
  const ImportScopePanel({
    super.key,
    required this.engine,
    required this.selectedScopes,
    required this.onEngineChanged,
    required this.onToggleScope,
    required this.onSelectAll,
    required this.onClearAll,
  });

  final DatabaseSourceEngine engine;
  final Set<ImportScopeOption> selectedScopes;
  final ValueChanged<DatabaseSourceEngine> onEngineChanged;
  final void Function(ImportScopeOption scope, bool selected) onToggleScope;
  final VoidCallback onSelectAll;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceSm),
      decoration: BoxDecoration(
        color: posColors.pageBackground.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: posColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            spacing: AppSizes.spaceMd,
            runSpacing: AppSizes.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Source Type :',
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: posColors.cardContent,
                ),
              ),
              for (final option in DatabaseSourceEngine.values)
                InkWell(
                  onTap: () => onEngineChanged(option),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceSm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: engine == option
                          ? posColors.editBg
                          : colorScheme.surface,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      border: Border.all(
                        color: engine == option
                            ? posColors.editIcon
                            : posColors.fieldBorder,
                        width: engine == option ? 1.4 : 1.0,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          engine == option
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 16,
                          color: engine == option
                              ? posColors.editIcon
                              : colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSizes.spaceXs),
                        Text(
                          option.label,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: posColors.cardContent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              TextButton(
                onPressed: onSelectAll,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('All'),
              ),
              TextButton(
                onPressed: onClearAll,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('None'),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceXs),
          Wrap(
            spacing: AppSizes.spaceSm,
            runSpacing: 4,
            children: [
              for (final scope in ImportScopeOption.values)
                FilterChip(
                  selected: selectedScopes.contains(scope),
                  label: Text(scope.label),
                  visualDensity: VisualDensity.compact,
                  selectedColor: posColors.addBg,
                  checkmarkColor: posColors.addIcon,
                  backgroundColor: colorScheme.surface,
                  side: BorderSide(
                    color: selectedScopes.contains(scope)
                        ? posColors.addIcon
                        : posColors.fieldBorder,
                  ),
                  labelStyle: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: selectedScopes.contains(scope)
                        ? posColors.addIcon
                        : posColors.cardContent,
                  ),
                  onSelected: (v) => onToggleScope(scope, v),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Vertically centered connection input row with optional trailing button or password toggle.
class ImportFieldRow extends StatefulWidget {
  const ImportFieldRow({
    super.key,
    required this.label,
    required this.controller,
    this.enabled = true,
    this.obscureText = false,
    this.hintText,
    this.trailing,
  });

  final String label;
  final TextEditingController controller;
  final bool enabled;
  final bool obscureText;
  final String? hintText;
  final Widget? trailing;

  @override
  State<ImportFieldRow> createState() => _ImportFieldRowState();
}

class _ImportFieldRowState extends State<ImportFieldRow> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: SizedBox(
        height: 32,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 146,
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: widget.enabled
                      ? posColors.cardContent
                      : colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.enabled ? () => _focusNode.requestFocus() : null,
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceSm,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: widget.enabled
                        ? posColors.fieldBackground
                        : posColors.fieldReadOnlyBackground,
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                    border: Border.all(
                      color: _focused && widget.enabled
                          ? posColors.accent
                          : posColors.fieldBorder,
                      width: _focused && widget.enabled ? 1.4 : 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          focusNode: _focusNode,
                          controller: widget.controller,
                          enabled: widget.enabled,
                          obscureText: widget.obscureText && _obscured,
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 13,
                            height: 1.15,
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                            hintText: widget.hintText,
                            hintStyle: textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                      if (widget.obscureText)
                        InkWell(
                          onTap: () => setState(() => _obscured = !_obscured),
                          child: Icon(
                            _obscured
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 17,
                            color: posColors.cardContent,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (widget.trailing != null) ...[
              const SizedBox(width: AppSizes.spaceXs),
              widget.trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Right-hand panel showing selected modules before import and row counts after running.
class ImportResultPanel extends StatelessWidget {
  const ImportResultPanel({
    super.key,
    required this.summary,
    required this.selectedScopes,
    required this.selectedRowId,
    required this.onSelectRow,
  });

  final DatabaseImportSummary? summary;
  final Set<ImportScopeOption> selectedScopes;
  final String? selectedRowId;
  final ValueChanged<String> onSelectRow;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    final columns = summary == null
        ? const [
            AppDataColumn(label: 'Module', flex: 2),
            AppDataColumn(label: 'State', flex: 2),
          ]
        : const [
            AppDataColumn(label: 'Module', flex: 2),
            AppDataColumn(label: 'Source', width: 72),
            AppDataColumn(label: 'Imported', width: 82),
            AppDataColumn(label: 'Skipped', width: 74),
            AppDataColumn(label: 'Status', flex: 2),
          ];

    final rows = summary == null
        ? [
            for (final scope in ImportScopeOption.values)
              if (selectedScopes.contains(scope))
                AppDataRow(
                  id: scope.name,
                  cells: [scope.label, 'Ready to Import'],
                ),
          ]
        : [
            for (final r in summary!.moduleResults)
              AppDataRow(
                id: r.scope.name,
                cells: [
                  r.scope.label,
                  '${r.sourceRows}',
                  '${r.importedRows}',
                  '${r.skippedRows}',
                  r.statusLabel,
                ],
              ),
          ];

    return Container(
      decoration: BoxDecoration(
        color: posColors.pageBackground.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: posColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
            color: posColors.headerBackground,
            child: Row(
              children: [
                Icon(
                  summary == null
                      ? Icons.checklist_rounded
                      : Icons.fact_check_rounded,
                  size: 17,
                  color: posColors.onHeader,
                ),
                const SizedBox(width: AppSizes.spaceXs),
                Text(
                  summary == null ? 'IMPORT QUEUE' : 'IMPORT SUMMARY',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: posColors.onHeader,
                  ),
                ),
                const Spacer(),
                Text(
                  summary == null
                      ? '${selectedScopes.length} selected'
                      : '${summary!.totalImported} imported • ${summary!.durationMs} ms',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    color: posColors.onHeader.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AppDataTable(
              columns: columns,
              rows: rows,
              selectedId:
                  selectedRowId ?? (rows.isNotEmpty ? rows.first.id : null),
              onSelect: onSelectRow,
              emptyMessage: 'Select one or more modules on the left to import.',
            ),
          ),
        ],
      ),
    );
  }
}
