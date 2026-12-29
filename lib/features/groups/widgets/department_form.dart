import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_color_field.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/code_name_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Department Master reusing core master widgets.
class DepartmentForm extends StatelessWidget {
  const DepartmentForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.locationController,
    required this.counterIdController,
    required this.counterNameController,
    required this.displayOnScreen,
    required this.colorValue,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookupDepartment,
    required this.onLookupCounter,
    required this.onNameChanged,
    required this.onDisplayOnScreenChanged,
    required this.onColorChanged,
    required this.onCounterIdChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController locationController;
  final TextEditingController counterIdController;
  final TextEditingController counterNameController;
  final bool displayOnScreen;
  final int colorValue;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookupDepartment;
  final VoidCallback onLookupCounter;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<bool> onDisplayOnScreenChanged;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<String> onCounterIdChanged;

  static const double _labelWidth = 176;
  static const List<bool> _yesNoOptions = [true, false];

  static String _yesNoLabel(bool value) => value ? 'Y' : 'N';

  @override
  Widget build(BuildContext context) {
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
          icon: Icons.restaurant_menu_rounded,
          label: 'MENU',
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
        AppDropdownField<bool>(
          icon: Icons.monitor_rounded,
          label: 'Display On Screen',
          labelWidth: _labelWidth,
          value: displayOnScreen,
          items: _yesNoOptions,
          labelBuilder: _yesNoLabel,
          readOnly: readOnly,
          onChanged: onDisplayOnScreenChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppTextField(
          icon: Icons.location_on_rounded,
          label: 'Display Location',
          labelWidth: _labelWidth,
          controller: locationController,
          readOnly: readOnly,
          fieldWidth: 110,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppColorField(
          icon: Icons.color_lens_rounded,
          label: 'Color on T.Screen',
          labelWidth: _labelWidth,
          colorValue: colorValue,
          readOnly: readOnly,
          helperText: 'Double-click to change touch screen color',
          dialogTitle: 'Select Department Color',
          onChanged: onColorChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        CodeNameField(
          icon: Icons.point_of_sale_rounded,
          label: 'Counter',
          labelWidth: _labelWidth,
          codeController: counterIdController,
          nameController: counterNameController,
          readOnly: readOnly,
          onCodeChanged: onCounterIdChanged,
          onLookup: onLookupCounter,
        ),
      ],
    );
  }
}
