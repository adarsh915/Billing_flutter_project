import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/app_text_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';
import '../../../data/models/fa_group.dart';

/// Pure presentation form body for FA Group Master reusing core master widgets.
class FaGroupForm extends StatelessWidget {
  const FaGroupForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.aliasController,
    required this.underGroup,
    required this.underGroupOptions,
    required this.balanceSheetType,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookup,
    required this.onNameChanged,
    required this.onUnderGroupChanged,
    required this.onBalanceSheetTypeChanged,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController aliasController;
  final String underGroup;
  final List<String> underGroupOptions;
  final BalanceSheetType balanceSheetType;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onUnderGroupChanged;
  final ValueChanged<BalanceSheetType> onBalanceSheetTypeChanged;

  static const double _labelWidth = 186;
  static const double _fieldWidth = 380;

  @override
  Widget build(BuildContext context) {
    final safeUnderValue = underGroupOptions.contains(underGroup)
        ? underGroup
        : underGroupOptions.first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RecordIdBar(
          label: 'Group Code',
          controller: idController,
          readOnly: idReadOnly,
          onLookup: onLookup,
        ),
        const SizedBox(height: AppSizes.spaceXl),
        AppTextField(
          icon: Icons.account_tree_rounded,
          label: 'Group Name',
          labelWidth: _labelWidth,
          controller: nameController,
          focusNode: nameFocusNode,
          readOnly: readOnly,
          required: true,
          errorText: nameError,
          fieldWidth: _fieldWidth,
          onChanged: onNameChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppTextField(
          icon: Icons.label_outline_rounded,
          label: 'Alias',
          labelWidth: _labelWidth,
          controller: aliasController,
          readOnly: readOnly,
          fieldWidth: _fieldWidth,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppDropdownField<String>(
          icon: Icons.folder_outlined,
          label: 'Under',
          labelWidth: _labelWidth,
          fieldWidth: _fieldWidth,
          value: safeUnderValue,
          items: underGroupOptions,
          labelBuilder: (item) => item,
          readOnly: readOnly,
          onChanged: onUnderGroupChanged,
        ),
        const SizedBox(height: AppSizes.spaceLg),
        AppDropdownField<BalanceSheetType>(
          icon: Icons.balance_rounded,
          label: 'Balance Sheet Type',
          labelWidth: _labelWidth,
          fieldWidth: _fieldWidth,
          value: balanceSheetType,
          items: BalanceSheetType.values,
          labelBuilder: (item) => item.label,
          readOnly: readOnly,
          onChanged: onBalanceSheetTypeChanged,
        ),
      ],
    );
  }
}
