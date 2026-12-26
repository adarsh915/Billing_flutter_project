import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_date_field.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/code_name_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for User Master reusing core master widgets.
class UserForm extends StatelessWidget {
  const UserForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.branchIdController,
    required this.branchNameController,
    required this.userType,
    required this.userTypeOptions,
    required this.dateOfJoining,
    required this.rightsCount,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.confirmPasswordError,
    required this.nameFocusNode,
    required this.onLookupUser,
    required this.onLookupBranch,
    required this.onNameChanged,
    required this.onUserTypeChanged,
    required this.onConfirmPasswordChanged,
    required this.onDateChanged,
    required this.onBranchIdChanged,
    required this.onOpenRights,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController branchIdController;
  final TextEditingController branchNameController;
  final String userType;
  final List<String> userTypeOptions;
  final DateTime dateOfJoining;
  final int rightsCount;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final String? confirmPasswordError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookupUser;
  final VoidCallback onLookupBranch;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onUserTypeChanged;
  final ValueChanged<String> onConfirmPasswordChanged;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<String> onBranchIdChanged;
  final VoidCallback onOpenRights;

  static const double _labelWidth = 188;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final safeType =
        userTypeOptions.contains(userType) ? userType : userTypeOptions.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecordIdBar(
          label: 'Cashier Id',
          controller: idController,
          readOnly: idReadOnly,
          onLookup: onLookupUser,
        ),
        const SizedBox(height: AppSizes.spaceXl),
        AppTextField(
          icon: Icons.person_rounded,
          label: 'Cashier Name',
          labelWidth: _labelWidth,
          controller: nameController,
          focusNode: nameFocusNode,
          readOnly: readOnly,
          required: true,
          errorText: nameError,
          fieldWidth: 340,
          onChanged: onNameChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppDropdownField<String>(
          icon: Icons.admin_panel_settings_outlined,
          label: 'Cashier Type',
          labelWidth: _labelWidth,
          fieldWidth: 240,
          value: safeType,
          items: userTypeOptions,
          labelBuilder: (item) => item,
          readOnly: readOnly,
          onChanged: onUserTypeChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppTextField(
          icon: Icons.lock_rounded,
          label: 'Password',
          labelWidth: _labelWidth,
          controller: passwordController,
          readOnly: readOnly,
          obscureText: true,
          fieldWidth: 280,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppTextField(
          icon: Icons.lock_reset_rounded,
          label: 'Re-confirm Password',
          labelWidth: _labelWidth,
          controller: confirmPasswordController,
          readOnly: readOnly,
          obscureText: true,
          errorText: confirmPasswordError,
          fieldWidth: 280,
          onChanged: onConfirmPasswordChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppDateField(
          icon: Icons.calendar_month_rounded,
          label: 'Date of Joining',
          labelWidth: _labelWidth,
          fieldWidth: 220,
          value: dateOfJoining,
          readOnly: readOnly,
          onChanged: onDateChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        CodeNameField(
          icon: Icons.store_rounded,
          label: 'BRANCH',
          labelWidth: _labelWidth,
          codeController: branchIdController,
          nameController: branchNameController,
          readOnly: readOnly,
          onCodeChanged: onBranchIdChanged,
          onLookup: onLookupBranch,
        ),
        const SizedBox(height: AppSizes.spaceXl),
        Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: _labelWidth + AppSizes.spaceMd),
            child: SizedBox(
              height: 44,
              child: FilledButton.icon(
                onPressed: onOpenRights,
                style: FilledButton.styleFrom(
                  backgroundColor: posColors.softBlueBar,
                  foregroundColor: posColors.cardContent,
                  side: BorderSide(color: posColors.fieldBorder),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceXxl,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                  ),
                ),
                icon: Icon(
                  Icons.verified_user_rounded,
                  size: 20,
                  color: posColors.accent,
                ),
                label: Text(
                  'Rights ($rightsCount)',
                  style: textTheme.bodyMedium?.copyWith(
                    color: posColors.cardContent,
                    fontWeight: FontWeight.w700,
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
