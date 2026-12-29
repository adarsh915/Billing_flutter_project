import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/customer_rate.dart';

/// Responsive zebra-striped Customer Rate Master table:
/// `Item Code` | `Name` | `Quantity` | `Rate`.
class CustomerRateTable extends StatelessWidget {
  const CustomerRateTable({
    super.key,
    required this.lines,
    required this.selectedCode,
    required this.hasPartySelected,
    required this.onSelect,
    required this.onQuantityChanged,
    required this.onEditRate,
    required this.onRemoveLine,
    required this.onAddItemPressed,
  });

  final List<CustomerRateLine> lines;
  final String? selectedCode;
  final bool hasPartySelected;
  final ValueChanged<String> onSelect;
  final void Function(String itemCode, int quantity) onQuantityChanged;
  final ValueChanged<CustomerRateLine> onEditRate;
  final ValueChanged<String> onRemoveLine;
  final VoidCallback onAddItemPressed;

  static const double _minTableWidth = 560;
  static const double _codeWidth = 112;
  static const double _qtyWidth = 132;
  static const double _rateWidth = 128;
  static const double _actionWidth = 44;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        border: Border.all(color: posColors.fieldBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth >= _minTableWidth
              ? constraints.maxWidth
              : _minTableWidth;

          final content = SizedBox(
            width: tableWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _CustomerRateHeaderRow(),
                Expanded(
                  child: lines.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              EmptyState(
                                icon: Icons.price_change_outlined,
                                title: hasPartySelected
                                    ? 'No custom rates for this party'
                                    : 'Select a Party first',
                                subtitle: hasPartySelected
                                    ? 'Tap Add Item to assign special rates.'
                                    : 'Press F2 to pick a Party Code, then add items.',
                              ),
                              if (hasPartySelected) ...[
                                FilledButton.icon(
                                  onPressed: onAddItemPressed,
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text('Add Item'),
                                ),
                                const SizedBox(height: AppSizes.spaceXl),
                              ],
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: lines.length,
                          itemBuilder: (context, index) {
                            final line = lines[index];
                            final isSelected = line.itemCode == selectedCode;
                            final backgroundColor = isSelected
                                ? posColors.selectedRow.withValues(alpha: 0.45)
                                : index.isEven
                                    ? colorScheme.surface
                                    : posColors.cardBackground;
                            return _CustomerRateDataRow(
                              key: ValueKey(line.itemCode),
                              line: line,
                              isSelected: isSelected,
                              backgroundColor: backgroundColor,
                              onTap: () => onSelect(line.itemCode),
                              onQuantityChanged: (qty) =>
                                  onQuantityChanged(line.itemCode, qty),
                              onEditRate: () => onEditRate(line),
                              onRemove: () => onRemoveLine(line.itemCode),
                            );
                          },
                        ),
                ),
              ],
            ),
          );

          if (constraints.maxWidth >= _minTableWidth) {
            return content;
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: content,
          );
        },
      ),
    );
  }
}

class _CustomerRateHeaderRow extends StatelessWidget {
  const _CustomerRateHeaderRow();

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: posColors.onHeader,
          fontWeight: FontWeight.w700,
        );

    return Container(
      height: 44,
      color: posColors.headerBackground,
      child: Row(
        children: [
          _HeaderCell(
            label: 'Item Code',
            width: CustomerRateTable._codeWidth,
            style: style,
          ),
          Expanded(
            child: _HeaderCell(
              label: 'Name',
              style: style,
            ),
          ),
          _HeaderCell(
            label: 'Quantity',
            width: CustomerRateTable._qtyWidth,
            alignment: Alignment.center,
            style: style,
          ),
          _HeaderCell(
            label: 'Rate',
            width: CustomerRateTable._rateWidth,
            alignment: Alignment.centerRight,
            style: style,
          ),
          const SizedBox(width: CustomerRateTable._actionWidth),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.label,
    required this.style,
    this.width,
    this.alignment = Alignment.centerLeft,
  });

  final String label;
  final TextStyle? style;
  final double? width;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final cell = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
      alignment: alignment,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: posColors.headerDivider),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
    return width != null ? SizedBox(width: width, child: cell) : cell;
  }
}

class _CustomerRateDataRow extends StatelessWidget {
  const _CustomerRateDataRow({
    super.key,
    required this.line,
    required this.isSelected,
    required this.backgroundColor,
    required this.onTap,
    required this.onQuantityChanged,
    required this.onEditRate,
    required this.onRemove,
  });

  final CustomerRateLine line;
  final bool isSelected;
  final Color backgroundColor;
  final VoidCallback onTap;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onEditRate;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dividerColor = posColors.cardBorder.withValues(alpha: 0.5);

    return Material(
      color: backgroundColor,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 46,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: dividerColor)),
          ),
          child: Row(
            children: [
              _BodyCell(
                width: CustomerRateTable._codeWidth,
                text: line.itemCode,
                style: textTheme.bodyMedium?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: _BodyCell(
                  text: line.name,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? posColors.cardContent
                        : colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              Container(
                width: CustomerRateTable._qtyWidth,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: dividerColor)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _QtyStepButton(
                      key: ValueKey('crm_qty_dec_${line.itemCode}'),
                      icon: Icons.remove_rounded,
                      onTap: () => onQuantityChanged(line.quantity - 1),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 34),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceSm,
                        ),
                        child: Text(
                          '${line.quantity}',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: posColors.cardContent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    _QtyStepButton(
                      key: ValueKey('crm_qty_inc_${line.itemCode}'),
                      icon: Icons.add_rounded,
                      onTap: () => onQuantityChanged(line.quantity + 1),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: CustomerRateTable._rateWidth,
                child: InkWell(
                  key: ValueKey('crm_rate_${line.itemCode}'),
                  onTap: onEditRate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceMd,
                    ),
                    alignment: Alignment.centerRight,
                    decoration: BoxDecoration(
                      border: Border(right: BorderSide(color: dividerColor)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Flexible(
                          child: Text(
                            Money.format(line.ratePaise),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              color: posColors.accent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSizes.spaceXs),
                        Icon(
                          Icons.edit_outlined,
                          size: 14,
                          color: posColors.accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: CustomerRateTable._actionWidth,
                child: IconButton(
                  key: ValueKey('crm_remove_${line.itemCode}'),
                  onPressed: onRemove,
                  tooltip: 'Remove item',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 18,
                    color: posColors.cancelIcon,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BodyCell extends StatelessWidget {
  const _BodyCell({
    required this.text,
    required this.style,
    this.width,
  });

  final String text;
  final TextStyle? style;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final cell = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(color: posColors.cardBorder.withValues(alpha: 0.5)),
        ),
      ),
      child: Tooltip(
        message: text,
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      ),
    );
    return width != null ? SizedBox(width: width, child: cell) : cell;
  }
}

class _QtyStepButton extends StatelessWidget {
  const _QtyStepButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSizes.spaceXs),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: posColors.softBlueBar,
          borderRadius: BorderRadius.circular(AppSizes.spaceXs),
          border: Border.all(color: posColors.fieldBorder),
        ),
        child: Icon(icon, size: 16, color: posColors.cardContent),
      ),
    );
  }
}
