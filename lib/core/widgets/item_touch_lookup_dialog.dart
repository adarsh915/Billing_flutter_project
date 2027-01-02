import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/models/pos_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../utils/money.dart';
import 'master/app_data_table.dart';

/// Reusable touch-friendly item lookup modal featuring a live search bar, `Esc`/`Print`/`Enter`
/// controls, `With Stock` filter, 6-column zebra table, and integrated on-screen keyboard.
class ItemTouchLookupDialog extends StatefulWidget {
  const ItemTouchLookupDialog({
    super.key,
    required this.items,
    this.initialSelectedId,
    this.onPrint,
  });

  final List<PosItem> items;
  final String? initialSelectedId;
  final ValueChanged<PosItem>? onPrint;

  static Future<PosItem?> show(
    BuildContext context, {
    required List<PosItem> items,
    String? initialSelectedId,
    ValueChanged<PosItem>? onPrint,
  }) {
    return showDialog<PosItem>(
      context: context,
      builder: (_) => ItemTouchLookupDialog(
        items: items,
        initialSelectedId: initialSelectedId,
        onPrint: onPrint,
      ),
    );
  }

  @override
  State<ItemTouchLookupDialog> createState() => _ItemTouchLookupDialogState();
}

class _ItemTouchLookupDialogState extends State<ItemTouchLookupDialog> {
  final TextEditingController _searchController = TextEditingController();
  bool _withStockOnly = false;
  String? _selectedId;

  static const List<AppDataColumn> _columns = [
    AppDataColumn(label: 'Name', flex: 3),
    AppDataColumn(label: 'Code', width: 92),
    AppDataColumn(label: 'Expiry', width: 84, alignment: Alignment.center),
    AppDataColumn(label: 'RATE', width: 96, alignment: Alignment.centerRight),
    AppDataColumn(label: 'Stock', width: 74, alignment: Alignment.centerRight),
    AppDataColumn(label: 'MRP', width: 96, alignment: Alignment.centerRight),
  ];

