import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Compact labeled `dd/MM/yyyy` date picker chip shared across utility screens.
class UtilityDateBox extends StatelessWidget {
  const UtilityDateBox({
    super.key,
    required this.label,
    required this.valueUtc,
    required this.onChanged,
  });

  final String label;
  final DateTime valueUtc;
  final ValueChanged<DateTime> onChanged;

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: valueUtc.toLocal(),
      firstDate: DateTime(2000),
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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: posColors.cardContent,
            ),
          ),
          const SizedBox(width: AppSizes.spaceXs),
        ],
        InkWell(
          onTap: () => _pickDate(context),
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
            decoration: BoxDecoration(
              color: posColors.fieldBackground,
              borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              border: Border.all(color: posColors.fieldBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _dateFormat.format(valueUtc.toLocal()),
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                Icon(
                  Icons.calendar_today_rounded,
                  size: 15,
                  color: posColors.cardContent,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
