import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/barcode_generate_item.dart';

/// Responsive zebra-striped table displaying the 8 Barcode Generate columns.
class BarcodeGenerateTable extends StatelessWidget {
  const BarcodeGenerateTable({
    super.key,
    required this.rows,
    required this.selectedCode,
    required this.hasLoadedOnce,
    required this.onSelect,
    required this.onMfgDateTap,
    required this.onQtyChanged,
  });

  final List<BarcodeGenerateItem> rows;
  final String? selectedCode;
  final bool hasLoadedOnce;
  final ValueChanged<String> onSelect;
  final void Function(BarcodeGenerateItem row) onMfgDateTap;
  final void Function(String code, int qty) onQtyChanged;

  static const double _minTableWidth = 960;
  static const double _codeWidth = 96;
  static const double _mrpWidth = 104;
  static const double _saleRateWidth = 104;
  static const double _ingredientsWidth = 152;
  static const double _weightWidth = 96;
  static const double _mfgDateWidth = 132;
  static const double _qtyWidth = 128;

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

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

          final tableContent = SizedBox(
            width: tableWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _BarcodeGenerateHeaderRow(),
                Expanded(
                  child: rows.isEmpty
                      ? EmptyState(
                          icon: Icons.view_week_rounded,
                          title: hasLoadedOnce
                              ? 'No items found for this group'
                              : 'Ready to load items',
                          subtitle: hasLoadedOnce
                              ? 'Try another Group filter and tap Show.'
                              : 'Choose a Group above and tap Show to populate the table.',
                        )
                      : ListView.builder(
                          itemCount: rows.length,
                          itemBuilder: (context, index) {
                            final row = rows[index];
                            final isSelected = row.code == selectedCode;
                            final backgroundColor = isSelected
                                ? posColors.selectedRow.withValues(alpha: 0.45)
                                : index.isEven
                                    ? colorScheme.surface
                                    : posColors.cardBackground;
                            return _BarcodeGenerateDataRow(
                              key: ValueKey(row.code),
                              row: row,
                              dateLabel: _dateFormat.format(
                                row.mfgDate.toLocal(),
                              ),
                              isSelected: isSelected,
                              backgroundColor: backgroundColor,
                              onTap: () => onSelect(row.code),
                              onMfgDateTap: () => onMfgDateTap(row),
                              onQtyChanged: (qty) =>
                                  onQtyChanged(row.code, qty),
                            );
                          },
                        ),
                ),
              ],
            ),
          );

          if (constraints.maxWidth >= _minTableWidth) {
            return tableContent;
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: tableContent,
          );
        },
      ),
    );
  }
}

class _BarcodeGenerateHeaderRow extends StatelessWidget {
  const _BarcodeGenerateHeaderRow();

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
            label: 'CODE',
            width: BarcodeGenerateTable._codeWidth,
            style: style,
          ),
          Expanded(
            child: _HeaderCell(
              label: 'NAME',
              style: style,
            ),
          ),
          _HeaderCell(
            label: 'MRP',
            width: BarcodeGenerateTable._mrpWidth,
            alignment: Alignment.centerRight,
            style: style,
          ),
          _HeaderCell(
            label: 'Sale Rate',
            width: BarcodeGenerateTable._saleRateWidth,
            alignment: Alignment.centerRight,
            style: style,
          ),
          _HeaderCell(
            label: 'Ingredients',
            width: BarcodeGenerateTable._ingredientsWidth,
            style: style,
          ),
          _HeaderCell(
            label: 'Weight',
            width: BarcodeGenerateTable._weightWidth,
            style: style,
          ),
          _HeaderCell(
            label: 'Date of MFG',
            width: BarcodeGenerateTable._mfgDateWidth,
            alignment: Alignment.center,
            style: style,
          ),
          _HeaderCell(
            label: 'Barcode Qty',
            width: BarcodeGenerateTable._qtyWidth,
            alignment: Alignment.center,
            showRightBorder: false,
            style: style,
          ),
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
    this.showRightBorder = true,
  });

  final String label;
  final TextStyle? style;
  final double? width;
  final Alignment alignment;
  final bool showRightBorder;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final cell = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
      alignment: alignment,
      decoration: showRightBorder
          ? BoxDecoration(
              border: Border(
                right: BorderSide(color: posColors.headerDivider),
              ),
            )
          : null,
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

