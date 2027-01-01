import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Swipe Card Master matching the reference layout.
class SwipeCardForm extends StatelessWidget {
  const SwipeCardForm({
    super.key,
    required this.idController,
    required this.cardNameController,
    required this.cardType,
    required this.cardTypeOptions,
    required this.pointsAdjController,
    required this.displayPoints,
    required this.mobileController,
    required this.discountController,
    required this.customerNameController,
    required this.address1Controller,
    required this.address2Controller,
    required this.bfFromController,
    required this.bfToController,
    required this.lunchFromController,
    required this.lunchToController,
    required this.dinnerFromController,
    required this.dinnerToController,
    required this.rangeFromController,
    required this.rangeToController,
    required this.readOnly,
    required this.idReadOnly,
    required this.cardNameError,
    required this.cardNameFocusNode,
    required this.onLookup,
    required this.onCardNameChanged,
    required this.onCardTypeChanged,
    required this.onPointsAdjChanged,
    required this.onMobileLookup,
    required this.onCustomerOk,
    required this.onCustomerCancel,
    required this.onGenerateRange,
  });

  final TextEditingController idController;
  final TextEditingController cardNameController;
  final String cardType;
  final List<String> cardTypeOptions;
  final TextEditingController pointsAdjController;
  final int displayPoints;
  final TextEditingController mobileController;
  final TextEditingController discountController;
  final TextEditingController customerNameController;
  final TextEditingController address1Controller;
  final TextEditingController address2Controller;
  final TextEditingController bfFromController;
  final TextEditingController bfToController;
  final TextEditingController lunchFromController;
  final TextEditingController lunchToController;
  final TextEditingController dinnerFromController;
  final TextEditingController dinnerToController;
  final TextEditingController rangeFromController;
  final TextEditingController rangeToController;
  final bool readOnly;
  final bool idReadOnly;
  final String? cardNameError;
  final FocusNode cardNameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<String> onCardNameChanged;
  final ValueChanged<String> onCardTypeChanged;
  final ValueChanged<String> onPointsAdjChanged;
  final VoidCallback onMobileLookup;
  final VoidCallback onCustomerOk;
  final VoidCallback onCustomerCancel;
  final VoidCallback onGenerateRange;

