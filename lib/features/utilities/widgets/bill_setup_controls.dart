import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Responsive vertical sizing tokens so all 3 columns fit with zero scroll at
/// 1280x720 shell height (568px), laptop heights (>=650px), and 1920x1080 (928px)
/// while preserving clean vertical spacing across Yes/No selectboxes and inputs.
@immutable
class BillSetupMetrics {
  const BillSetupMetrics({
    required this.inputHeight,
    required this.addressHeight,
    required this.selectHeight,
    required this.companyBannerHeight,
    required this.companyBoxHeight,
    required this.rowPaddingV,
    required this.selectRowPaddingV,
    required this.rulesRowPaddingV,
    required this.fontSize,
  });

  final double inputHeight;
  final double addressHeight;
  final double selectHeight;
  final double companyBannerHeight;
  final double companyBoxHeight;
  final double rowPaddingV;
  final double selectRowPaddingV;
  final double rulesRowPaddingV;
  final double fontSize;

  static const compact = BillSetupMetrics(
    inputHeight: 29,
    addressHeight: 34,
    selectHeight: 24,
    companyBannerHeight: 28,
    companyBoxHeight: 23,
    rowPaddingV: 0.25,
    selectRowPaddingV: 0.5,
    rulesRowPaddingV: 2.75,
    fontSize: 12.5,
  );

  static const medium = BillSetupMetrics(
    inputHeight: 30,
    addressHeight: 42,
    selectHeight: 25,
    companyBannerHeight: 33,
    companyBoxHeight: 25,
    rowPaddingV: 1.5,
    selectRowPaddingV: 1.5,
    rulesRowPaddingV: 3.25,
    fontSize: 12.5,
  );

  static const regular = BillSetupMetrics(
    inputHeight: 33,
    addressHeight: 54,
    selectHeight: 28,
    companyBannerHeight: 40,
    companyBoxHeight: 30,
    rowPaddingV: 1.5,
    selectRowPaddingV: 2.0,
    rulesRowPaddingV: 4.0,
    fontSize: 13.0,
  );

  static BillSetupMetrics forHeight(double maxHeight) {
    if (maxHeight >= 740) return regular;
    if (maxHeight >= 650) return medium;
    return compact;
  }
}

/// Dark-blue circular icon badge matching the reference Bill Setup layout.
class BillSetupLeadingBadge extends StatelessWidget {
  const BillSetupLeadingBadge({
    super.key,
    required this.icon,
  });

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    return Container(
      width: 19,
      height: 19,
      decoration: BoxDecoration(
        color: posColors.headerBackground,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 11.5, color: posColors.onHeader),
    );
  }
}

/// Label + text input row using explicit `InputDecoration.constraints` so the visible
/// border expands to full `metrics.inputHeight` (`29px` compact / `33px` regular).
class BillSetupTextRow extends StatelessWidget {
  const BillSetupTextRow({
    super.key,
    required this.label,
    required this.controller,
    this.metrics = BillSetupMetrics.compact,
    this.labelWidth = 128,
    this.fieldWidth,
    this.maxLines = 1,
    this.textAlign = TextAlign.left,
    this.keyboardType,
    this.inputFormatters,
    this.textColor,
    this.trailing,
  });

  final String label;
  final TextEditingController controller;
  final BillSetupMetrics metrics;
  final double labelWidth;
  final double? fieldWidth;
  final int maxLines;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Color? textColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMulti = maxLines > 1;
    final h = isMulti ? metrics.addressHeight : metrics.inputHeight;

