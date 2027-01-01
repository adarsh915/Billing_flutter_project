import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_date_field.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/code_name_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Discount Master reusing `core/widgets/master`.
/// Desktop pairs related fields onto fewer rows so everything fits on one screen without scrolling.
class DiscountForm extends StatelessWidget {
  const DiscountForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.billAmountController,
    required this.billDiscountController,
    required this.itemCodeController,
    required this.itemNameController,
    required this.buyQtyController,
    required this.onRateController,
    required this.buyDiscPercentController,
    required this.discRsController,
    required this.discountedItemCodeController,
    required this.discountedItemNameController,
    required this.getQtyController,
    required this.getDiscountPercentController,
    required this.isActive,
    required this.activeFrom,
    required this.activeTo,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookupDiscount,
    required this.onLookupItem,
    required this.onLookupDiscountedItem,
    required this.onNameChanged,
    required this.onItemCodeChanged,
    required this.onDiscountedItemCodeChanged,
    required this.onActiveChanged,
    required this.onActiveFromChanged,
    required this.onActiveToChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController billAmountController;
  final TextEditingController billDiscountController;
  final TextEditingController itemCodeController;
  final TextEditingController itemNameController;
  final TextEditingController buyQtyController;
  final TextEditingController onRateController;
  final TextEditingController buyDiscPercentController;
  final TextEditingController discRsController;
  final TextEditingController discountedItemCodeController;
  final TextEditingController discountedItemNameController;
  final TextEditingController getQtyController;
  final TextEditingController getDiscountPercentController;
  final bool isActive;
  final DateTime activeFrom;
  final DateTime activeTo;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookupDiscount;
  final VoidCallback onLookupItem;
  final VoidCallback onLookupDiscountedItem;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onItemCodeChanged;
  final ValueChanged<String> onDiscountedItemCodeChanged;
  final ValueChanged<bool> onActiveChanged;
  final ValueChanged<DateTime> onActiveFromChanged;
  final ValueChanged<DateTime> onActiveToChanged;

  static const double _labelWidth = 172;
  static const List<bool> _yesNoOptions = [true, false];
  static final _decimalFormatter =
      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$'));

