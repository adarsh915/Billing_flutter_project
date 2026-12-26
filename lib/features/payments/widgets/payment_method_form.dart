import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_dropdown_field.dart';
import '../../../core/widgets/master/record_id_bar.dart';

/// Pure presentation form body for Payment Method Master reusing core master widgets.
class PaymentMethodForm extends StatelessWidget {
  const PaymentMethodForm({
    super.key,
    required this.idController,
    required this.modeName,
    required this.modeOptions,
    required this.isAccepted,
    required this.readOnly,
    required this.idReadOnly,
    required this.onLookup,
    required this.onModeChanged,
    required this.onAcceptedChanged,
  });

  final TextEditingController idController;
  final String modeName;
  final List<String> modeOptions;
  final bool isAccepted;
  final bool readOnly;
  final bool idReadOnly;
  final VoidCallback onLookup;
  final ValueChanged<String> onModeChanged;
  final ValueChanged<bool> onAcceptedChanged;

  static const List<bool> _yesNo = [true, false];
  static String _yesNoLabel(bool value) => value ? 'Y' : 'N';

  @override
  Widget build(BuildContext context) {
    final safeMode =
        modeOptions.contains(modeName) ? modeName : modeOptions.first;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 480;
        final labelW = isMobile ? 124.0 : AppSizes.masterFieldLabelWidth;
        final modeFieldW = isMobile ? 180.0 : 320.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            RecordIdBar(
              label: 'Payment Code',
              controller: idController,
              readOnly: idReadOnly,
              onLookup: onLookup,
            ),
            const SizedBox(height: AppSizes.spaceXl),
            AppDropdownField<String>(
              icon: Icons.payments_rounded,
              label: 'Payment Mode',
              labelWidth: labelW,
              fieldWidth: modeFieldW,
              value: safeMode,
              items: modeOptions,
              labelBuilder: (item) => item,
              readOnly: readOnly,
              onChanged: onModeChanged,
            ),
            const SizedBox(height: AppSizes.spaceLg),
            AppDropdownField<bool>(
              icon: Icons.verified_outlined,
              label: 'Accepted',
              labelWidth: labelW,
              fieldWidth: 96,
              value: isAccepted,
              items: _yesNo,
              labelBuilder: _yesNoLabel,
              readOnly: readOnly,
              onChanged: onAcceptedChanged,
            ),
          ],
        );
      },
    );
  }
}
