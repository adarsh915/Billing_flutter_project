import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Branch Master using paired rows so all fields fit cleanly.
class BranchForm extends StatelessWidget {
  const BranchForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.addressController,
    required this.stateController,
    required this.gstinController,
    required this.cityPincodeController,
    required this.ipAddressController,
    required this.databaseNameController,
    required this.userController,
    required this.passcodeController,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookup,
    required this.onNameChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController stateController;
  final TextEditingController gstinController;
  final TextEditingController cityPincodeController;
  final TextEditingController ipAddressController;
  final TextEditingController databaseNameController;
  final TextEditingController userController;
  final TextEditingController passcodeController;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<String> onNameChanged;

  static const double _labelWidth = 156;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final useTwoColumns = constraints.maxWidth >= 660;

        final stateField = AppTextField(
          icon: Icons.map_rounded,
          label: 'State',
          labelWidth: _labelWidth,
          controller: stateController,
          readOnly: readOnly,
        );

        final cityPincodeField = AppTextField(
          icon: Icons.location_city_rounded,
          label: 'City & Pincode',
          labelWidth: _labelWidth,
          controller: cityPincodeController,
          readOnly: readOnly,
        );

        final gstinField = AppTextField(
          icon: Icons.receipt_long_rounded,
          label: 'GSTIN NO',
          labelWidth: _labelWidth,
          controller: gstinController,
          readOnly: readOnly,
        );

        final ipAddressField = AppTextField(
          icon: Icons.dns_rounded,
          label: 'IP Address',
          labelWidth: _labelWidth,
          controller: ipAddressController,
          readOnly: readOnly,
        );

        final dbNameField = AppTextField(
          icon: Icons.storage_rounded,
          label: 'Database Name',
          labelWidth: _labelWidth,
          controller: databaseNameController,
          readOnly: readOnly,
        );

        final userField = AppTextField(
          icon: Icons.person_rounded,
          label: 'User',
          labelWidth: _labelWidth,
          controller: userController,
          readOnly: readOnly,
        );

        final passcodeField = AppTextField(
          icon: Icons.lock_rounded,
          label: 'Passcode',
          labelWidth: _labelWidth,
          controller: passcodeController,
          readOnly: readOnly,
          obscureText: true,
          fieldWidth: useTwoColumns ? null : 280,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecordIdBar(
              label: 'Branch Code',
              controller: idController,
              readOnly: idReadOnly,
              onLookup: onLookup,
            ),
            const SizedBox(height: AppSizes.spaceLg),
            AppTextField(
              icon: Icons.store_rounded,
              label: 'Branch Name',
              labelWidth: _labelWidth,
              controller: nameController,
              focusNode: nameFocusNode,
              readOnly: readOnly,
              required: true,
              errorText: nameError,
              onChanged: onNameChanged,
            ),
            const SizedBox(height: AppSizes.spaceLg),
            AppTextField(
              icon: Icons.location_on_rounded,
              label: 'Address',
              labelWidth: _labelWidth,
              controller: addressController,
              readOnly: readOnly,
            ),
            const SizedBox(height: AppSizes.spaceLg),
            if (useTwoColumns) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: stateField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: cityPincodeField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceLg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: gstinField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: ipAddressField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceLg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: dbNameField),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: userField),
                ],
              ),
              const SizedBox(height: AppSizes.spaceLg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: passcodeField),
                  const SizedBox(width: AppSizes.spaceXl),
                  const Spacer(),
                ],
              ),
            ] else ...[
              stateField,
              const SizedBox(height: AppSizes.spaceLg),
              gstinField,
              const SizedBox(height: AppSizes.spaceLg),
              cityPincodeField,
              const SizedBox(height: AppSizes.spaceLg),
              ipAddressField,
              const SizedBox(height: AppSizes.spaceLg),
              dbNameField,
              const SizedBox(height: AppSizes.spaceLg),
              userField,
              const SizedBox(height: AppSizes.spaceLg),
              passcodeField,
            ],
          ],
        );
      },
    );
  }
}
