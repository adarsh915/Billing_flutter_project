import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_sizes.dart';
import '../utils/money.dart';
import '../widgets/master/app_data_table.dart';
import '../../data/models/pos_item.dart';

/// Shared modal `ITEM HELP` lookup dialog reusable across Barcode Printing, Combo Item,
/// Billing, and any other screen that selects items.
class ItemHelpDialog extends StatefulWidget {
  const ItemHelpDialog({
    super.key,
    required this.items,
    required this.initialSelectedId,
    this.onPrint,
    this.title = 'ITEM HELP',
  });

  final List<PosItem> items;
  final String? initialSelectedId;
  final ValueChanged<PosItem>? onPrint;
  final String title;

  static Future<PosItem?> show(
    BuildContext context, {
    required List<PosItem> items,
    required String? initialSelectedId,
    ValueChanged<PosItem>? onPrint,
    String title = 'ITEM HELP',
  }) {
    return showDialog<PosItem>(
      context: context,
      builder: (_) => ItemHelpDialog(
        items: items,
        initialSelectedId: initialSelectedId,
        onPrint: onPrint,
        title: title,
      ),
    );
  }

  @override
  State<ItemHelpDialog> createState() => _ItemHelpDialogState();
}

class _ItemHelpDialogState extends State<ItemHelpDialog> {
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

  void _confirmSelection(List<PosItem> filtered) {
    if (filtered.isEmpty) return;
    final selected = filtered.firstWhere(
      (item) => item.id == _selectedId,
      orElse: () => filtered.first,
    );
    Navigator.of(context).pop(selected);
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);
    final dialogWidth =
        (size.width - AppSizes.spaceXxl * 2).clamp(280.0, 920.0);
    final dialogHeight = (size.height - 96).clamp(320.0, 560.0);
    final filtered = _filteredItems();

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).pop(),
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(AppSizes.spaceLg),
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
              Container(
                height: 48,
                color: posColors.headerBackground,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
                child: Row(
                  children: [
                    Icon(
                      Icons.help_rounded,
                      color: posColors.brandIcon,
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
                padding: const EdgeInsets.all(AppSizes.spaceMd),
                decoration: BoxDecoration(
                  color: posColors.softBlueBar,
                  border: Border(
                    bottom: BorderSide(color: posColors.cardBorder),
                  ),
                ),
                child: Wrap(
                  spacing: AppSizes.spaceMd,
                  runSpacing: AppSizes.spaceSm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(
                      width: (dialogWidth - 360).clamp(180.0, 280.0),
                      height: 36,
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (_) => setState(() {}),
                        onSubmitted: (_) => _confirmSelection(filtered),
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          hintText: 'Search name or code...',
                          prefixIcon:
                              const Icon(Icons.search_rounded, size: 18),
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
                    _ToolbarChipButton(
                      label: 'Esc',
                      onTap: () => Navigator.of(context).pop(),
                    ),
                    if (widget.onPrint != null)
                      _ToolbarChipButton(
                        label: 'Print',
                        onTap: filtered.isEmpty
                            ? null
                            : () {
                                final selected = filtered.firstWhere(
                                  (item) => item.id == _selectedId,
                                  orElse: () => filtered.first,
                                );
                                widget.onPrint!(selected);
                              },
                      ),
                    _ToolbarChipButton(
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
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Checkbox(
                              value: _withStockOnly,
                              visualDensity: VisualDensity.compact,
                              onChanged: (val) => setState(
                                () => _withStockOnly = val ?? false,
                              ),
                            ),
                            Text(
                              'With Stock',
                              style: textTheme.bodySmall?.copyWith(
                                color: posColors.cardContent,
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
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const minTableWidth = 660.0;
                    final table = AppDataTable(
                      columns: _columns,
                      rows: [
                        for (final item in filtered)
                          AppDataRow(
                            id: item.id,
                            cells: [
                              item.name,
                              item.id,
                              item.expiryApplied
                                  ? '${item.validityDays}d'
                                  : '—',
                              Money.format(item.saleRatePaise),
                              item.closingStock,
                              Money.format(item.mrpPaise),
                            ],
                          ),
                      ],
                      selectedId: _selectedId,
                      onSelect: (id) => setState(() => _selectedId = id),
                      onConfirm: (id) {
                        final match = filtered.firstWhere(
                          (item) => item.id == id,
                          orElse: () => filtered.first,
                        );
                        Navigator.of(context).pop(match);
                      },
                      emptyMessage: 'No matching items found.',
                    );

                    if (constraints.maxWidth >= minTableWidth) {
                      return table;
                    }

                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: SizedBox(width: minTableWidth, child: table),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToolbarChipButton extends StatelessWidget {
  const _ToolbarChipButton({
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

    return SizedBox(
      height: 34,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor:
              highlighted ? posColors.accent : posColors.fieldBackground,
          foregroundColor:
              highlighted ? posColors.onHeader : posColors.cardContent,
          side: BorderSide(
            color: highlighted ? posColors.accent : posColors.fieldBorder,
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: highlighted ? posColors.onHeader : posColors.cardContent,
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
    );
  }
}