  static String _yesNoLabel(bool value) => value ? 'Y' : 'N';

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 660;
        final gap = wide ? AppSizes.spaceSm : AppSizes.spaceMd;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecordIdBar(
              label: 'Discount Code',
              controller: idController,
              readOnly: idReadOnly,
              onLookup: onLookupDiscount,
            ),
            SizedBox(height: gap),
            AppTextField(
              icon: Icons.discount_rounded,
              label: 'Discount Name',
              labelWidth: _labelWidth,
              controller: nameController,
              focusNode: nameFocusNode,
              readOnly: readOnly,
              required: true,
              errorText: nameError,
              onChanged: onNameChanged,
            ),
            SizedBox(height: gap),
            // Bill Amount + Bill Discount % (+ Active on wide desktop)
            _LabeledInlineRow(
              icon: Icons.receipt_long_rounded,
              label: 'Bill Amount',
              labelWidth: _labelWidth,
              children: [
                _CompactInput(
                  controller: billAmountController,
                  width: 108,
                  readOnly: readOnly,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [_decimalFormatter],
                ),
                const _InlineCaption('Bill Discount'),
                _CompactInput(
                  controller: billDiscountController,
                  width: 74,
                  readOnly: readOnly,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const _InlineCaption('%'),
                if (wide) ...[
                  const SizedBox(width: AppSizes.spaceLg),
                  const _InlineCaption('Active :'),
                  SizedBox(
                    width: 78,
                    height: 32,
                    child: _MiniYesNoDropdown(
                      value: isActive,
                      readOnly: readOnly,
                      onChanged: onActiveChanged,
                    ),
                  ),
                ],
              ],
            ),
            SizedBox(height: gap),
            CodeNameField(
              icon: Icons.inventory_2_rounded,
              label: 'Item',
              labelWidth: _labelWidth,
              codeWidth: 112,
              codeController: itemCodeController,
              nameController: itemNameController,
              readOnly: readOnly,
              onCodeChanged: onItemCodeChanged,
              onLookup: onLookupItem,
            ),
            SizedBox(height: gap),
            // Buy Qty + on Rate + Disc.% + Disc. Rs.
            _LabeledInlineRow(
              icon: Icons.shopping_cart_rounded,
              label: 'Buy Qty',
              labelWidth: _labelWidth,
              children: [
                _CompactInput(
                  controller: buyQtyController,
                  width: 72,
                  readOnly: readOnly,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const _InlineCaption('on Rate'),
                _CompactInput(
                  controller: onRateController,
                  width: 88,
                  readOnly: readOnly,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [_decimalFormatter],
                ),
                const _InlineCaption('Disc.%'),
                _CompactInput(
                  controller: buyDiscPercentController,
                  width: 64,
                  readOnly: readOnly,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const _InlineCaption('Disc. Rs.'),
                _CompactInput(
                  controller: discRsController,
                  width: 88,
                  readOnly: readOnly,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [_decimalFormatter],
                ),
              ],
            ),
            SizedBox(height: gap),
            CodeNameField(
              icon: Icons.local_offer_rounded,
              label: 'Discounted Item',
              labelWidth: _labelWidth,
              codeWidth: 112,
              codeController: discountedItemCodeController,
              nameController: discountedItemNameController,
              readOnly: readOnly,
              onCodeChanged: onDiscountedItemCodeChanged,
              onLookup: onLookupDiscountedItem,
            ),
            SizedBox(height: gap),
            // Get Qty + on discount %
            _LabeledInlineRow(
              icon: Icons.card_giftcard_rounded,
              label: 'Get Qty',
              labelWidth: _labelWidth,
              children: [
                _CompactInput(
                  controller: getQtyController,
                  width: 72,
                  readOnly: readOnly,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const _InlineCaption('on discount'),
                _CompactInput(
                  controller: getDiscountPercentController,
                  width: 78,
                  readOnly: readOnly,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
                const _InlineCaption('%'),
              ],
            ),
            if (!wide) ...[
              SizedBox(height: gap),
              AppDropdownField<bool>(
                icon: Icons.toggle_on_rounded,
                label: 'Active',
                labelWidth: _labelWidth,
                value: isActive,
                items: _yesNoOptions,
                labelBuilder: _yesNoLabel,
                readOnly: readOnly,
                onChanged: onActiveChanged,
              ),
            ],
            SizedBox(height: gap),
            if (wide)
              Row(
                children: [
                  Expanded(
                    child: AppDateField(
                      icon: Icons.event_available_rounded,
                      label: 'Active date from',
                      labelWidth: _labelWidth,
                      fieldWidth: double.infinity,
                      value: activeFrom,
                      readOnly: readOnly,
                      onChanged: onActiveFromChanged,
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceLg),
                  Expanded(
                    child: AppDateField(
                      icon: Icons.event_busy_rounded,
                      label: 'Active date to',
                      labelWidth: 140,
                      fieldWidth: double.infinity,
                      value: activeTo,
                      readOnly: readOnly,
                      onChanged: onActiveToChanged,
                    ),
                  ),
                ],
              )
            else ...[
              AppDateField(
                icon: Icons.event_available_rounded,
                label: 'Active date from',
                labelWidth: _labelWidth,
                fieldWidth: 180,
                value: activeFrom,
                readOnly: readOnly,
                onChanged: onActiveFromChanged,
              ),
              SizedBox(height: gap),
              AppDateField(
                icon: Icons.event_busy_rounded,
                label: 'Active date to',
                labelWidth: _labelWidth,
                fieldWidth: 180,
                value: activeTo,
                readOnly: readOnly,
                onChanged: onActiveToChanged,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _MiniYesNoDropdown extends StatelessWidget {
  const _MiniYesNoDropdown({
    required this.value,
    required this.readOnly,
    required this.onChanged,
  });

  final bool value;
  final bool readOnly;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
      decoration: BoxDecoration(
        color: readOnly
            ? posColors.fieldReadOnlyBackground
            : posColors.fieldBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: posColors.fieldBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<bool>(
          value: value,
          isExpanded: true,
          isDense: true,
          dropdownColor: colorScheme.surface,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 16,
            color:
                readOnly ? colorScheme.onSurfaceVariant : posColors.cardContent,
          ),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
          items: const [
            DropdownMenuItem(value: true, child: Text('Y')),
            DropdownMenuItem(value: false, child: Text('N')),
          ],
          onChanged: readOnly
              ? null
              : (next) {
                  if (next != null) onChanged(next);
                },
        ),
      ),
    );
  }
}

class _LabeledInlineRow extends StatelessWidget {
  const _LabeledInlineRow({
    required this.icon,
    required this.label,
    required this.labelWidth,
    required this.children,
  });

  final IconData icon;
  final String label;
  final double labelWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Row(
            children: [
              Icon(
                icon,
                size: AppSizes.masterFieldIconSize,
                color: posColors.cardContent,
              ),
              const SizedBox(width: AppSizes.spaceMd),
              Expanded(
                child: Text(
                  '$label :',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: posColors.cardContent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.spaceMd),
        Expanded(
          child: Wrap(
            spacing: AppSizes.spaceSm,
            runSpacing: AppSizes.spaceXs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: children,
          ),
        ),
      ],
    );
  }
}

class _InlineCaption extends StatelessWidget {
  const _InlineCaption(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: context.posColors.cardContent,
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _CompactInput extends StatelessWidget {
  const _CompactInput({
    required this.controller,
    required this.width,
    required this.readOnly,
    this.keyboardType,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final double width;
  final bool readOnly;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: width,
      height: 32,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textAlign: TextAlign.right,
        textAlignVertical: TextAlignVertical.center,
        style: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          isDense: true,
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
  }
}
