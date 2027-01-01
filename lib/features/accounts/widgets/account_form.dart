import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_date_field.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';

/// Pure presentation form body for Account Master.
/// Desktop uses a compact 3-column layout so all fields fit in one screen without scrolling.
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

  Future<void> _pickDate(
    BuildContext context,
    DateTime current,
    ValueChanged<DateTime> onChanged,
  ) async {
    if (readOnly) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.toLocal(),
      firstDate: DateTime(1940),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      onChanged(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final safeGroup =
        groupOptions.contains(groupName) ? groupName : groupOptions.first;
    final moneyFormatter =
        FilteringTextInputFormatter.allow(RegExp(r'[\d.-]'));

    return LayoutBuilder(
      builder: (context, constraints) {
        final useCompactDesktop = constraints.maxWidth >= 660;

        final idAndDateBar = Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.spaceMd,
            vertical: useCompactDesktop ? 5 : AppSizes.spaceMd,
          ),
          decoration: BoxDecoration(
            color: posColors.softBlueBar,
            borderRadius: BorderRadius.circular(AppSizes.radiusCard),
          ),
          child: Wrap(
            spacing: AppSizes.spaceMd,
            runSpacing: AppSizes.spaceSm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Wrap(
                spacing: AppSizes.spaceMd,
                runSpacing: AppSizes.spaceSm,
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
                    width: 120,
                    height: useCompactDesktop ? 32 : AppSizes.masterFieldHeight,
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
                          horizontal: AppSizes.spaceMd,
                          vertical: 8,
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
                    height: useCompactDesktop ? 32 : AppSizes.masterFieldHeight,
                    child: FilledButton.icon(
                      onPressed: onLookup,
                      style: FilledButton.styleFrom(
                        backgroundColor: posColors.accent,
                        foregroundColor: posColors.onHeader,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceLg,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppSizes.masterFieldRadius),
                        ),
                      ),
                      icon: const Icon(Icons.search_rounded, size: 17),
                      label: Text(
                        'Lookup [F2]',
                        style: textTheme.bodySmall?.copyWith(
                          color: posColors.onHeader,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: useCompactDesktop ? 32 : AppSizes.masterFieldHeight,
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
                        horizontal: AppSizes.spaceMd,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _dateFormat.format(entryDate.toLocal()),
                            style: textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: AppSizes.spaceSm),
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 16,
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

        if (useCompactDesktop) {
          return _buildCompactDesktop(
            context: context,
            idAndDateBar: idAndDateBar,
            safeGroup: safeGroup,
            moneyFormatter: moneyFormatter,
          );
        }

        // Mobile / narrow tablet stacked scrollable layout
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
              fieldWidth: 220,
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
            AppTextField(
              icon: Icons.receipt_long_rounded,
              label: 'GSTIN NO',
              labelWidth: _labelWidth,
              controller: gstinController,
              readOnly: readOnly,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.map_rounded,
              label: 'State',
              labelWidth: _labelWidth,
              controller: stateController,
              readOnly: readOnly,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.phone_rounded,
              label: 'Phone no.',
              labelWidth: _labelWidth,
              controller: phoneController,
              readOnly: readOnly,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.email_outlined,
              label: 'E-mail',
              labelWidth: _labelWidth,
              controller: emailController,
              readOnly: readOnly,
              keyboardType: TextInputType.emailAddress,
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
            AppTextField(
              icon: Icons.location_city_rounded,
              label: 'City',
              labelWidth: _labelWidth,
              controller: cityController,
              readOnly: readOnly,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.pin_drop_outlined,
              label: 'Pin Code',
              labelWidth: _labelWidth,
              controller: pinCodeController,
              readOnly: readOnly,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.account_balance_wallet_outlined,
              label: 'Opening Bal.',
              labelWidth: _labelWidth,
              controller: openingBalanceController,
              readOnly: readOnly,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [moneyFormatter],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.credit_score_outlined,
              label: 'Credit Limit',
              labelWidth: _labelWidth,
              controller: creditLimitController,
              readOnly: readOnly,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [moneyFormatter],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.percent_rounded,
              label: 'Discount %',
              labelWidth: _labelWidth,
              controller: discountController,
              readOnly: readOnly,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppDateField(
              icon: Icons.cake_outlined,
              label: 'D.O. Birth',
              labelWidth: _labelWidth,
              fieldWidth: double.infinity,
              value: dateOfBirth,
              readOnly: readOnly,
              onChanged: onDateOfBirthChanged,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.savings_rounded,
              label: 'Salary',
              labelWidth: _labelWidth,
              controller: salaryController,
              readOnly: readOnly,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [moneyFormatter],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppDateField(
              icon: Icons.calendar_month_rounded,
              label: 'D.O. Joining',
              labelWidth: _labelWidth,
              fieldWidth: double.infinity,
              value: dateOfJoining,
              readOnly: readOnly,
              onChanged: onDateOfJoiningChanged,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            InkWell(
              onTap: readOnly ? null : () => onLeftChanged(!isLeft),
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
                const SizedBox(width: AppSizes.spaceSm),
                SizedBox(
                  height: AppSizes.masterFieldHeight,
                  child: FilledButton.icon(
                    onPressed: readOnly ? null : onSelectFile,
                    style: FilledButton.styleFrom(
                      backgroundColor: posColors.exitBg,
                      foregroundColor: posColors.exitContent,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceMd,
                      ),
                    ),
                    icon: const Icon(Icons.folder_open_rounded, size: 16),
                    label: const Text('Select'),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCompactDesktop({
    required BuildContext context,
    required Widget idAndDateBar,
    required String safeGroup,
    required TextInputFormatter moneyFormatter,
  }) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    const gap = 6.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        idAndDateBar,
        const SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _CompactAccountField(
                label: 'Name *',
                labelWidth: 82,
                controller: nameController,
                focusNode: nameFocusNode,
                readOnly: readOnly,
                errorText: nameError,
                onChanged: onNameChanged,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              flex: 2,
              child: _CompactDropdownField(
                label: 'Group',
                labelWidth: 52,
                value: safeGroup,
                items: groupOptions,
                readOnly: readOnly,
                onChanged: onGroupChanged,
              ),
            ),
          ],
        ),
        const SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _CompactAccountField(
                label: 'Address',
                labelWidth: 82,
                controller: addressController,
                readOnly: readOnly,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              flex: 2,
              child: _CompactAccountField(
                label: 'Transport',
                labelWidth: 70,
                controller: transportController,
                readOnly: readOnly,
              ),
            ),
          ],
        ),
        const SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: _CompactAccountField(
                label: 'GSTIN NO',
                labelWidth: 82,
                controller: gstinController,
                readOnly: readOnly,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactAccountField(
                label: 'State',
                labelWidth: 52,
                controller: stateController,
                readOnly: readOnly,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactAccountField(
                label: 'City',
                labelWidth: 44,
                controller: cityController,
                readOnly: readOnly,
              ),
            ),
          ],
        ),
        const SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: _CompactAccountField(
                label: 'Phone no.',
                labelWidth: 82,
                controller: phoneController,
                readOnly: readOnly,
                keyboardType: TextInputType.phone,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactAccountField(
                label: 'E-mail',
                labelWidth: 52,
                controller: emailController,
                readOnly: readOnly,
                keyboardType: TextInputType.emailAddress,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactAccountField(
                label: 'Pin Code',
                labelWidth: 64,
                controller: pinCodeController,
                readOnly: readOnly,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ],
        ),
        const SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: _CompactAccountField(
                label: 'Opening Bal.',
                labelWidth: 88,
                controller: openingBalanceController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [moneyFormatter],
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactAccountField(
                label: 'Credit Limit',
                labelWidth: 82,
                controller: creditLimitController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [moneyFormatter],
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactAccountField(
                label: 'Discount %',
                labelWidth: 78,
                controller: discountController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ],
        ),
        const SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: _CompactAccountField(
                label: 'Salary',
                labelWidth: 88,
                controller: salaryController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [moneyFormatter],
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactDateBox(
                label: 'D.O. Birth',
                labelWidth: 74,
                dateText: _dateFormat.format(dateOfBirth.toLocal()),
                readOnly: readOnly,
                onTap: () =>
                    _pickDate(context, dateOfBirth, onDateOfBirthChanged),
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _CompactDateBox(
                label: 'D.O. Join',
                labelWidth: 68,
                dateText: _dateFormat.format(dateOfJoining.toLocal()),
                readOnly: readOnly,
                onTap: () =>
                    _pickDate(context, dateOfJoining, onDateOfJoiningChanged),
              ),
            ),
          ],
        ),
        const SizedBox(height: gap),
        Divider(height: 1, color: posColors.cardBorder),
        const SizedBox(height: gap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Row(
                children: [
                  InkWell(
                    onTap: readOnly ? null : () => onLeftChanged(!isLeft),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSizes.spaceMd),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: isLeft,
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            onChanged: readOnly
                                ? null
                                : (val) => onLeftChanged(val ?? false),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Left',
                            style: textTheme.bodySmall?.copyWith(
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
                  Expanded(
                    child: _CompactAccountField(
                      label: 'Picture',
                      labelWidth: 56,
                      controller: pictureController,
                      readOnly: readOnly,
                      hintText: 'No file selected',
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  SizedBox(
                    height: 30,
                    child: FilledButton.icon(
                      onPressed: readOnly ? null : onSelectFile,
                      style: FilledButton.styleFrom(
                        backgroundColor: posColors.exitBg,
                        foregroundColor: posColors.exitContent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceMd,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.masterFieldRadius,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.folder_open_rounded, size: 15),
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
            ),
            const SizedBox(width: AppSizes.spaceMd),
            _PicturePreviewBox(picturePath: pictureController.text),
          ],
        ),
      ],
    );
  }
}

class _CompactAccountField extends StatelessWidget {
  const _CompactAccountField({
    required this.label,
    required this.labelWidth,
    required this.controller,
    required this.readOnly,
    this.focusNode,
    this.errorText,
    this.hintText,
    this.textAlign = TextAlign.left,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
  });

  final String label;
  final double labelWidth;
  final TextEditingController controller;
  final bool readOnly;
  final FocusNode? focusNode;
  final String? errorText;
  final String? hintText;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            '$label :',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: SizedBox(
            height: errorText == null ? 30 : null,
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              readOnly: readOnly,
              textAlign: textAlign,
              textAlignVertical: TextAlignVertical.center,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              onChanged: onChanged,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                isDense: true,
                hintText: hintText,
                errorText: errorText,
                filled: true,
                fillColor: readOnly
                    ? posColors.fieldReadOnlyBackground
                    : posColors.fieldBackground,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceSm,
                  vertical: 7,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.masterFieldRadius),
                  borderSide: BorderSide(color: posColors.fieldBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.masterFieldRadius),
                  borderSide: BorderSide(
                    color: readOnly ? posColors.fieldBorder : posColors.accent,
                    width: readOnly ? 1 : 1.5,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactDropdownField extends StatelessWidget {
  const _CompactDropdownField({
    required this.label,
    required this.labelWidth,
    required this.value,
    required this.items,
    required this.readOnly,
    required this.onChanged,
  });

  final String label;
  final double labelWidth;
  final String value;
  final List<String> items;
  final bool readOnly;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            '$label :',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
            decoration: BoxDecoration(
              color: readOnly
                  ? posColors.fieldReadOnlyBackground
                  : posColors.fieldBackground,
              borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              border: Border.all(color: posColors.fieldBorder),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                isDense: true,
                dropdownColor: colorScheme.surface,
                icon: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 16,
                  color: readOnly
                      ? colorScheme.onSurfaceVariant
                      : posColors.cardContent,
                ),
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                items: [
                  for (final item in items)
                    DropdownMenuItem(
                      value: item,
                      child: Text(item, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: readOnly
                    ? null
                    : (next) {
                        if (next != null) onChanged(next);
                      },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactDateBox extends StatelessWidget {
  const _CompactDateBox({
    required this.label,
    required this.labelWidth,
    required this.dateText,
    required this.readOnly,
    required this.onTap,
  });

  final String label;
  final double labelWidth;
  final String dateText;
  final bool readOnly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            '$label :',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Material(
            color: readOnly
                ? posColors.fieldReadOnlyBackground
                : posColors.fieldBackground,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              side: BorderSide(color: posColors.fieldBorder),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: readOnly ? null : onTap,
              child: SizedBox(
                height: 30,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          dateText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 14,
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
        ),
      ],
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
      width: 92,
      height: 54,
      padding: const EdgeInsets.all(AppSizes.spaceXs),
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
            size: 20,
            color: hasFile ? posColors.accent : colorScheme.onSurfaceVariant,
          ),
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
