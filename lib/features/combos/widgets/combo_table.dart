import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/utils/money.dart';
import '../../../data/models/combo_item.dart';

/// Responsive zebra-striped Combo Item line table with inline quantity controls.
class ComboTable extends StatelessWidget {
  const ComboTable({
    super.key,
    required this.lines,
    required this.onQtyChanged,
    required this.onRemoveLine,
  });

  final List<ComboLine> lines;
  final void Function(String itemCode, int qty) onQtyChanged;
  final ValueChanged<String> onRemoveLine;

  static const double _minTableWidth = 680;
  static const double _codeWidth = 112;
  static const double _qtyWidth = 120;
  static const double _rateWidth = 114;
  static const double _amountWidth = 124;
  static const double _actionWidth = 48;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
        border: Border.all(color: posColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: posColors.cardShadow,
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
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
                _buildHeader(context),
                Expanded(
                  child: lines.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.spaceXl),
                            child: Text(
                              'No items added yet. Press F2 to select items from Item Help.',
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        )
                      : ListView.builder(
                          itemCount: lines.length,
                          itemBuilder: (context, index) {
                            final line = lines[index];
                            final isEven = index.isEven;
                            return _ComboRow(
                              key: ValueKey(line.itemCode),
                              line: line,
                              backgroundColor: isEven
                                  ? colorScheme.surface
                                  : posColors.cardBackground,
                              onQtyChanged: (qty) =>
                                  onQtyChanged(line.itemCode, qty),
                              onRemove: () => onRemoveLine(line.itemCode),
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

  Widget _buildHeader(BuildContext context) {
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
            width: _codeWidth,
            style: style,
          ),
          Expanded(
            child: _HeaderCell(
              label: 'Name',
              style: style,
            ),
          ),
          _HeaderCell(
            label: 'Qty',
            width: _qtyWidth,
            alignment: Alignment.center,
            style: style,
          ),
          _HeaderCell(
            label: 'Rate',
            width: _rateWidth,
            alignment: Alignment.centerRight,
            style: style,
          ),
          _HeaderCell(
            label: 'Amount',
            width: _amountWidth,
            alignment: Alignment.centerRight,
            style: style,
          ),
          const SizedBox(width: _actionWidth),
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

class _ComboRow extends StatelessWidget {
  const _ComboRow({
    super.key,
    required this.line,
    required this.backgroundColor,
    required this.onQtyChanged,
    required this.onRemove,
  });

  final ComboLine line;
  final Color backgroundColor;
  final ValueChanged<int> onQtyChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: posColors.cardBorder.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: Row(
        children: [
          _BodyCell(
            width: ComboTable._codeWidth,
            text: line.itemCode,
            style: textTheme.bodyMedium?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: _BodyCell(
              text: line.itemName,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            width: ComboTable._qtyWidth,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(
                  color: posColors.cardBorder.withValues(alpha: 0.45),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _QtyStepButton(
                  icon: Icons.remove_rounded,
                  onTap: () => onQtyChanged(line.qty - 1),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
                  child: Text(
                    '${line.qty}',
                    style: textTheme.bodyMedium?.copyWith(
                      color: posColors.cardContent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _QtyStepButton(
                  icon: Icons.add_rounded,
                  onTap: () => onQtyChanged(line.qty + 1),
                ),
              ],
            ),
          ),
          _BodyCell(
            width: ComboTable._rateWidth,
            text: Money.format(line.ratePaise),
            alignment: Alignment.centerRight,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          _BodyCell(
            width: ComboTable._amountWidth,
            text: Money.format(line.amountPaise),
            alignment: Alignment.centerRight,
            style: textTheme.bodyMedium?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(
            width: ComboTable._actionWidth,
            child: IconButton(
              onPressed: onRemove,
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
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
      alignment: alignment,
      decoration: BoxDecoration(
        border: Border(
          right: BorderSide(
            color: posColors.cardBorder.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
    return width != null ? SizedBox(width: width, child: cell) : cell;
  }
}

class _QtyStepButton extends StatelessWidget {
  const _QtyStepButton({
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
      borderRadius: BorderRadius.circular(4),
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: posColors.softBlueBar,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: posColors.fieldBorder),
        ),
        child: Icon(icon, size: 15, color: posColors.cardContent),
      ),
    );
  }
}