class _BarcodeGenerateDataRow extends StatelessWidget {
  const _BarcodeGenerateDataRow({
    super.key,
    required this.row,
    required this.dateLabel,
    required this.isSelected,
    required this.backgroundColor,
    required this.onTap,
    required this.onMfgDateTap,
    required this.onQtyChanged,
  });

  final BarcodeGenerateItem row;
  final String dateLabel;
  final bool isSelected;
  final Color backgroundColor;
  final VoidCallback onTap;
  final VoidCallback onMfgDateTap;
  final ValueChanged<int> onQtyChanged;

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
            border: Border(
              bottom: BorderSide(color: dividerColor),
            ),
          ),
          child: Row(
            children: [
              _BodyCell(
                width: BarcodeGenerateTable._codeWidth,
                text: row.code,
                style: textTheme.bodyMedium?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Expanded(
                child: _BodyCell(
                  text: row.name,
                  style: textTheme.bodyMedium?.copyWith(
                    color: isSelected
                        ? posColors.cardContent
                        : colorScheme.onSurface,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              _BodyCell(
                width: BarcodeGenerateTable._mrpWidth,
                text: Money.format(row.mrpPaise),
                alignment: Alignment.centerRight,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              _BodyCell(
                width: BarcodeGenerateTable._saleRateWidth,
                text: Money.format(row.saleRatePaise),
                alignment: Alignment.centerRight,
                style: textTheme.bodyMedium?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              _BodyCell(
                width: BarcodeGenerateTable._ingredientsWidth,
                text: row.ingredients,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              _BodyCell(
                width: BarcodeGenerateTable._weightWidth,
                text: row.weight,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              Container(
                width: BarcodeGenerateTable._mfgDateWidth,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(right: BorderSide(color: dividerColor)),
                ),
                child: InkWell(
                  onTap: onMfgDateTap,
                  borderRadius: BorderRadius.circular(AppSizes.spaceXs),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceSm,
                      vertical: AppSizes.spaceXs,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dateLabel,
                          style: textTheme.bodySmall?.copyWith(
                            color: posColors.cardContent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: AppSizes.spaceXs),
                        Icon(
                          Icons.calendar_month_outlined,
                          size: 14,
                          color: posColors.accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: BarcodeGenerateTable._qtyWidth,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _QtyStepButton(
                      key: ValueKey('bcg_qty_dec_${row.code}'),
                      icon: Icons.remove_rounded,
                      onTap: () => onQtyChanged(row.barcodeQty - 1),
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 32),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceXs,
                        ),
                        child: Text(
                          '${row.barcodeQty}',
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(
                            color: row.barcodeQty > 0
                                ? posColors.accent
                                : colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    _QtyStepButton(
                      key: ValueKey('bcg_qty_inc_${row.code}'),
                      icon: Icons.add_rounded,
                      onTap: () => onQtyChanged(row.barcodeQty + 1),
                    ),
                  ],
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
    this.alignment = Alignment.centerLeft,
  });

  final String text;
  final TextStyle? style;
  final double? width;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final cell = Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
      alignment: alignment,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: posColors.cardBorder.withValues(alpha: 0.5),
          ),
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
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: posColors.softBlueBar,
          borderRadius: BorderRadius.circular(AppSizes.spaceXs),
          border: Border.all(color: posColors.fieldBorder),
        ),
        child: Icon(icon, size: 15, color: posColors.cardContent),
      ),
    );
  }
}
