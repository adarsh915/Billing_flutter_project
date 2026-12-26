import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Compact themed row used across the dense Item Master form.
class ItemFieldRow extends StatelessWidget {
  const ItemFieldRow({
    super.key,
    required this.label,
    required this.child,
    this.labelWidth = 148,
    this.required = false,
  });

  final String label;
  final Widget child;
  final double labelWidth;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: labelWidth,
          child: Text(
            required ? '$label * :' : (label.endsWith('?') ? label : '$label :'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodyMedium?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.spaceSm),
        Expanded(child: child),
      ],
    );
  }
}

/// Compact bordered input box matching `AppTextField` theme tokens.
class ItemTextBox extends StatelessWidget {
  const ItemTextBox({
    super.key,
    required this.controller,
    required this.readOnly,
    this.width,
    this.errorText,
    this.focusNode,
    this.hintText,
    this.textAlign = TextAlign.left,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
  });

  final TextEditingController controller;
  final bool readOnly;
  final double? width;
  final String? errorText;
  final FocusNode? focusNode;
  final String? hintText;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final field = TextField(
      controller: controller,
      focusNode: focusNode,
      readOnly: readOnly,
      textAlign: textAlign,
      textAlignVertical: TextAlignVertical.center,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      style: textTheme.bodyMedium?.copyWith(
        color: colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        errorText: errorText,
        filled: true,
        fillColor: readOnly
            ? posColors.fieldReadOnlyBackground
            : posColors.fieldBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceMd,
          vertical: 9,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          borderSide: BorderSide(color: posColors.fieldBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          borderSide: BorderSide(
            color: readOnly ? posColors.fieldBorder : posColors.accent,
            width: readOnly ? 1 : 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
    );

    if (width != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(width: width, child: field),
      );
    }
    return field;
  }
}

/// Compact bordered dropdown matching `ItemTextBox` height and theme tokens.
class ItemDropdownBox<T> extends StatelessWidget {
  const ItemDropdownBox({
    super.key,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
    required this.readOnly,
    this.width,
  });

  final T value;
  final List<T> items;
  final String Function(T item) labelBuilder;
  final ValueChanged<T> onChanged;
  final bool readOnly;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final safeValue = items.contains(value) ? value : items.first;

    final box = Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: readOnly
            ? posColors.fieldReadOnlyBackground
            : posColors.fieldBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: posColors.fieldBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: safeValue,
          isExpanded: true,
          isDense: true,
          dropdownColor: colorScheme.surface,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: readOnly
                ? colorScheme.onSurfaceVariant
                : posColors.cardContent,
          ),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
          items: [
            for (final item in items)
              DropdownMenuItem<T>(
                value: item,
                child: Text(
                  labelBuilder(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: readOnly
              ? null
              : (selected) {
                  if (selected != null) onChanged(selected);
                },
        ),
      ),
    );

    if (width != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(width: width, child: box),
      );
    }
    return box;
  }
}

/// Preview box for item picture filename.
class ItemPicturePreview extends StatelessWidget {
  const ItemPicturePreview({super.key, required this.picturePath});

  final String picturePath;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = picturePath.trim().isNotEmpty;

    return Container(
      width: 132,
      height: 112,
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: posColors.fieldReadOnlyBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: posColors.fieldBorder),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFile ? Icons.image_rounded : Icons.inventory_2_outlined,
            size: 30,
            color: hasFile ? posColors.accent : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSizes.spaceXs),
          Text(
            hasFile ? picturePath.trim() : 'No Picture',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}
