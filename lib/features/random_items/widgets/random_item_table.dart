import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../data/models/random_item.dart';

/// Responsive zebra-striped table for Random Item entries with inline quantity controls.
class RandomItemTable extends StatelessWidget {
  const RandomItemTable({
    super.key,
    required this.lines,
    required this.selectedCode,
    required this.onSelect,
    required this.onQuantityChanged,
    required this.onRemoveLine,
    required this.onAddPressed,
  });

  final List<RandomItemLine> lines;
  final String? selectedCode;
  final ValueChanged<String> onSelect;
  final void Function(String itemCode, int quantity) onQuantityChanged;
  final ValueChanged<String> onRemoveLine;
  final VoidCallback onAddPressed;

  static const double _minTableWidth = 420;
  static const double _codeWidth = 116;
  static const double _qtyWidth = 132;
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
                const _RandomItemHeaderRow(),
                Expanded(
                  child: lines.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const EmptyState(
                                icon: Icons.casino_outlined,
                                title: 'No random items added',
                                subtitle:
                                    'Press F2 or tap Add Item to pick from Item Help.',
                              ),
                              FilledButton.icon(
                                onPressed: onAddPressed,
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add Item [F2]'),
                              ),
                              const SizedBox(height: AppSizes.spaceXl),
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
                            return _RandomItemDataRow(
                              key: ValueKey(line.itemCode),
                              line: line,
                              isSelected: isSelected,
                              backgroundColor: backgroundColor,
                              onTap: () => onSelect(line.itemCode),
                              onQuantityChanged: (qty) =>
                                  onQuantityChanged(line.itemCode, qty),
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

class _RandomItemHeaderRow extends StatelessWidget {
  const _RandomItemHeaderRow();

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
            width: RandomItemTable._codeWidth,
            alignment: Alignment.centerRight,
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
            width: RandomItemTable._qtyWidth,
            alignment: Alignment.center,
            style: style,
          ),
          const SizedBox(width: RandomItemTable._actionWidth),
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

class _RandomItemDataRow extends StatelessWidget {
  const _RandomItemDataRow({
    super.key,
    required this.line,
    required this.isSelected,
    required this.backgroundColor,
    required this.onTap,
    required this.onQuantityChanged,
    required this.onRemove,
  });

  final RandomItemLine line;
  final bool isSelected;
  final Color backgroundColor;
  final VoidCallback onTap;
  final ValueChanged<int> onQuantityChanged;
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
            border: Border(
              bottom: BorderSide(color: dividerColor),
            ),
          ),
          child: Row(
            children: [
              _BodyCell(
                width: RandomItemTable._codeWidth,
                text: line.itemCode,
                alignment: Alignment.centerRight,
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
                width: RandomItemTable._qtyWidth,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(color: dividerColor),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _QtyStepButton(
                      key: ValueKey('random_qty_dec_${line.itemCode}'),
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
                      key: ValueKey('random_qty_inc_${line.itemCode}'),
                      icon: Icons.add_rounded,
                      onTap: () => onQuantityChanged(line.quantity + 1),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: RandomItemTable._actionWidth,
                child: IconButton(
                  key: ValueKey('random_remove_${line.itemCode}'),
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
