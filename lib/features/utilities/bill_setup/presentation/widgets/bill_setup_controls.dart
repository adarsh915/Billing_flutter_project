import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../widgets/utility_popup_box.dart';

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
    selectHeight: 27,
    companyBannerHeight: 33,
    companyBoxHeight: 27,
    rowPaddingV: 1.5,
    selectRowPaddingV: 1.5,
    rulesRowPaddingV: 3.25,
    fontSize: 12.5,
  );

  static const regular = BillSetupMetrics(
    inputHeight: 33,
    addressHeight: 54,
    selectHeight: 30,
    companyBannerHeight: 40,
    companyBoxHeight: 30,
    rowPaddingV: 1.5,
    selectRowPaddingV: 2.0,
    rulesRowPaddingV: 4.0,
    fontSize: 13.0,
  );

  static BillSetupMetrics forHeight(double maxHeight) {
    if (maxHeight >= 745) return regular;
    if (maxHeight >= 660) return medium;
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

/// Shared focus-aware box wrapping a collapsed borderless `TextField` so text is
/// cleanly vertically centered at any height and matches `BillSetupPopupBox` borders.
class _BillSetupFieldBox extends StatefulWidget {
  const _BillSetupFieldBox({
    required this.controller,
    required this.height,
    required this.fontSize,
    this.maxLines = 1,
    this.textAlign = TextAlign.left,
    this.keyboardType,
    this.inputFormatters,
    this.textColor,
    this.fontWeight = FontWeight.w600,
    this.horizontalPadding = AppSizes.spaceSm,
  });

  final TextEditingController controller;
  final double height;
  final double fontSize;
  final int maxLines;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final Color? textColor;
  final FontWeight fontWeight;
  final double horizontalPadding;

  @override
  State<_BillSetupFieldBox> createState() => _BillSetupFieldBoxState();
}

class _BillSetupFieldBoxState extends State<_BillSetupFieldBox> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isMulti = widget.maxLines > 1;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _focusNode.requestFocus(),
      child: Container(
        height: widget.height,
        padding: EdgeInsets.symmetric(
          horizontal: widget.horizontalPadding,
          vertical: isMulti ? (widget.height >= 48 ? 3 : 2) : 0,
        ),
        alignment: isMulti ? Alignment.topLeft : Alignment.center,
        decoration: BoxDecoration(
          color: posColors.fieldBackground,
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          border: Border.all(
            color: _focused ? posColors.accent : posColors.fieldBorder,
            width: _focused ? 1.4 : 1.0,
          ),
        ),
        child: TextField(
          focusNode: _focusNode,
          controller: widget.controller,
          minLines: widget.maxLines,
          maxLines: widget.maxLines,
          textAlign: widget.textAlign,
          textAlignVertical:
              isMulti ? TextAlignVertical.top : TextAlignVertical.center,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          style: textTheme.bodySmall?.copyWith(
            fontSize: widget.fontSize,
            height: isMulti ? 1.12 : 1.2,
            color: widget.textColor ?? colorScheme.onSurface,
            fontWeight: widget.fontWeight,
          ),
          decoration: const InputDecoration(
            isCollapsed: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ),
    );
  }
}

/// Label + text input row using `_BillSetupFieldBox` for true vertical centering.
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
    final textTheme = Theme.of(context).textTheme;
    final isMulti = maxLines > 1;
    final h = isMulti ? metrics.addressHeight : metrics.inputHeight;

    final field = _BillSetupFieldBox(
      controller: controller,
      height: h,
      fontSize: metrics.fontSize,
      maxLines: maxLines,
      textAlign: textAlign,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      textColor: textColor,
    );

    final row = Row(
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
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: metrics.rowPaddingV),
      child: isMulti ? row : SizedBox(height: h, child: row),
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

    final dropdown = UtilityPopupBox<bool>(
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

    final dropdown = UtilityPopupBox<T>(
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
          crossAxisAlignment: CrossAxisAlignment.center,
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
              child: _BillSetupFieldBox(
                controller: controller,
                height: metrics.inputHeight,
                fontSize: metrics.fontSize,
                textAlign: textAlign,
                keyboardType: keyboardType,
                inputFormatters: inputFormatters,
                textColor: textColor,
                fontWeight: FontWeight.w700,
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
    final textTheme = Theme.of(context).textTheme;

    Widget box(TextEditingController ctrl, List<TextInputFormatter>? fmt) {
      return Expanded(
        child: _BillSetupFieldBox(
          controller: ctrl,
          height: metrics.inputHeight,
          fontSize: metrics.fontSize,
          textAlign: TextAlign.right,
          keyboardType: TextInputType.number,
          inputFormatters: fmt,
          fontWeight: FontWeight.w700,
          horizontalPadding: AppSizes.spaceXs,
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
