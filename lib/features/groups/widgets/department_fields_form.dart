import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Department Master matching the Department screenshot fields:
/// `Department Code`, `DEPARTMENT`, `Kitchen Printer Name`, `Print Your Number`,
/// `Discount %`, and `Update discount`.
class DepartmentFieldsForm extends StatelessWidget {
  const DepartmentFieldsForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.printerNameController,
    required this.discountController,
    required this.printYourNumber,
    required this.updateDiscount,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookupDepartment,
    required this.onNameChanged,
    required this.onPrintYourNumberChanged,
    required this.onUpdateDiscountChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController printerNameController;
  final TextEditingController discountController;
  final bool printYourNumber;
  final bool updateDiscount;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookupDepartment;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<bool> onPrintYourNumberChanged;
  final ValueChanged<bool> onUpdateDiscountChanged;

  static const double _labelWidth = 192;
  static const List<bool> _yesNoOptions = [false, true];

  static String _yesNoLabel(bool value) => value ? 'Y' : 'N';

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecordIdBar(
          label: 'Department Code',
          controller: idController,
          readOnly: idReadOnly,
          onLookup: onLookupDepartment,
        ),
        const SizedBox(height: AppSizes.spaceXl),
        AppTextField(
          icon: Icons.business_rounded,
          label: 'DEPARTMENT',
          labelWidth: _labelWidth,
          controller: nameController,
          focusNode: nameFocusNode,
          readOnly: readOnly,
          required: true,
          errorText: nameError,
          fieldWidth: 380,
          onChanged: onNameChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppTextField(
          icon: Icons.print_rounded,
          label: 'Kitchen Printer Name',
          labelWidth: _labelWidth,
          controller: printerNameController,
          readOnly: readOnly,
          fieldWidth: 380,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppDropdownField<bool>(
          icon: Icons.confirmation_number_rounded,
          label: 'Print Your Number',
          labelWidth: _labelWidth,
          value: printYourNumber,
          items: _yesNoOptions,
          labelBuilder: _yesNoLabel,
          readOnly: readOnly,
          onChanged: onPrintYourNumberChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        Wrap(
          spacing: AppSizes.spaceLg,
          runSpacing: AppSizes.spaceSm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _labelWidth + 128),
              child: AppTextField(
                icon: Icons.percent_rounded,
                label: 'Discount %',
                labelWidth: _labelWidth,
                controller: discountController,
                readOnly: readOnly,
                fieldWidth: 110,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
            InkWell(
              onTap: readOnly
                  ? null
                  : () => onUpdateDiscountChanged(!updateDiscount),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceSm,
                  vertical: AppSizes.spaceXs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      key: const ValueKey('dept_update_discount_checkbox'),
                      value: updateDiscount,
                      onChanged: readOnly
                          ? null
                          : (value) =>
                              onUpdateDiscountChanged(value ?? false),
                      activeColor: posColors.accent,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    const SizedBox(width: AppSizes.spaceXs),
                    Text(
                      'Update discount',
                      style: textTheme.bodyMedium?.copyWith(
                        color: readOnly
                            ? colorScheme.onSurfaceVariant
                            : posColors.cardContent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
