import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Modifier Master reusing core master widgets.
class ModifierForm extends StatelessWidget {
  const ModifierForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookup,
    required this.onNameChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<String> onNameChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecordIdBar(
          label: 'Modifier Code',
          controller: idController,
          readOnly: idReadOnly,
          onLookup: onLookup,
        ),
        const SizedBox(height: AppSizes.spaceXl),
        AppTextField(
          icon: Icons.edit_note_rounded,
          label: 'Name',
          controller: nameController,
          focusNode: nameFocusNode,
          readOnly: readOnly,
          required: true,
          errorText: nameError,
          fieldWidth: 380,
          onChanged: onNameChanged,
        ),
      ],
    );
  }
}
