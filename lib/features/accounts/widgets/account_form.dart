import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_date_field.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';

/// Pure presentation form body for Account Master using responsive paired rows.
class AccountForm extends StatelessWidget {
  const AccountForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.addressController,
    required this.gstinController,
    required this.stateController,
    required this.phoneController,
    required this.emailController,
    required this.transportController,
    required this.cityController,
    required this.pinCodeController,
    required this.openingBalanceController,
    required this.creditLimitController,
    required this.discountController,
    required this.salaryController,
    required this.pictureController,
    required this.entryDate,
    required this.dateOfBirth,
    required this.dateOfJoining,
    required this.groupName,
    required this.groupOptions,
    required this.isLeft,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookup,
    required this.onEntryDateChanged,
    required this.onDateOfBirthChanged,
    required this.onDateOfJoiningChanged,
    required this.onGroupChanged,
    required this.onLeftChanged,
    required this.onSelectFile,
    required this.onNameChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController gstinController;
  final TextEditingController stateController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController transportController;
  final TextEditingController cityController;
  final TextEditingController pinCodeController;
  final TextEditingController openingBalanceController;
  final TextEditingController creditLimitController;
  final TextEditingController discountController;
  final TextEditingController salaryController;
  final TextEditingController pictureController;
  final DateTime entryDate;
  final DateTime dateOfBirth;
  final DateTime dateOfJoining;
  final String groupName;
  final List<String> groupOptions;
  final bool isLeft;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<DateTime> onEntryDateChanged;
  final ValueChanged<DateTime> onDateOfBirthChanged;
  final ValueChanged<DateTime> onDateOfJoiningChanged;
  final ValueChanged<String> onGroupChanged;
  final ValueChanged<bool> onLeftChanged;
  final VoidCallback onSelectFile;
  final ValueChanged<String> onNameChanged;

