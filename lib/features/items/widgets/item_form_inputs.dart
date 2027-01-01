import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';

/// Compact themed row used across the Item Master form with aligned labels and inputs.
class ItemFieldRow extends StatelessWidget {
  const ItemFieldRow({
    super.key,
    required this.label,
    required this.child,
    this.labelWidth = 148,
    this.required = false,
    this.compact = false,
  });

  final String label;
  final Widget child;
  final double labelWidth;
  final bool required;
  final bool compact;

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
            style: (compact ? textTheme.bodySmall : textTheme.bodyMedium)
                ?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
        ),
        SizedBox(width: compact ? AppSizes.spaceXs : AppSizes.spaceSm),
        Expanded(child: child),
      ],
    );
  }
}

/// Real container-bordered input box ensuring exact height parity with [ItemDropdownBox]
/// and dead-center vertical text alignment across both Flutter Web and Desktop.
class ItemTextBox extends StatefulWidget {
  const ItemTextBox({
    super.key,
    required this.controller,
    required this.readOnly,
    this.width,
    this.height = 36,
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
  final double height;
  final String? errorText;
  final FocusNode? focusNode;
  final String? hintText;
  final TextAlign textAlign;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  @override
  State<ItemTextBox> createState() => _ItemTextBoxState();
}

class _ItemTextBoxState extends State<ItemTextBox> {
  FocusNode? _internalFocusNode;
  bool _hasFocus = false;

  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _effectiveFocusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(covariant ItemTextBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChange);
      _internalFocusNode?.removeListener(_onFocusChange);
      _effectiveFocusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onFocusChange);
    _internalFocusNode?.removeListener(_onFocusChange);
    _internalFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted && _hasFocus != _effectiveFocusNode.hasFocus) {
      setState(() => _hasFocus = _effectiveFocusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isCompact = widget.height <= 33;
    final hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    final borderColor = hasError
        ? colorScheme.error
        : (_hasFocus && !widget.readOnly
            ? posColors.accent
            : posColors.fieldBorder);
    final borderWidth =
        (hasError || (_hasFocus && !widget.readOnly)) ? 1.5 : 1.0;

    final box = Container(
      height: widget.height,
      width: widget.width,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? AppSizes.spaceSm : AppSizes.spaceMd,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.readOnly
            ? posColors.fieldReadOnlyBackground
            : posColors.fieldBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _effectiveFocusNode,
        readOnly: widget.readOnly,
        textAlign: widget.textAlign,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.inputFormatters,
        onChanged: widget.onChanged,
        style:
            (isCompact ? textTheme.bodySmall : textTheme.bodyMedium)?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
          height: 1.15,
        ),
        decoration: InputDecoration(
          isCollapsed: true,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          errorBorder: InputBorder.none,
          focusedErrorBorder: InputBorder.none,
          hintText: widget.hintText,
          hintStyle: (isCompact ? textTheme.bodySmall : textTheme.bodyMedium)
              ?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );

    final wrapped = hasError
        ? Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              box,
              Padding(
                padding: const EdgeInsets.only(top: 2, left: 4),
                child: Text(
                  widget.errorText!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          )
        : box;

    if (widget.width != null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: wrapped,
      );
    }
    return wrapped;
  }
}

/// Bordered dropdown matching [ItemTextBox] height, padding, and theme tokens pixel-for-pixel.
class ItemDropdownBox<T> extends StatelessWidget {
  const ItemDropdownBox({
    super.key,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onChanged,
    required this.readOnly,
    this.width,
    this.height = 36,
  });

  final T value;
  final List<T> items;
  final String Function(T item) labelBuilder;
  final ValueChanged<T> onChanged;
  final bool readOnly;
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final safeValue = items.contains(value) ? value : items.first;
    final isCompact = height <= 33;

    final box = Container(
      height: height,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? AppSizes.spaceSm : AppSizes.spaceMd,
      ),
      alignment: Alignment.center,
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
            size: isCompact ? 16 : 18,
            color: readOnly
                ? colorScheme.onSurfaceVariant
                : posColors.cardContent,
          ),
          style: (isCompact
                  ? Theme.of(context).textTheme.bodySmall
                  : Theme.of(context).textTheme.bodyMedium)
              ?.copyWith(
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
  const ItemPicturePreview({
    super.key,
    required this.picturePath,
    this.width = 132,
    this.height = 112,
  });

  final String picturePath;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final hasFile = picturePath.trim().isNotEmpty;
    final isCompact = height < 80;

    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(isCompact ? AppSizes.spaceXs : AppSizes.spaceMd),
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
            size: isCompact ? 20 : 30,
            color: hasFile ? posColors.accent : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 2),
          Text(
            hasFile ? picturePath.trim() : 'No Picture',
            maxLines: isCompact ? 1 : 2,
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
