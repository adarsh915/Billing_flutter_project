import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_color_field.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Floor Master reusing core master widgets.
class FloorForm extends StatelessWidget {
  const FloorForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.colorValue,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookup,
    required this.onNameChanged,
    required this.onColorChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final int colorValue;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<int> onColorChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecordIdBar(
          label: 'Floor Code',
          controller: idController,
          readOnly: idReadOnly,
          onLookup: onLookup,
        ),
        const SizedBox(height: AppSizes.spaceXl),
        AppTextField(
          icon: Icons.layers_rounded,
          label: 'Floor Name',
          controller: nameController,
          focusNode: nameFocusNode,
          readOnly: readOnly,
          required: true,
          errorText: nameError,
          fieldWidth: 380,
          onChanged: onNameChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppColorField(
          icon: Icons.color_lens_rounded,
          label: 'Color',
          colorValue: colorValue,
          readOnly: readOnly,
          helperText: 'Double-click to change color of this floor',
          dialogTitle: 'Select Floor Color',
          onChanged: onColorChanged,
        ),
      ],
    );
  }
}
