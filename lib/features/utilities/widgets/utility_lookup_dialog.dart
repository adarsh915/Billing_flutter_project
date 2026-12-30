import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_data_table.dart';

/// Shared searchable modal look-up dialog (`LOOK-UP USER`, `LOOK-UP CUSTOMER`, etc.).
class UtilityLookupDialog<T> extends StatefulWidget {
  const UtilityLookupDialog({
    super.key,
    required this.title,
    required this.searchHint,
    required this.items,
    required this.initialSelectedId,
    required this.columns,
    required this.itemId,
    required this.itemCells,
    required this.matchesQuery,
    this.emptyMessage = 'No matching records found.',
  });

  final String title;
  final String searchHint;
  final List<T> items;
  final String initialSelectedId;
  final List<AppDataColumn> columns;
  final String Function(T item) itemId;
  final List<String> Function(T item) itemCells;
  final bool Function(T item, String queryLower) matchesQuery;
  final String emptyMessage;

  static Future<String?> show<T>(
    BuildContext context, {
    required String title,
    required String searchHint,
    required List<T> items,
    required String initialSelectedId,
    required List<AppDataColumn> columns,
    required String Function(T item) itemId,
    required List<String> Function(T item) itemCells,
    required bool Function(T item, String queryLower) matchesQuery,
    String emptyMessage = 'No matching records found.',
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => UtilityLookupDialog<T>(
        title: title,
        searchHint: searchHint,
        items: items,
        initialSelectedId: initialSelectedId,
        columns: columns,
        itemId: itemId,
        itemCells: itemCells,
        matchesQuery: matchesQuery,
        emptyMessage: emptyMessage,
      ),
    );
  }

  @override
  State<UtilityLookupDialog<T>> createState() =>
      _UtilityLookupDialogState<T>();
}

class _UtilityLookupDialogState<T> extends State<UtilityLookupDialog<T>> {
  final TextEditingController _searchCtrl = TextEditingController();
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<T> _filteredItems() {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) return widget.items;
    return widget.items
        .where((item) => widget.matchesQuery(item, query))
        .toList();
  }

  void _confirmSelection(List<T> filtered) {
    if (filtered.isEmpty) return;
    final match = filtered.where((item) => widget.itemId(item) == _selectedId).firstOrNull ??
        filtered.first;
    Navigator.of(context).pop(widget.itemId(match));
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredItems();
    final activeId = filtered.any((item) => widget.itemId(item) == _selectedId)
        ? _selectedId
        : (filtered.isNotEmpty ? widget.itemId(filtered.first) : null);

    final viewport = MediaQuery.sizeOf(context);
    final dialogWidth =
        (viewport.width - AppSizes.spaceXl * 2).clamp(290.0, 540.0);
    final dialogHeight =
        (viewport.height - AppSizes.spaceXxl * 2).clamp(280.0, 410.0);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
        const SingleActivator(LogicalKeyboardKey.enter): () =>
            _confirmSelection(filtered),
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(AppSizes.spaceMd),
        child: Container(
          width: dialogWidth,
          height: dialogHeight,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
            border: Border.all(color: posColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: posColors.cardShadow.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                height: AppSizes.masterTitleBarHeight,
                color: posColors.headerBackground,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: posColors.onHeader,
                      size: 22,
                    ),
                    const SizedBox(width: AppSizes.spaceMd),
                    Expanded(
                      child: Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: posColors.onHeader,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    Material(
                      color: posColors.onHeader,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.spaceMd,
                            vertical: AppSizes.spaceXs,
                          ),
                          child: Text(
                            'Esc',
                            style: textTheme.bodySmall?.copyWith(
                              color: posColors.headerBackground,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceXs),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: posColors.onHeader,
                        size: 20,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              Container(
                color: posColors.softBlueBar,
                padding: const EdgeInsets.all(AppSizes.spaceMd),
                child: SizedBox(
                  height: AppSizes.masterFieldHeight,
                  child: TextField(
                    controller: _searchCtrl,
                    autofocus: true,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _confirmSelection(filtered),
                    textAlignVertical: TextAlignVertical.center,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: widget.searchHint,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: posColors.accent,
                      ),
                      suffixIcon: _searchCtrl.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close_rounded, size: 17),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {});
                              },
                            ),
                      filled: true,
                      fillColor: posColors.fieldBackground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceMd,
                        vertical: 8,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppSizes.masterFieldRadius,
                        ),
                        borderSide: BorderSide(color: posColors.fieldBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          AppSizes.masterFieldRadius,
                        ),
                        borderSide: BorderSide(
                          color: posColors.accent,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: AppDataTable(
                  columns: widget.columns,
                  rows: [
                    for (final item in filtered)
                      AppDataRow(
                        id: widget.itemId(item),
                        cells: widget.itemCells(item),
                      ),
                  ],
                  selectedId: activeId,
                  emptyMessage: widget.emptyMessage,
                  onSelect: (id) => setState(() => _selectedId = id),
                  onConfirm: (id) => Navigator.of(context).pop(id),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