    final field = TextField(
      controller: controller,
      minLines: maxLines,
      maxLines: maxLines,
      textAlign: textAlign,
      textAlignVertical:
          isMulti ? TextAlignVertical.top : TextAlignVertical.center,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: textTheme.bodySmall?.copyWith(
        fontSize: metrics.fontSize,
        color: textColor ?? colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        isDense: true,
        constraints: BoxConstraints(minHeight: h, maxHeight: h),
        filled: true,
        fillColor: posColors.fieldBackground,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSizes.spaceSm,
          vertical: isMulti ? 3 : 6,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          borderSide: BorderSide(color: posColors.fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          borderSide: BorderSide(color: posColors.accent, width: 1.4),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: metrics.rowPaddingV),
      child: Row(
        crossAxisAlignment:
            isMulti ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(top: isMulti ? 5 : 0),
            child: SizedBox(
              width: labelWidth,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceXs),
          if (fieldWidth != null)
            SizedBox(width: fieldWidth, child: field)
          else
            Expanded(child: field),
          if (trailing != null) ...[
            const SizedBox(width: AppSizes.spaceXs),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Contained dropdown box powered by `PopupMenuButton` so text and arrow stay inside the box.
class BillSetupPopupBox<T> extends StatelessWidget {
  const BillSetupPopupBox({
    super.key,
    required this.value,
    required this.items,
    required this.closedLabel,
    required this.itemLabelBuilder,
    required this.onSelected,
    this.width,
    this.height = 24,
    this.fontSize = 12.5,
  });

  final T value;
  final List<T> items;
  final String closedLabel;
  final String Function(T) itemLabelBuilder;
  final ValueChanged<T> onSelected;
  final double? width;
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final box = Container(
      width: width,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
      decoration: BoxDecoration(
        color: posColors.fieldBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: posColors.fieldBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              closedLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontSize: fontSize,
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color: posColors.cardContent,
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
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: 12.5,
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

/// Yes/No dropdown row showing `Y`/`N` inside box and `Yes (Y)`/`No (N)` in popup.
class BillSetupYesNoRow extends StatelessWidget {
  const BillSetupYesNoRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.metrics = BillSetupMetrics.compact,
    this.icon,
    this.labelWidth,
    this.fieldWidth = 66,
    this.alignLeftWithLabelWidth = false,
    this.useRulesSpacing = false,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final BillSetupMetrics metrics;
  final IconData? icon;
  final double? labelWidth;
  final double fieldWidth;
  final bool alignLeftWithLabelWidth;
  final bool useRulesSpacing;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textTheme.bodySmall?.copyWith(
        fontSize: 12,
        color: posColors.cardContent,
        fontWeight: FontWeight.w700,
      ),
    );

    final dropdown = BillSetupPopupBox<bool>(
      value: value,
      items: const [true, false],
      closedLabel: value ? 'Y' : 'N',
      itemLabelBuilder: (v) => v ? 'Yes (Y)' : 'No (N)',
      width: fieldWidth,
      height: metrics.selectHeight,
      fontSize: metrics.fontSize,
      onSelected: onChanged,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: useRulesSpacing
            ? metrics.rulesRowPaddingV
            : metrics.selectRowPaddingV,
      ),
      child: SizedBox(
        height: metrics.selectHeight,
        child: Row(
          children: [
            if (icon != null) ...[
              BillSetupLeadingBadge(icon: icon!),
              const SizedBox(width: AppSizes.spaceSm),
            ],
            if (alignLeftWithLabelWidth && labelWidth != null) ...[
              SizedBox(width: labelWidth, child: labelWidget),
              const SizedBox(width: AppSizes.spaceXs),
              dropdown,
            ] else ...[
              Expanded(child: labelWidget),
              const SizedBox(width: AppSizes.spaceXs),
              dropdown,
            ],
          ],
        ),
      ),
    );
  }
}

/// Dropdown row using `BillSetupPopupBox`.
class BillSetupDropdownRow<T> extends StatelessWidget {
  const BillSetupDropdownRow({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
    this.metrics = BillSetupMetrics.compact,
    this.closedLabelBuilder,
    this.icon,
    this.labelWidth,
    this.fieldWidth = 66,
    this.alignLeftWithLabelWidth = false,
    this.useRulesSpacing = false,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) labelBuilder;
  final String Function(T)? closedLabelBuilder;
  final ValueChanged<T> onChanged;
  final BillSetupMetrics metrics;
  final IconData? icon;
  final double? labelWidth;
  final double fieldWidth;
  final bool alignLeftWithLabelWidth;
  final bool useRulesSpacing;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    final labelWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: textTheme.bodySmall?.copyWith(
        fontSize: 12,
        color: posColors.cardContent,
        fontWeight: FontWeight.w700,
      ),
    );

    final dropdown = BillSetupPopupBox<T>(
      value: value,
      items: items,
      closedLabel: closedLabelBuilder != null
          ? closedLabelBuilder!(value)
          : labelBuilder(value),
      itemLabelBuilder: labelBuilder,
      width: fieldWidth > 0 ? fieldWidth : null,
      height: metrics.selectHeight,
      fontSize: metrics.fontSize,
      onSelected: onChanged,
    );

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: useRulesSpacing
            ? metrics.rulesRowPaddingV
            : metrics.selectRowPaddingV,
      ),
      child: SizedBox(
        height: metrics.selectHeight,
        child: Row(
          children: [
            if (icon != null) ...[
              BillSetupLeadingBadge(icon: icon!),
              const SizedBox(width: AppSizes.spaceSm),
            ],
            if (alignLeftWithLabelWidth && labelWidth != null) ...[
              SizedBox(width: labelWidth, child: labelWidget),
              const SizedBox(width: AppSizes.spaceXs),
              if (fieldWidth <= 0) Expanded(child: dropdown) else dropdown,
            ] else ...[
              Expanded(child: labelWidget),
              const SizedBox(width: AppSizes.spaceXs),
              dropdown,
            ],
          ],
        ),
      ),
    );
  }
}

/// Numeric or short-text row using `InputDecoration.constraints` for full border height.
class BillSetupNumberRow extends StatelessWidget {
  const BillSetupNumberRow({
    super.key,
    required this.label,
    required this.controller,
    this.metrics = BillSetupMetrics.compact,
    this.icon,
    this.fieldWidth = 66,
    this.keyboardType = TextInputType.number,
    this.inputFormatters,
    this.textAlign = TextAlign.right,
    this.textColor,
    this.useRulesSpacing = true,
  });

  final String label;
  final TextEditingController controller;
  final BillSetupMetrics metrics;
  final IconData? icon;
  final double fieldWidth;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextAlign textAlign;
  final Color? textColor;
  final bool useRulesSpacing;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: useRulesSpacing
            ? metrics.rulesRowPaddingV
            : metrics.rowPaddingV,
      ),
      child: SizedBox(
        height: metrics.inputHeight,
        child: Row(
          children: [
            if (icon != null) ...[
              BillSetupLeadingBadge(icon: icon!),
              const SizedBox(width: AppSizes.spaceSm),
            ],
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spaceXs),
            SizedBox(
              width: fieldWidth,
              child: TextField(
                controller: controller,
                textAlign: textAlign,
                textAlignVertical: TextAlignVertical.center,
                keyboardType: keyboardType,
                inputFormatters: inputFormatters,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: metrics.fontSize,
                  color: textColor ?? colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  constraints: BoxConstraints(
                    minHeight: metrics.inputHeight,
                    maxHeight: metrics.inputHeight,
                  ),
                  filled: true,
                  fillColor: posColors.fieldBackground,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceSm,
                    vertical: 6,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                    borderSide: BorderSide(color: posColors.fieldBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                    borderSide: BorderSide(color: posColors.accent, width: 1.4),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paired numeric input row (`1 Point Value [0] Of [0]`, `Happy Hour [0] [0]`).
class BillSetupPairedRow extends StatelessWidget {
  const BillSetupPairedRow({
    super.key,
    required this.label,
    required this.leftController,
    required this.rightController,
    this.metrics = BillSetupMetrics.compact,
    this.icon,
    this.middleLabel,
    this.totalWidth = 114,
    this.leftFormatters,
    this.rightFormatters,
    this.useRulesSpacing = true,
  });

  final String label;
  final TextEditingController leftController;
  final TextEditingController rightController;
  final BillSetupMetrics metrics;
  final IconData? icon;
  final String? middleLabel;
  final double totalWidth;
  final List<TextInputFormatter>? leftFormatters;
  final List<TextInputFormatter>? rightFormatters;
  final bool useRulesSpacing;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget box(TextEditingController ctrl, List<TextInputFormatter>? fmt) {
      return Expanded(
        child: TextField(
          controller: ctrl,
          textAlign: TextAlign.right,
          textAlignVertical: TextAlignVertical.center,
          keyboardType: TextInputType.number,
          inputFormatters: fmt,
          style: textTheme.bodySmall?.copyWith(
            fontSize: metrics.fontSize,
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w700,
          ),
          decoration: InputDecoration(
            isDense: true,
            constraints: BoxConstraints(
              minHeight: metrics.inputHeight,
              maxHeight: metrics.inputHeight,
            ),
            filled: true,
            fillColor: posColors.fieldBackground,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceXs,
              vertical: 6,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              borderSide: BorderSide(color: posColors.fieldBorder),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              borderSide: BorderSide(color: posColors.accent, width: 1.4),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: useRulesSpacing
            ? metrics.rulesRowPaddingV
            : metrics.rowPaddingV,
      ),
      child: SizedBox(
        height: metrics.inputHeight,
        child: Row(
          children: [
            if (icon != null) ...[
              BillSetupLeadingBadge(icon: icon!),
              const SizedBox(width: AppSizes.spaceSm),
            ],
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spaceXs),
            SizedBox(
              width: totalWidth,
              child: Row(
                children: [
                  box(leftController, leftFormatters),
                  if (middleLabel != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        middleLabel!,
                        style: textTheme.bodySmall?.copyWith(
                          fontSize: 12,
                          color: posColors.cardContent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: AppSizes.spaceXs),
                  box(rightController, rightFormatters),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