  static const double _labelWidth = 122;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final safeType =
        cardTypeOptions.contains(cardType) ? cardType : cardTypeOptions.first;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 660;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecordIdBar(
              label: 'CARD NO',
              controller: idController,
              readOnly: idReadOnly,
              onLookup: onLookup,
            ),
            const SizedBox(height: AppSizes.spaceSm),
            AppTextField(
              icon: Icons.credit_card_rounded,
              label: 'Card Name',
              labelWidth: _labelWidth,
              controller: cardNameController,
              focusNode: cardNameFocusNode,
              readOnly: readOnly,
              required: true,
              errorText: cardNameError,
              onChanged: onCardNameChanged,
            ),
            const SizedBox(height: AppSizes.spaceSm),
            Builder(
              builder: (context) {
                final cardTypeDropdown = SizedBox(
                  width: _labelWidth + AppSizes.spaceMd + 160,
                  child: AppDropdownField<String>(
                    icon: Icons.style_outlined,
                    label: 'Card Type',
                    labelWidth: _labelWidth,
                    fieldWidth: 160,
                    value: safeType,
                    items: cardTypeOptions,
                    labelBuilder: (item) => item,
                    readOnly: readOnly,
                    onChanged: onCardTypeChanged,
                  ),
                );
                final pointsAdjInput = _InlineCompactInput(
                  label: 'Points Adj.',
                  controller: pointsAdjController,
                  readOnly: readOnly,
                  width: 82,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d-]')),
                  ],
                  onChanged: onPointsAdjChanged,
                );
                final pointsDisplay = Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Points :',
                      style: textTheme.bodyMedium?.copyWith(
                        color: posColors.cardContent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceMd),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceLg,
                        vertical: AppSizes.spaceXs,
                      ),
                      decoration: BoxDecoration(
                        color: posColors.softBlueBar,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        border: Border.all(color: posColors.fieldBorder),
                      ),
                      child: Text(
                        '$displayPoints',
                        style: textTheme.titleSmall?.copyWith(
                          color: posColors.accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                );

                if (constraints.maxWidth >= 580) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      cardTypeDropdown,
                      const SizedBox(width: AppSizes.spaceLg),
                      pointsAdjInput,
                      const SizedBox(width: AppSizes.spaceLg),
                      pointsDisplay,
                    ],
                  );
                }

                return Wrap(
                  spacing: AppSizes.spaceLg,
                  runSpacing: AppSizes.spaceMd,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    cardTypeDropdown,
                    pointsAdjInput,
                    pointsDisplay,
                  ],
                );
              },
            ),
            const SizedBox(height: AppSizes.spaceSm),
            _NewCustomerSection(
              mobileController: mobileController,
              discountController: discountController,
              customerNameController: customerNameController,
              address1Controller: address1Controller,
              address2Controller: address2Controller,
              readOnly: readOnly,
              wide: wide,
              onMobileLookup: onMobileLookup,
              onOk: onCustomerOk,
              onCancel: onCustomerCancel,
            ),
            const SizedBox(height: AppSizes.spaceSm),
            if (wide)
              Row(
                children: [
                  Expanded(
                    child: _InlineTimePair(
                      label: 'BF',
                      fromController: bfFromController,
                      toController: bfToController,
                      readOnly: readOnly,
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceMd),
                  Expanded(
                    child: _InlineTimePair(
                      label: 'Lunch',
                      fromController: lunchFromController,
                      toController: lunchToController,
                      readOnly: readOnly,
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceMd),
                  Expanded(
                    child: _InlineTimePair(
                      label: 'Dinner',
                      fromController: dinnerFromController,
                      toController: dinnerToController,
                      readOnly: readOnly,
                    ),
                  ),
                ],
              )
            else ...[
              _TimeSlotRow(
                label: 'BF Time',
                fromController: bfFromController,
                toController: bfToController,
                readOnly: readOnly,
              ),
              const SizedBox(height: AppSizes.spaceSm),
              _TimeSlotRow(
                label: 'Lunch Time',
                fromController: lunchFromController,
                toController: lunchToController,
                readOnly: readOnly,
              ),
              const SizedBox(height: AppSizes.spaceSm),
              _TimeSlotRow(
                label: 'Dinner Time',
                fromController: dinnerFromController,
                toController: dinnerToController,
                readOnly: readOnly,
              ),
            ],
            const SizedBox(height: AppSizes.spaceSm),
            Wrap(
              spacing: AppSizes.spaceMd,
              runSpacing: AppSizes.spaceMd,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: _labelWidth,
                  child: Text(
                    'Card No. From :',
                    style: textTheme.bodyMedium?.copyWith(
                      color: posColors.cardContent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _CompactBox(
                  controller: rangeFromController,
                  readOnly: false,
                  width: 112,
                  hintText: 'e.g. 10',
                  digitsOnly: true,
                ),
                Text(
                  'To',
                  style: textTheme.bodyMedium?.copyWith(
                    color: posColors.cardContent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                _CompactBox(
                  controller: rangeToController,
                  readOnly: false,
                  width: 112,
                  hintText: 'e.g. 15',
                  digitsOnly: true,
                ),
                SizedBox(
                  height: AppSizes.masterFieldHeight,
                  child: FilledButton.icon(
                    onPressed: onGenerateRange,
                    style: FilledButton.styleFrom(
                      backgroundColor: posColors.exitBg,
                      foregroundColor: posColors.exitContent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceLg,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppSizes.masterFieldRadius,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.settings_rounded, size: 18),
                    label: Text(
                      'Generate',
                      style: textTheme.bodyMedium?.copyWith(
                        color: posColors.exitContent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _NewCustomerSection extends StatelessWidget {
  const _NewCustomerSection({
    required this.mobileController,
    required this.discountController,
    required this.customerNameController,
    required this.address1Controller,
    required this.address2Controller,
    required this.readOnly,
    required this.wide,
    required this.onMobileLookup,
    required this.onOk,
    required this.onCancel,
  });

  final TextEditingController mobileController;
  final TextEditingController discountController;
  final TextEditingController customerNameController;
  final TextEditingController address1Controller;
  final TextEditingController address2Controller;
  final bool readOnly;
  final bool wide;
  final VoidCallback onMobileLookup;
  final VoidCallback onOk;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSizes.spaceMd,
          runSpacing: AppSizes.spaceSm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: 96,
              child: Text(
                'Mobile No.',
                style: textTheme.bodyMedium?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _CompactBox(
              controller: mobileController,
              readOnly: readOnly,
              width: 148,
            ),
            SizedBox(
              height: AppSizes.masterFieldHeight,
              child: OutlinedButton(
                onPressed: onMobileLookup,
                style: OutlinedButton.styleFrom(
                  backgroundColor: posColors.softBlueBar,
                  side: BorderSide(color: posColors.fieldBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceMd,
                  ),
                  minimumSize: const Size(44, AppSizes.masterFieldHeight),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                  ),
                ),
                child: Text(
                  'F2',
                  style: textTheme.bodySmall?.copyWith(
                    color: posColors.cardContent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            _InlineCompactInput(
              label: 'Discount %',
              controller: discountController,
              readOnly: readOnly,
              width: 72,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceXs),
        _LabeledLineInput(
          label: 'NAME',
          controller: customerNameController,
          readOnly: readOnly,
        ),
        const SizedBox(height: AppSizes.spaceXs),
        _LabeledLineInput(
          label: 'ADDRESS 1',
          controller: address1Controller,
          readOnly: readOnly,
        ),
        const SizedBox(height: AppSizes.spaceXs),
        _LabeledLineInput(
          label: 'ADDRESS 2',
          controller: address2Controller,
          readOnly: readOnly,
        ),
      ],
    );

    final buttons = wide
        ? SizedBox(
            width: 118,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SectionButton(
                  icon: Icons.check_rounded,
                  label: 'OK',
                  bgColor: posColors.editBg,
                  fgColor: posColors.editIcon,
                  onPressed: readOnly ? null : onOk,
                ),
                const SizedBox(height: AppSizes.spaceMd),
                _SectionButton(
                  icon: Icons.cancel_rounded,
                  label: 'CANCEL',
                  bgColor: posColors.cancelBg,
                  fgColor: posColors.cancelIcon,
                  onPressed: readOnly ? null : onCancel,
                ),
              ],
            ),
          )
        : Padding(
            padding: const EdgeInsets.only(top: AppSizes.spaceMd),
            child: Wrap(
              spacing: AppSizes.spaceMd,
              runSpacing: AppSizes.spaceSm,
              children: [
                _SectionButton(
                  icon: Icons.check_rounded,
                  label: 'OK',
                  bgColor: posColors.editBg,
                  fgColor: posColors.editIcon,
                  onPressed: readOnly ? null : onOk,
                ),
                _SectionButton(
                  icon: Icons.cancel_rounded,
                  label: 'CANCEL',
                  bgColor: posColors.cancelBg,
                  fgColor: posColors.cancelIcon,
                  onPressed: readOnly ? null : onCancel,
                ),
              ],
            ),
          );

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        border: Border.all(color: posColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 30,
            color: posColors.headerBackground,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
            child: Row(
              children: [
                Icon(Icons.people_rounded, color: posColors.onHeader, size: 16),
                const SizedBox(width: AppSizes.spaceSm),
                Text(
                  'New Customer Entry',
                  style: textTheme.bodySmall?.copyWith(
                    color: posColors.onHeader,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.spaceSm),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: fields),
                      const SizedBox(width: AppSizes.spaceLg),
                      buttons,
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [fields, buttons],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SectionButton extends StatelessWidget {
  const _SectionButton({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final posColors = context.posColors;

    return SizedBox(
      height: 44,
      child: Material(
        color: enabled ? bgColor : bgColor.withValues(alpha: 0.45),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          side: BorderSide(
            color: fgColor.withValues(alpha: enabled ? 0.35 : 0.15),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: enabled ? fgColor : fgColor.withValues(alpha: 0.4),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: enabled
                            ? posColors.cardContent
                            : posColors.cardContent.withValues(alpha: 0.4),
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LabeledLineInput extends StatelessWidget {
  const _LabeledLineInput({
    required this.label,
    required this.controller,
    required this.readOnly,
  });

  final String label;
  final TextEditingController controller;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    return Row(
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        const SizedBox(width: AppSizes.spaceMd),
        Expanded(
          child: _CompactBox(controller: controller, readOnly: readOnly),
        ),
      ],
    );
  }
}

class _InlineTimePair extends StatelessWidget {
  const _InlineTimePair({
    required this.label,
    required this.fromController,
    required this.toController,
    required this.readOnly,
  });

  final String label;
  final TextEditingController fromController;
  final TextEditingController toController;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '$label:',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.posColors.cardContent,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: _CompactBox(
            controller: fromController,
            readOnly: readOnly,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: _CompactBox(
            controller: toController,
            readOnly: readOnly,
          ),
        ),
      ],
    );
  }
}

class _TimeSlotRow extends StatelessWidget {
  const _TimeSlotRow({
    required this.label,
    required this.fromController,
    required this.toController,
    required this.readOnly,
  });

  final String label;
  final TextEditingController fromController;
  final TextEditingController toController;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    return Wrap(
      spacing: AppSizes.spaceMd,
      runSpacing: AppSizes.spaceXs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SizedBox(
          width: SwipeCardForm._labelWidth,
          child: Text(
            '$label :',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
        _CompactBox(
          controller: fromController,
          readOnly: readOnly,
          width: 112,
        ),
        _CompactBox(
          controller: toController,
          readOnly: readOnly,
          width: 112,
        ),
      ],
    );
  }
}

class _InlineCompactInput extends StatelessWidget {
  const _InlineCompactInput({
    required this.label,
    required this.controller,
    required this.readOnly,
    required this.width,
    this.inputFormatters,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final bool readOnly;
  final double width;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: context.posColors.cardContent,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(width: AppSizes.spaceSm),
        _CompactBox(
          controller: controller,
          readOnly: readOnly,
          width: width,
          inputFormatters: inputFormatters,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

class _CompactBox extends StatelessWidget {
  const _CompactBox({
    required this.controller,
    required this.readOnly,
    this.width,
    this.hintText,
    this.digitsOnly = false,
    this.inputFormatters,
    this.onChanged,
  });

  final TextEditingController controller;
  final bool readOnly;
  final double? width;
  final String? hintText;
  final bool digitsOnly;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final formatters = inputFormatters ??
        (digitsOnly ? [FilteringTextInputFormatter.digitsOnly] : null);

    final field = SizedBox(
      width: width,
      height: 32,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        inputFormatters: formatters,
        onChanged: onChanged,
        textAlignVertical: TextAlignVertical.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
        decoration: InputDecoration(
          isDense: true,
          hintText: hintText,
          filled: true,
          fillColor: readOnly
              ? posColors.fieldReadOnlyBackground
              : posColors.fieldBackground,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceSm,
            vertical: 7,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
            borderSide: BorderSide(color: posColors.fieldBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
            borderSide: BorderSide(
              color: readOnly ? posColors.fieldBorder : posColors.accent,
              width: readOnly ? 1 : 1.5,
            ),
          ),
        ),
      ),
    );

    return field;
  }
}
