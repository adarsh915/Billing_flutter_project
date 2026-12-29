import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Contained dropdown box shared across utility screens (`BillSetup` & `UserRights`)
/// so closed value and chevron stay inside the box and open cleanly via `PopupMenuButton`.
class UtilityPopupBox<T> extends StatelessWidget {
  const UtilityPopupBox({
    super.key,
    required this.value,
    required this.items,
    required this.closedLabel,
    required this.itemLabelBuilder,
    required this.onSelected,
    this.width,
    this.height = 24,
    this.fontSize = 13.0,
    this.fillColor,
    this.borderColor,
    this.textColor,
    this.iconColor,
  });

  final T value;
  final List<T> items;
  final String closedLabel;
  final String Function(T) itemLabelBuilder;
  final ValueChanged<T> onSelected;
  final double? width;
  final double height;
  final double fontSize;
  final Color? fillColor;
  final Color? borderColor;
  final Color? textColor;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final centerCode = width != null && width! <= 76;

    final box = Container(
      width: width,
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: centerCode ? 5 : AppSizes.spaceSm,
      ),
      decoration: BoxDecoration(
        color: fillColor ?? posColors.fieldBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: borderColor ?? posColors.fieldBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Text(
              closedLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: centerCode ? TextAlign.center : TextAlign.left,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: fontSize,
                height: 1.15,
                color: textColor ?? colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: iconColor ?? posColors.cardContent,
          ),
        ],
      ),
    );

    return PopupMenuButton<T>(
      initialValue: value,
      onSelected: onSelected,
      tooltip: '',
      padding: EdgeInsets.zero,
      color: colorScheme.surface,
      itemBuilder: (context) => [
        for (final item in items)
          PopupMenuItem<T>(
            value: item,
            height: 34,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (item == value)
                  Icon(Icons.check_rounded, size: 15, color: posColors.accent)
                else
                  const SizedBox(width: 15),
                const SizedBox(width: AppSizes.spaceXs),
                Flexible(
                  child: Text(
                    itemLabelBuilder(item),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                      fontWeight:
                          item == value ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
      child: box,
    );
  }
}
