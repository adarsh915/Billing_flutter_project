import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';
import 'app_data_table.dart';

/// Docked or slide-over lookup card featuring a dark blue header, built-in live search bar,
/// Esc pill, close icon, and data table.
class LookupPanel extends StatefulWidget {
  const LookupPanel({
    super.key,
    this.title = 'LOOK-UP',
    required this.columns,
    required this.rows,
    required this.selectedId,
    required this.onSelect,
    this.onConfirm,
    required this.onClose,
    this.emptyMessage = 'No records available.',
    this.searchHint = 'Search by name or code...',
    this.enableSearch = true,
    this.autofocus = false,
  });

  final String title;
  final List<AppDataColumn> columns;
  final List<AppDataRow> rows;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final ValueChanged<String>? onConfirm;
  final VoidCallback onClose;
  final String emptyMessage;
  final String searchHint;
  final bool enableSearch;
  final bool autofocus;

  @override
  State<LookupPanel> createState() => _LookupPanelState();
}

class _LookupPanelState extends State<LookupPanel> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<AppDataRow> _filteredRows() {
    if (!widget.enableSearch || _query.isEmpty) return widget.rows;
    final lower = _query.toLowerCase();
    return widget.rows.where((row) {
      if (row.id.toLowerCase().contains(lower)) return true;
      for (final cell in row.cells) {
        if (cell.toLowerCase().contains(lower)) return true;
      }
      return false;
    }).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  void _handleEscape() {
    if (_query.isNotEmpty) {
      _clearSearch();
      return;
    }
    widget.onClose();
  }

  void _submitFirstMatch(List<AppDataRow> filtered) {
    if (filtered.isEmpty) return;
    final first = filtered.first;
    widget.onSelect(first.id);
    widget.onConfirm?.call(first.id);
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filteredRows = _filteredRows();

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
        border: Border.all(color: posColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: posColors.cardShadow,
            blurRadius: 12,
            offset: const Offset(0, 4),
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
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
            child: Row(
              children: [
                InkWell(
                  onTap: widget.enableSearch
                      ? () => _searchFocusNode.requestFocus()
                      : null,
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.search_rounded,
                      color: posColors.onHeader,
                      size: 22,
                    ),
                  ),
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
                    onTap: _handleEscape,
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
                  onPressed: widget.onClose,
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
          if (widget.enableSearch)
            Container(
              padding: const EdgeInsets.all(AppSizes.spaceSm),
              decoration: BoxDecoration(
                color: posColors.softBlueBar,
                border: Border(
                  bottom: BorderSide(color: posColors.cardBorder),
                ),
              ),
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape):
                      _handleEscape,
                },
                child: SizedBox(
                  height: 36,
                  child: TextField(
                    key: const ValueKey('lookup_panel_search_field'),
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: (value) =>
                        setState(() => _query = value.trim()),
                    onSubmitted: (_) => _submitFirstMatch(filteredRows),
                    textAlignVertical: TextAlignVertical.center,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: widget.searchHint,
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 16,
                        color: posColors.accent,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: _clearSearch,
                              tooltip: 'Clear search',
                              icon: Icon(
                                Icons.close_rounded,
                                size: 15,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                      filled: true,
                      fillColor: posColors.fieldBackground,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceSm,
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
            ),
          Expanded(
            child: AppDataTable(
              columns: widget.columns,
              rows: filteredRows,
              selectedId: widget.selectedId,
              onSelect: widget.onSelect,
              onConfirm: widget.onConfirm,
              emptyMessage: _query.isNotEmpty
                  ? 'No matching records.'
                  : widget.emptyMessage,
              autofocus: widget.autofocus,
            ),
          ),
        ],
      ),
    );
  }
}