  @override
  void initState() {
    super.initState();
    _selectedId = widget.initialSelectedId ??
        (widget.items.isNotEmpty ? widget.items.first.id : null);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _hasStock(PosItem item) {
    final parsed = double.tryParse(item.closingStock.trim()) ?? 0;
    return parsed > 0;
  }

  List<PosItem> _filteredItems() {
    final query = _searchController.text.trim().toLowerCase();
    return widget.items.where((item) {
      if (_withStockOnly && !_hasStock(item)) return false;
      if (query.isEmpty) return true;
      return item.name.toLowerCase().contains(query) ||
          item.id.toLowerCase().contains(query);
    }).toList();
  }

  void _insertText(String value) {
    final current = _searchController.text;
    final next = '$current$value';
    _searchController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    setState(() {});
  }

  void _backspace() {
    final current = _searchController.text;
    if (current.isEmpty) return;
    final next = current.substring(0, current.length - 1);
    _searchController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    setState(() {});
  }

  void _confirmSelection(List<PosItem> filtered) {
    if (filtered.isEmpty) return;
    final chosen = filtered.firstWhere(
      (item) => item.id == _selectedId,
      orElse: () => filtered.first,
    );
    Navigator.of(context).pop(chosen);
  }

  void _handlePrint(List<PosItem> filtered) {
    if (filtered.isEmpty || widget.onPrint == null) return;
    final chosen = filtered.firstWhere(
      (item) => item.id == _selectedId,
      orElse: () => filtered.first,
    );
    widget.onPrint!(chosen);
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final filtered = _filteredItems();
    final size = MediaQuery.sizeOf(context);
    final dialogWidth = (size.width - AppSizes.spaceXl * 2).clamp(320.0, 920.0);
    final dialogHeight =
        (size.height - AppSizes.spaceXl * 2).clamp(380.0, 680.0);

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
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top header bar: search box + Esc + Print + Enter + With Stock
              Container(
                color: posColors.headerBackground,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceLg,
                  vertical: AppSizes.spaceSm,
                ),
                child: Wrap(
                  spacing: AppSizes.spaceSm,
                  runSpacing: AppSizes.spaceSm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Icon(
                      Icons.search_rounded,
                      color: posColors.onHeader,
                      size: 24,
                    ),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: 160,
                        maxWidth: dialogWidth < 600 ? dialogWidth - 96 : 300,
                      ),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceMd,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: posColors.fieldBackground,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: posColors.fieldBorder),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                autofocus: true,
                                onChanged: (_) => setState(() {}),
                                onSubmitted: (_) => _confirmSelection(filtered),
                                textAlignVertical: TextAlignVertical.center,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: InputDecoration(
                                  isCollapsed: true,
                                  border: InputBorder.none,
                                  hintText: 'Search name or code...',
                                  hintStyle: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ),
                            if (_searchController.text.isNotEmpty) ...[
                              const SizedBox(width: AppSizes.spaceXs),
                              InkWell(
                                onTap: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: const EdgeInsets.all(2),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    _HeaderPillButton(
                      label: 'Esc',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    if (widget.onPrint != null)
                      _HeaderPillButton(
                        label: 'Print',
                        onTap: filtered.isEmpty
                            ? null
                            : () => _handlePrint(filtered),
                      ),
                    _HeaderPillButton(
                      label: 'Enter',
                      highlighted: true,
                      onTap: filtered.isEmpty
                          ? null
                          : () => _confirmSelection(filtered),
                    ),
                    InkWell(
                      onTap: () =>
                          setState(() => _withStockOnly = !_withStockOnly),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceXs,
                          vertical: 2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: _withStockOnly,
                              onChanged: (val) => setState(
                                () => _withStockOnly = val ?? false,
                              ),
                              fillColor: WidgetStateProperty.resolveWith(
                                (states) =>
                                    states.contains(WidgetState.selected)
                                        ? posColors.accent
                                        : posColors.onHeader,
                              ),
                              checkColor: posColors.onHeader,
                              materialTapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                            Text(
                              'With Stock',
                              style: textTheme.bodySmall?.copyWith(
                                color: posColors.onHeader,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Middle zebra-striped item table
              Expanded(
                child: AppDataTable(
                  columns: _columns,
                  rows: [
                    for (final item in filtered)
                      AppDataRow(
                        id: item.id,
                        cells: [
                          item.name,
                          item.id,
                          item.expiryApplied ? '${item.validityDays}d' : '-',
                          Money.format(item.saleRatePaise),
                          item.closingStock,
                          Money.format(item.mrpPaise),
                        ],
                      ),
                  ],
                  selectedId: _selectedId,
                  emptyMessage: 'No matching items found.',
                  onSelect: (id) {
                    setState(() => _selectedId = id);
                  },
                  onConfirm: (id) {
                    final match = filtered.firstWhere(
                      (item) => item.id == id,
                      orElse: () => filtered.first,
                    );
                    Navigator.of(context).pop(match);
                  },
                ),
              ),
              // Bottom touch on-screen keyboard
              _TouchKeyboard(
                onCharacter: _insertText,
                onBackspace: _backspace,
                onEnter: () => _confirmSelection(filtered),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderPillButton extends StatelessWidget {
  const _HeaderPillButton({
    required this.label,
    required this.onTap,
    this.highlighted = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final enabled = onTap != null;
    final bg = highlighted
        ? posColors.accent
        : posColors.onHeader.withValues(alpha: enabled ? 0.96 : 0.5);
    final fg = highlighted ? posColors.onHeader : posColors.headerBackground;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceLg,
            vertical: 7,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: fg,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );
  }
}

class _TouchKeyboard extends StatelessWidget {
  const _TouchKeyboard({
    required this.onCharacter,
    required this.onBackspace,
    required this.onEnter,
  });

  final ValueChanged<String> onCharacter;
  final VoidCallback onBackspace;
  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;

    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceSm),
      decoration: BoxDecoration(
        color: posColors.softBlueBar,
        border: Border(top: BorderSide(color: posColors.cardBorder)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 520;
          final keyHeight = isNarrow ? 34.0 : 42.0;
          final gap = isNarrow ? 3.0 : 5.0;

          Widget charKey(String label, {int flex = 1}) {
            return Expanded(
              flex: flex,
              child: _KeyTile(
                label: label,
                height: keyHeight,
                onTap: () => onCharacter(label),
              ),
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  for (final k in ['Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P']) ...[
                    charKey(k),
                    SizedBox(width: gap),
                  ],
                  Expanded(
                    flex: 2,
                    child: _KeyTile(
                      label: isNarrow ? '⌫' : 'B. Space',
                      height: keyHeight,
                      onTap: onBackspace,
                    ),
                  ),
                  SizedBox(width: gap),
                  Expanded(
                    flex: 2,
                    child: _KeyTile(
                      label: 'Enter',
                      height: keyHeight,
                      primary: true,
                      onTap: onEnter,
                    ),
                  ),
                ],
              ),
              SizedBox(height: gap),
              Row(
                children: [
                  for (final k in ['A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', '7', '8', '9', '0']) ...[
                    charKey(k),
                    if (k != '0') SizedBox(width: gap),
                  ],
                ],
              ),
              SizedBox(height: gap),
              Row(
                children: [
                  for (final k in ['Z', 'X', 'C', 'V', 'B', 'N', 'M', '-', '%', '4', '5', '6']) ...[
                    charKey(k),
                    if (k != '6') SizedBox(width: gap),
                  ],
                ],
              ),
              SizedBox(height: gap),
              Row(
                children: [
                  charKey('+'),
                  SizedBox(width: gap),
                  charKey('-'),
                  SizedBox(width: gap),
                  Expanded(
                    flex: 5,
                    child: _KeyTile(
                      label: 'Space',
                      height: keyHeight,
                      onTap: () => onCharacter(' '),
                    ),
                  ),
                  SizedBox(width: gap),
                  charKey('@'),
                  SizedBox(width: gap),
                  charKey('#'),
                  SizedBox(width: gap),
                  charKey('1'),
                  SizedBox(width: gap),
                  charKey('2'),
                  SizedBox(width: gap),
                  charKey('3'),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _KeyTile extends StatelessWidget {
  const _KeyTile({
    required this.label,
    required this.height,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final double height;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final radius = BorderRadius.circular(AppSizes.radiusSm);

    return SizedBox(
      height: height,
      child: Material(
        color: primary ? posColors.headerBackground : posColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: primary ? posColors.headerBackground : posColors.fieldBorder,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          hoverColor: primary ? posColors.accent : posColors.cardHoverBackground,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  label,
                  maxLines: 1,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: primary
                            ? posColors.onHeader
                            : posColors.cardContent,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