  static const double _labelWidth = 158;
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  Future<void> _pickEntryDate(BuildContext context) async {
    if (readOnly) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: entryDate.toLocal(),
      firstDate: DateTime(1990),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onEntryDateChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final safeGroup =
        groupOptions.contains(groupName) ? groupName : groupOptions.first;

    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 680;
        final moneyFormatter =
            FilteringTextInputFormatter.allow(RegExp(r'[\d.-]'));

        final gstinField = AppTextField(
          icon: Icons.receipt_long_rounded,
          label: 'GSTIN NO',
          labelWidth: _labelWidth,
          controller: gstinController,
          readOnly: readOnly,
        );
        final stateField = AppTextField(
          icon: Icons.map_rounded,
          label: 'State',
          labelWidth: _labelWidth,
          controller: stateController,
          readOnly: readOnly,
        );
        final phoneField = AppTextField(
          icon: Icons.phone_rounded,
          label: 'Phone no.',
          labelWidth: _labelWidth,
          controller: phoneController,
          readOnly: readOnly,
          keyboardType: TextInputType.phone,
        );
        final emailField = AppTextField(
          icon: Icons.email_outlined,
          label: 'E-mail',
          labelWidth: _labelWidth,
          controller: emailController,
          readOnly: readOnly,
          keyboardType: TextInputType.emailAddress,
        );
        final cityField = AppTextField(
          icon: Icons.location_city_rounded,
          label: 'City',
          labelWidth: _labelWidth,
          controller: cityController,
          readOnly: readOnly,
        );
        final pinField = AppTextField(
          icon: Icons.pin_drop_outlined,
          label: 'Pin Code',
          labelWidth: _labelWidth,
          controller: pinCodeController,
          readOnly: readOnly,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        );
        final openingBalanceField = AppTextField(
          icon: Icons.account_balance_wallet_outlined,
          label: 'Opening Bal.',
          labelWidth: _labelWidth,
          controller: openingBalanceController,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [moneyFormatter],
        );
        final creditLimitField = AppTextField(
          icon: Icons.credit_score_outlined,
          label: 'Credit Limit',
          labelWidth: _labelWidth,
          controller: creditLimitController,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [moneyFormatter],
        );
        final discountField = AppTextField(
          icon: Icons.percent_rounded,
          label: 'Discount %',
          labelWidth: _labelWidth,
          controller: discountController,
          readOnly: readOnly,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        );
        final dobField = AppDateField(
          icon: Icons.cake_outlined,
          label: 'D.O. Birth',
          labelWidth: _labelWidth,
          fieldWidth: double.infinity,
          value: dateOfBirth,
          readOnly: readOnly,
          onChanged: onDateOfBirthChanged,
        );
        final salaryField = AppTextField(
          icon: Icons.savings_rounded,
          label: 'Salary',
          labelWidth: _labelWidth,
          controller: salaryController,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [moneyFormatter],
        );
        final dojField = AppDateField(
          icon: Icons.calendar_month_rounded,
          label: 'D.O. Joining',
          labelWidth: _labelWidth,
          fieldWidth: double.infinity,
          value: dateOfJoining,
          readOnly: readOnly,
          onChanged: onDateOfJoiningChanged,
        );

        final idAndDateBar = Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceLg,
            vertical: AppSizes.spaceMd,
          ),
          decoration: BoxDecoration(
            color: posColors.softBlueBar,
            borderRadius: BorderRadius.circular(AppSizes.radiusCard),
          ),
          child: Wrap(
            spacing: AppSizes.spaceLg,
            runSpacing: AppSizes.spaceMd,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: AppSizes.spaceLg,
                runSpacing: AppSizes.spaceMd,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    'Ledger Id :',
                    style: textTheme.titleSmall?.copyWith(
                      color: posColors.cardContent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(
                    width: 140,
                    height: AppSizes.masterFieldHeight,
                    child: TextField(
                      controller: idController,
                      readOnly: idReadOnly,
                      textAlignVertical: TextAlignVertical.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        filled: true,
                        fillColor: posColors.fieldBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceLg,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.masterFieldRadius),
                          borderSide: BorderSide(color: posColors.fieldBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.masterFieldRadius),
                          borderSide: BorderSide(color: posColors.accent),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: AppSizes.masterFieldHeight,
                    child: FilledButton.icon(
                      onPressed: onLookup,
                      style: FilledButton.styleFrom(
                        backgroundColor: posColors.accent,
                        foregroundColor: posColors.onHeader,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceXl,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.masterFieldRadius),
                        ),
                      ),
                      icon: const Icon(Icons.search_rounded, size: 18),
                      label: Text(
                        'Lookup [F2]',
                        style: textTheme.bodyMedium?.copyWith(
                          color: posColors.onHeader,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: AppSizes.masterFieldHeight,
                child: Material(
                  color: posColors.fieldBackground,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                    side: BorderSide(color: posColors.fieldBorder),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: readOnly ? null : () => _pickEntryDate(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceLg,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _dateFormat.format(entryDate.toLocal()),
                            style: textTheme.bodyMedium?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: AppSizes.spaceMd),
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 18,
                            color: readOnly
                                ? colorScheme.onSurfaceVariant
                                : posColors.accent,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );

        final pictureSection = Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: _labelWidth + 8),
                    child: InkWell(
                      onTap: readOnly ? null : () => onLeftChanged(!isLeft),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: isLeft,
                            visualDensity: VisualDensity.compact,
                            onChanged: readOnly
                                ? null
                                : (val) => onLeftChanged(val ?? false),
                          ),
                          Text(
                            'Left',
                            style: textTheme.bodyMedium?.copyWith(
                              color: posColors.cardContent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceXs),
                  Row(
                    children: [
                      Expanded(
                        child: AppTextField(
                          icon: Icons.image_outlined,
                          label: 'Picture',
                          labelWidth: _labelWidth,
                          controller: pictureController,
                          readOnly: readOnly,
                          hintText: 'No file selected',
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceMd),
                      SizedBox(
                        height: AppSizes.masterFieldHeight,
                        child: FilledButton.icon(
                          onPressed: readOnly ? null : onSelectFile,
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
                          icon: const Icon(Icons.folder_open_rounded, size: 18),
                          label: Text(
                            'Select File',
                            style: textTheme.bodySmall?.copyWith(
                              color: posColors.exitContent,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (useTwoColumns) ...[
              const SizedBox(width: AppSizes.spaceXl),
              _PicturePreviewBox(picturePath: pictureController.text),
            ],
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            idAndDateBar,
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.person_rounded,
              label: 'Name',
              labelWidth: _labelWidth,
              controller: nameController,
              focusNode: nameFocusNode,
              readOnly: readOnly,
              required: true,
              errorText: nameError,
              onChanged: onNameChanged,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppDropdownField<String>(
              icon: Icons.account_balance_rounded,
              label: 'Group',
              labelWidth: _labelWidth,
              fieldWidth: useTwoColumns ? 380 : 220,
              value: safeGroup,
              items: groupOptions,
              labelBuilder: (item) => item,
              readOnly: readOnly,
              onChanged: onGroupChanged,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.location_on_rounded,
              label: 'Address',
              labelWidth: _labelWidth,
              controller: addressController,
              readOnly: readOnly,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            if (useTwoColumns) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: gstinField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: stateField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceMd),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: phoneField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: emailField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceMd),
              AppTextField(
                icon: Icons.local_shipping_outlined,
                label: 'Transport / Vehicle',
                labelWidth: _labelWidth,
                controller: transportController,
                readOnly: readOnly,
              ),
              const SizedBox(height: AppSizes.spaceMd),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: cityField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: pinField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceMd),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: openingBalanceField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: creditLimitField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceMd),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: discountField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: dobField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceMd),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: salaryField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: dojField),
                ],
              ),
            ] else ...[
              gstinField,
              const SizedBox(height: AppSizes.spaceMd),
              stateField,
              const SizedBox(height: AppSizes.spaceMd),
              phoneField,
              const SizedBox(height: AppSizes.spaceMd),
              emailField,
              const SizedBox(height: AppSizes.spaceMd),
              AppTextField(
                icon: Icons.local_shipping_outlined,
                label: 'Transport / Vehicle',
                labelWidth: _labelWidth,
                controller: transportController,
                readOnly: readOnly,
              ),
              const SizedBox(height: AppSizes.spaceMd),
              cityField,
              const SizedBox(height: AppSizes.spaceMd),
              pinField,
              const SizedBox(height: AppSizes.spaceMd),
              openingBalanceField,
              const SizedBox(height: AppSizes.spaceMd),
              creditLimitField,
              const SizedBox(height: AppSizes.spaceMd),
              discountField,
              const SizedBox(height: AppSizes.spaceMd),
              dobField,
              const SizedBox(height: AppSizes.spaceMd),
              salaryField,
              const SizedBox(height: AppSizes.spaceMd),
              dojField,
            ],
            const SizedBox(height: AppSizes.spaceMd),
            pictureSection,
          ],
        );
      },
    );
  }
}

class _PicturePreviewBox extends StatelessWidget {
  const _PicturePreviewBox({required this.picturePath});

  final String picturePath;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final hasFile = picturePath.trim().isNotEmpty;

    return Container(
      width: 132,
      height: 86,
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: posColors.fieldReadOnlyBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: posColors.fieldBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFile ? Icons.image_rounded : Icons.person_outline_rounded,
            size: 28,
            color: hasFile ? posColors.accent : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSizes.spaceXs),
          Text(
            hasFile ? picturePath.trim() : 'No Picture',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
