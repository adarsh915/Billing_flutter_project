import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_date_field.dart';
import '../../../core/widgets/master/app_text_field.dart';

/// Pure presentation form body for Barcode Printing matching the reference layout.
class BarcodeForm extends StatelessWidget {
  const BarcodeForm({
    super.key,
    required this.searchCodeController,
    required this.barcodeController,
    required this.itemNameController,
    required this.codeController,
    required this.weightController,
    required this.mrpController,
    required this.saleRateController,
    required this.ingredientsController,
    required this.bestBeforeController,
    required this.qtyController,
    required this.addWeightToBarcode,
    required this.printDate,
    required this.onOpenItemHelp,
    required this.onSearchCodeSubmitted,
    required this.onAddWeightChanged,
    required this.onDateChanged,
  });

  final TextEditingController searchCodeController;
  final TextEditingController barcodeController;
  final TextEditingController itemNameController;
  final TextEditingController codeController;
  final TextEditingController weightController;
  final TextEditingController mrpController;
  final TextEditingController saleRateController;
  final TextEditingController ingredientsController;
  final TextEditingController bestBeforeController;
  final TextEditingController qtyController;
  final bool addWeightToBarcode;
  final DateTime printDate;
  final VoidCallback onOpenItemHelp;
  final ValueChanged<String> onSearchCodeSubmitted;
  final ValueChanged<bool> onAddWeightChanged;
  final ValueChanged<DateTime> onDateChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final moneyFmt = FilteringTextInputFormatter.allow(RegExp(r'[\d.]'));

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 480;
        final labelW = isMobile ? 114.0 : 142.0;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spaceLg,
                vertical: AppSizes.spaceMd,
              ),
              decoration: BoxDecoration(
                color: posColors.softBlueBar,
                borderRadius: BorderRadius.circular(AppSizes.radiusCard),
              ),
              child: Wrap(
                spacing: AppSizes.spaceMd,
                runSpacing: AppSizes.spaceSm,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: isMobile ? null : 88,
                    child: Text(
                      'Item :',
                      style: textTheme.titleSmall?.copyWith(
                        color: posColors.cardContent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: isMobile ? 164 : 240,
                    height: AppSizes.masterFieldHeight,
                    child: TextField(
                      controller: searchCodeController,
                      onSubmitted: onSearchCodeSubmitted,
                      textAlignVertical: TextAlignVertical.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Enter code / name',
                        filled: true,
                        fillColor: posColors.fieldBackground,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceLg,
                          vertical: 10,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.masterFieldRadius,
                          ),
                          borderSide: BorderSide(color: posColors.fieldBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.masterFieldRadius,
                          ),
                          borderSide: BorderSide(
                            color: posColors.accent,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    height: AppSizes.masterFieldHeight,
                    child: Material(
                      color: posColors.addIcon,
                      borderRadius:
                          BorderRadius.circular(AppSizes.masterFieldRadius),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: const ValueKey('barcode_item_help_button'),
                        onTap: onOpenItemHelp,
                        child: Center(
                          child: Text(
                            '?',
                            style: textTheme.titleMedium?.copyWith(
                              color: posColors.onHeader,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceLg),
            AppTextField(
              icon: Icons.qr_code_rounded,
              label: 'BarCode',
              labelWidth: labelW,
              controller: barcodeController,
              fieldWidth: 260,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.inventory_2_rounded,
              label: 'ITEM',
              labelWidth: labelW,
              controller: itemNameController,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.tag_rounded,
              label: 'CODE',
              labelWidth: labelW,
              controller: codeController,
              fieldWidth: 160,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            Wrap(
              spacing: AppSizes.spaceMd,
              runSpacing: AppSizes.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: isMobile ? double.infinity : labelW + 170,
                  child: AppTextField(
                    icon: Icons.scale_rounded,
                    label: 'WEIGHT',
                    labelWidth: labelW,
                    controller: weightController,
                    fieldWidth: 160,
                  ),
                ),
                InkWell(
                  onTap: () => onAddWeightChanged(!addWeightToBarcode),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: addWeightToBarcode,
                        visualDensity: VisualDensity.compact,
                        onChanged: (val) => onAddWeightChanged(val ?? false),
                      ),
                      Text(
                        'Add weight to barcode',
                        style: textTheme.bodyMedium?.copyWith(
                          color: posColors.cardContent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            Row(
              children: [
                SizedBox(
                  width: labelW,
                  child: Row(
                    children: [
                      Icon(
                        Icons.currency_rupee_rounded,
                        size: AppSizes.masterFieldIconSize,
                        color: posColors.cardContent,
                      ),
                      const SizedBox(width: AppSizes.spaceMd),
                      Expanded(
                        child: Text(
                          'MRP :',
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
                Flexible(
                  child: SizedBox(
                    width: 128,
                    child: TextField(
                      controller: mrpController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [moneyFmt],
                      textAlignVertical: TextAlignVertical.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _boxDecoration(posColors, 'MRP'),
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceMd),
                Flexible(
                  child: SizedBox(
                    width: 128,
                    child: TextField(
                      controller: saleRateController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [moneyFmt],
                      textAlignVertical: TextAlignVertical.center,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _boxDecoration(posColors, 'Rate'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.list_alt_rounded,
              label: 'INGREDIENTS',
              labelWidth: labelW,
              controller: ingredientsController,
              maxLines: 2,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.event_available_rounded,
              label: 'BEST BEFORE',
              labelWidth: labelW,
              controller: bestBeforeController,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppDateField(
              icon: Icons.calendar_month_rounded,
              label: 'DATE',
              labelWidth: labelW,
              fieldWidth: 196,
              value: printDate,
              onChanged: onDateChanged,
            ),
            const SizedBox(height: AppSizes.spaceMd),
            AppTextField(
              icon: Icons.confirmation_number_outlined,
              label: 'QTY',
              labelWidth: labelW,
              controller: qtyController,
              fieldWidth: 132,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
          ],
        );
      },
    );
  }

  InputDecoration _boxDecoration(PosColors posColors, String hint) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
      filled: true,
      fillColor: posColors.fieldBackground,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMd,
        vertical: 10,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        borderSide: BorderSide(color: posColors.fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        borderSide: BorderSide(color: posColors.accent, width: 1.5),
      ),
    );
  }
}
