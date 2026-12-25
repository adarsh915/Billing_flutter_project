import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_text_field.dart';

/// Pure presentation form body for Unit Master matching the reference layout.
class UnitForm extends StatelessWidget {
  const UnitForm({
    super.key,
    required this.nameController,
    required this.readOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookup,
    required this.onNameChanged,
  });

  final TextEditingController nameController;
  final bool readOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<String> onNameChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceLg,
            vertical: AppSizes.spaceMd,
          ),
          decoration: BoxDecoration(
            color: posColors.softBlueBar,
            borderRadius: BorderRadius.circular(AppSizes.radiusCard),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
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
          ),
        ),
        const SizedBox(height: AppSizes.spaceXl),
        AppTextField(
          icon: Icons.straighten_rounded,
          label: 'Unit',
          controller: nameController,
          focusNode: nameFocusNode,
          readOnly: readOnly,
          required: true,
          errorText: nameError,
          fieldWidth: 320,
          onChanged: onNameChanged,
        ),
      ],
    );
  }
}
