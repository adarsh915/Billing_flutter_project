import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_sizes.dart';

/// Curated Material color choices for floor/category swatch selection (no third-party packages).
const List<int> _defaultColorChoices = [
  0xFFFFFFFF,
  0xFFE3F2FD,
  0xFFBBDEFB,
  0xFFE8F5E9,
  0xFFC8E6C9,
  0xFFFFF8E1,
  0xFFFFECB3,
  0xFFFCE4EC,
  0xFFF8BBD0,
  0xFFEDE7F6,
  0xFFD1C4E9,
  0xFFE0F7FA,
  0xFFB2EBF2,
  0xFFFFF3E0,
  0xFFFFE0B2,
  0xFFECEFF1,
  0xFF1769D2,
  0xFF1E9E3E,
  0xFFF57C00,
  0xFF6A3FC4,
  0xFFE53935,
  0xFF00897B,
  0xFF3949AB,
  0xFF546E7A,
];

/// Reusable master form field displaying a color swatch with double-click (and tap in edit mode)
/// palette selection dialog.
class AppColorField extends StatelessWidget {
  const AppColorField({
    super.key,
    required this.icon,
    required this.label,
    required this.colorValue,
    required this.onChanged,
    this.labelWidth = AppSizes.masterFieldLabelWidth,
    this.swatchWidth = 76,
    this.helperText = 'Double-click to change color',
    this.dialogTitle = 'Select Color',
    this.readOnly = false,
    this.palette = _defaultColorChoices,
  });

  final IconData icon;
  final String label;
  final int colorValue;
  final ValueChanged<int> onChanged;
  final double labelWidth;
  final double swatchWidth;
  final String helperText;
  final String dialogTitle;
  final bool readOnly;
  final List<int> palette;

  Future<void> _openColorPicker(BuildContext context) async {
    if (readOnly) return;
    final picked = await showDialog<int>(
      context: context,
      builder: (_) => _ColorPickerDialog(
        title: dialogTitle,
        initialColorValue: colorValue,
        palette: palette,
      ),
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Row(
            children: [
              Icon(
                icon,
                size: AppSizes.masterFieldIconSize,
                color: posColors.cardContent,
              ),
              const SizedBox(width: AppSizes.spaceMd),
              Expanded(
                child: Text(
                  '$label :',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: posColors.cardContent,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSizes.spaceMd),
        MouseRegion(
          cursor: readOnly
              ? SystemMouseCursors.basic
              : SystemMouseCursors.click,
          child: GestureDetector(
            key: const ValueKey('app_color_field_swatch'),
            onDoubleTap: readOnly ? null : () => _openColorPicker(context),
            child: Container(
              width: swatchWidth,
              height: AppSizes.masterFieldHeight,
              decoration: BoxDecoration(
                color: Color(colorValue),
                borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
                border: Border.all(
                  color: readOnly ? posColors.fieldBorder : posColors.accent,
                  width: readOnly ? 1 : 1.5,
                ),
              ),
            ),
          ),
        ),
        if (!readOnly) ...[
          const SizedBox(width: AppSizes.spaceSm),
          SizedBox(
            height: AppSizes.masterFieldHeight,
            child: OutlinedButton.icon(
              onPressed: () => _openColorPicker(context),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: posColors.fieldBorder),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.spaceMd,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.masterFieldRadius),
                ),
              ),
              icon: Icon(
                Icons.palette_outlined,
                size: 16,
                color: posColors.cardContent,
              ),
              label: Text(
                'Pick',
                style: textTheme.bodySmall?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
        const SizedBox(width: AppSizes.spaceLg),
        Expanded(
          child: Text(
            helperText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall?.copyWith(
              color: readOnly
                  ? colorScheme.onSurfaceVariant
                  : posColors.cancelIcon,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorPickerDialog extends StatelessWidget {
  const _ColorPickerDialog({
    required this.title,
    required this.initialColorValue,
    required this.palette,
  });

  final String title;
  final int initialColorValue;
  final List<int> palette;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.masterCardRadius),
        side: BorderSide(color: posColors.cardBorder),
      ),
      title: Row(
        children: [
          Icon(Icons.palette_rounded, color: posColors.accent),
          const SizedBox(width: AppSizes.spaceMd),
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 320,
        child: Wrap(
          spacing: AppSizes.spaceMd,
          runSpacing: AppSizes.spaceMd,
          children: [
            for (final hex in palette)
              InkWell(
                key: ValueKey('color_$hex'),
                onTap: () => Navigator.of(context).pop(hex),
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                child: Container(
                  width: 44,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Color(hex),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: hex == initialColorValue
                          ? posColors.accent
                          : posColors.fieldBorder,
                      width: hex == initialColorValue ? 2.5 : 1,
                    ),
                  ),
                  child: hex == initialColorValue
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: ThemeData.estimateBrightnessForColor(
                                    Color(hex),
                                  ) ==
                                  Brightness.dark
                              ? posColors.onHeader
                              : posColors.cardContent,
                        )
                      : null,
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
