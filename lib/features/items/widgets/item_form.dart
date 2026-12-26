import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_sizes.dart';
import '../../../core/widgets/master/app_color_field.dart';
import '../../../data/dummy/item_dummy.dart';
import 'item_form_inputs.dart';

/// Responsive Item Master form body supporting desktop 2-column and mobile 1-column layouts.
class ItemForm extends StatelessWidget {
  const ItemForm({
    super.key,
    required this.idController,
    required this.nameController,
    required this.saleUnitFactorController,
    required this.purchaseUnitFactorController,
    required this.saleRateController,
    required this.mrpController,
    required this.happyHourRateController,
    required this.purchaseRateController,
    required this.openingStockController,
    required this.morningTimeController,
    required this.closingStockController,
    required this.leastQtyController,
    required this.reorderLevelController,
    required this.nextReorderLevelController,
    required this.cessController,
    required this.hsnController,
    required this.parentItemController,
    required this.displayLocationController,
    required this.validityDaysController,
    required this.weightController,
    required this.prepMinutesController,
    required this.salesmanShareController,
    required this.remarkController,
    required this.ingredientController,
    required this.localNameController,
    required this.pictureController,
    required this.department,
    required this.menuName,
    required this.saleUnit,
    required this.purchaseUnit,
    required this.gstPercent,
    required this.taxType,
    required this.displayOnScreen,
    required this.colorValue,
    required this.isInventoryItem,
    required this.printInCoupon,
    required this.productionBranch,
    required this.itemType,
    required this.departmentStock,
    required this.expiryApplied,
    required this.inventoryType,
    required this.readOnly,
    required this.idReadOnly,
    required this.nameError,
    required this.nameFocusNode,
    required this.onLookup,
    required this.onNameChanged,
    required this.onDepartmentChanged,
    required this.onMenuChanged,
    required this.onSaleUnitChanged,
    required this.onPurchaseUnitChanged,
    required this.onGstChanged,
    required this.onTaxTypeChanged,
    required this.onDisplayOnScreenChanged,
    required this.onColorChanged,
    required this.onInventoryItemChanged,
    required this.onPrintInCouponChanged,
    required this.onProductionBranchChanged,
    required this.onItemTypeChanged,
    required this.onDepartmentStockChanged,
    required this.onExpiryAppliedChanged,
    required this.onInventoryTypeChanged,
    required this.onSelectFile,
  });

  final TextEditingController idController;
  final TextEditingController nameController;
  final TextEditingController saleUnitFactorController;
  final TextEditingController purchaseUnitFactorController;
  final TextEditingController saleRateController;
  final TextEditingController mrpController;
  final TextEditingController happyHourRateController;
  final TextEditingController purchaseRateController;
  final TextEditingController openingStockController;
  final TextEditingController morningTimeController;
  final TextEditingController closingStockController;
  final TextEditingController leastQtyController;
  final TextEditingController reorderLevelController;
  final TextEditingController nextReorderLevelController;
  final TextEditingController cessController;
  final TextEditingController hsnController;
  final TextEditingController parentItemController;
  final TextEditingController displayLocationController;
  final TextEditingController validityDaysController;
  final TextEditingController weightController;
  final TextEditingController prepMinutesController;
  final TextEditingController salesmanShareController;
  final TextEditingController remarkController;
  final TextEditingController ingredientController;
  final TextEditingController localNameController;
  final TextEditingController pictureController;
  final String department;
  final String menuName;
  final String saleUnit;
  final String purchaseUnit;
  final int gstPercent;
  final String taxType;
  final bool displayOnScreen;
  final int colorValue;
  final bool isInventoryItem;
  final bool printInCoupon;
  final String productionBranch;
  final String itemType;
  final bool departmentStock;
  final bool expiryApplied;
  final String inventoryType;
  final bool readOnly;
  final bool idReadOnly;
  final String? nameError;
  final FocusNode nameFocusNode;
  final VoidCallback onLookup;
  final ValueChanged<String> onNameChanged;
  final ValueChanged<String> onDepartmentChanged;
  final ValueChanged<String> onMenuChanged;
  final ValueChanged<String> onSaleUnitChanged;
  final ValueChanged<String> onPurchaseUnitChanged;
  final ValueChanged<int> onGstChanged;
  final ValueChanged<String> onTaxTypeChanged;
  final ValueChanged<bool> onDisplayOnScreenChanged;
  final ValueChanged<int> onColorChanged;
  final ValueChanged<bool> onInventoryItemChanged;
  final ValueChanged<bool> onPrintInCouponChanged;
  final ValueChanged<String> onProductionBranchChanged;
  final ValueChanged<String> onItemTypeChanged;
  final ValueChanged<bool> onDepartmentStockChanged;
  final ValueChanged<bool> onExpiryAppliedChanged;
  final ValueChanged<String> onInventoryTypeChanged;
  final VoidCallback onSelectFile;

  static const List<bool> _yesNo = [true, false];
  static String _yesNoLabel(bool value) => value ? 'Y' : 'N';

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final moneyFmt = FilteringTextInputFormatter.allow(RegExp(r'[\d.]'));
    final digitsFmt = FilteringTextInputFormatter.digitsOnly;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 780;
        final isMobile = constraints.maxWidth < 480;
        final labelW = isMobile ? 124.0 : 148.0;

        final idBar = Container(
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
              Text(
                'Item Code :',
                style: textTheme.titleSmall?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ItemTextBox(
                controller: idController,
                readOnly: idReadOnly,
                width: 148,
              ),
              SizedBox(
                height: 36,
                child: FilledButton.icon(
                  onPressed: onLookup,
                  style: FilledButton.styleFrom(
                    backgroundColor: posColors.accent,
                    foregroundColor: posColors.onHeader,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceLg,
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
              if (isWide)
                Container(
                  constraints: const BoxConstraints(minWidth: 240, maxWidth: 420),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceLg,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: posColors.fieldBackground,
                    borderRadius:
                        BorderRadius.circular(AppSizes.masterFieldRadius),
                    border: Border.all(color: posColors.fieldBorder),
                  ),
                  child: Text(
                    nameController.text.isEmpty ? '—' : nameController.text,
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
        );

        final leftColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ItemFieldRow(
              label: 'SUNIT',
              labelWidth: labelW,
              child: Row(
                children: [
                  ItemDropdownBox<String>(
                    value: saleUnit,
                    items: itemUnitsDummy,
                    labelBuilder: (v) => v,
                    readOnly: readOnly,
                    width: 84,
                    onChanged: onSaleUnitChanged,
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  ItemTextBox(
                    controller: saleUnitFactorController,
                    readOnly: readOnly,
                    width: 60,
                    keyboardType: TextInputType.number,
                    inputFormatters: [moneyFmt],
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  Flexible(
                    child: Text(
                      saleUnit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: posColors.cardContent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'PUNIT',
              labelWidth: labelW,
              child: Row(
                children: [
                  ItemDropdownBox<String>(
                    value: purchaseUnit,
                    items: itemUnitsDummy,
                    labelBuilder: (v) => v,
                    readOnly: readOnly,
                    width: 84,
                    onChanged: onPurchaseUnitChanged,
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  ItemTextBox(
                    controller: purchaseUnitFactorController,
                    readOnly: readOnly,
                    width: 60,
                    keyboardType: TextInputType.number,
                    inputFormatters: [moneyFmt],
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  Flexible(
                    child: Text(
                      purchaseUnit,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: posColors.cardContent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Sale Rate',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: saleRateController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'MRP',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: mrpController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Happy Hour Rate',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: happyHourRateController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Purchase Rate',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: purchaseRateController,
                readOnly: readOnly,
                textAlign: TextAlign.right,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Opening Stock',
              labelWidth: labelW,
              child: Wrap(
                spacing: AppSizes.spaceSm,
                runSpacing: AppSizes.spaceXs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ItemTextBox(
                    controller: openingStockController,
                    readOnly: readOnly,
                    width: 82,
                    textAlign: TextAlign.right,
                    inputFormatters: [moneyFmt],
                  ),
                  Text(
                    'Morning',
                    style: textTheme.bodySmall?.copyWith(
                      color: posColors.cardContent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  ItemTextBox(
                    controller: morningTimeController,
                    readOnly: readOnly,
                    width: 72,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Closing Stock',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: closingStockController,
                readOnly: readOnly,
                width: 96,
                textAlign: TextAlign.right,
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Least Quantity',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: leastQtyController,
                readOnly: readOnly,
                width: 96,
                textAlign: TextAlign.right,
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Reorder Level',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: reorderLevelController,
                readOnly: readOnly,
                width: 96,
                textAlign: TextAlign.right,
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Next Reorder Lvl',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: nextReorderLevelController,
                readOnly: readOnly,
                width: 96,
                textAlign: TextAlign.right,
                inputFormatters: [moneyFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'GST @',
              labelWidth: labelW,
              child: Wrap(
                spacing: AppSizes.spaceSm,
                runSpacing: AppSizes.spaceXs,
                children: [
                  ItemDropdownBox<int>(
                    value: gstPercent,
                    items: itemGstRatesDummy,
                    labelBuilder: (v) => '$v',
                    readOnly: readOnly,
                    width: 74,
                    onChanged: onGstChanged,
                  ),
                  ItemDropdownBox<String>(
                    value: taxType,
                    items: itemTaxTypesDummy,
                    labelBuilder: (v) => v,
                    readOnly: readOnly,
                    width: 146,
                    onChanged: onTaxTypeChanged,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Cess %',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: cessController,
                readOnly: readOnly,
                width: 96,
                inputFormatters: [digitsFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Display On Screen',
              labelWidth: labelW,
              child: ItemDropdownBox<bool>(
                value: displayOnScreen,
                items: _yesNo,
                labelBuilder: _yesNoLabel,
                readOnly: readOnly,
                width: 78,
                onChanged: onDisplayOnScreenChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            AppColorField(
              icon: Icons.color_lens_rounded,
              label: 'Color on TScreen',
              labelWidth: labelW,
              swatchWidth: 68,
              colorValue: colorValue,
              readOnly: readOnly,
              helperText: 'Double-click to pick',
              dialogTitle: 'Select Item Color',
              onChanged: onColorChanged,
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Inventory Item ?',
              labelWidth: labelW,
              child: ItemDropdownBox<bool>(
                value: isInventoryItem,
                items: _yesNo,
                labelBuilder: _yesNoLabel,
                readOnly: readOnly,
                width: 78,
                onChanged: onInventoryItemChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Print In Coupon ?',
              labelWidth: labelW,
              child: ItemDropdownBox<bool>(
                value: printInCoupon,
                items: _yesNo,
                labelBuilder: _yesNoLabel,
                readOnly: readOnly,
                width: 78,
                onChanged: onPrintInCouponChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Production Branch',
              labelWidth: labelW,
              child: ItemDropdownBox<String>(
                value: productionBranch,
                items: itemBranchesDummy,
                labelBuilder: (v) => v,
                readOnly: readOnly,
                onChanged: onProductionBranchChanged,
              ),
            ),
          ],
        );

        final rightColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ItemFieldRow(
              label: 'Department',
              labelWidth: labelW,
              child: ItemDropdownBox<String>(
                value: department,
                items: itemDepartmentsDummy,
                labelBuilder: (v) => v,
                readOnly: readOnly,
                onChanged: onDepartmentChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'MENU',
              labelWidth: labelW,
              child: ItemDropdownBox<String>(
                value: menuName,
                items: itemMenusDummy,
                labelBuilder: (v) => v,
                readOnly: readOnly,
                onChanged: onMenuChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'HSN Code',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: hsnController,
                readOnly: readOnly,
                width: 150,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Parent Item',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: parentItemController,
                readOnly: readOnly,
                width: 150,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Display Location',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: displayLocationController,
                readOnly: readOnly,
                width: 120,
                inputFormatters: [digitsFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Validity Days',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: validityDaysController,
                readOnly: readOnly,
                width: 120,
                inputFormatters: [digitsFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Weight',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: weightController,
                readOnly: readOnly,
                width: 150,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Item Type',
              labelWidth: labelW,
              child: ItemDropdownBox<String>(
                value: itemType,
                items: itemTypesDummy,
                labelBuilder: (v) => v,
                readOnly: readOnly,
                width: 150,
                onChanged: onItemTypeChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Department Stock',
              labelWidth: labelW,
              child: ItemDropdownBox<bool>(
                value: departmentStock,
                items: _yesNo,
                labelBuilder: _yesNoLabel,
                readOnly: readOnly,
                width: 78,
                onChanged: onDepartmentStockChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Expiry Applied',
              labelWidth: labelW,
              child: ItemDropdownBox<bool>(
                value: expiryApplied,
                items: _yesNo,
                labelBuilder: _yesNoLabel,
                readOnly: readOnly,
                width: 78,
                onChanged: onExpiryAppliedChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Inventory Type',
              labelWidth: labelW,
              child: ItemDropdownBox<String>(
                value: inventoryType,
                items: itemInventoryTypesDummy,
                labelBuilder: (v) => v,
                readOnly: readOnly,
                width: 78,
                onChanged: onInventoryTypeChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Prep Minutes',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: prepMinutesController,
                readOnly: readOnly,
                width: 100,
                inputFormatters: [digitsFmt],
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Salesman Share %',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: salesmanShareController,
                readOnly: readOnly,
                width: 100,
                textAlign: TextAlign.right,
                inputFormatters: [digitsFmt],
              ),
            ),
          ],
        );

        final notesFields = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ItemFieldRow(
              label: 'Remark',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: remarkController,
                readOnly: readOnly,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Ingredient',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: ingredientController,
                readOnly: readOnly,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'L. Name',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: localNameController,
                readOnly: readOnly,
              ),
            ),
            const SizedBox(height: AppSizes.spaceSm),
            ItemFieldRow(
              label: 'Picture',
              labelWidth: labelW,
              child: Row(
                children: [
                  Expanded(
                    child: ItemTextBox(
                      controller: pictureController,
                      readOnly: readOnly,
                      hintText: 'No file selected',
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  SizedBox(
                    height: 36,
                    child: FilledButton.icon(
                      onPressed: readOnly ? null : onSelectFile,
                      style: FilledButton.styleFrom(
                        backgroundColor: posColors.exitBg,
                        foregroundColor: posColors.exitContent,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceMd,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.masterFieldRadius,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.folder_open_rounded, size: 16),
                      label: Text(
                        isMobile ? 'Pick' : 'Select File',
                        style: textTheme.bodySmall?.copyWith(
                          color: posColors.exitContent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            idBar,
            const SizedBox(height: AppSizes.spaceMd),
            ItemFieldRow(
              label: 'ITEM NAME',
              labelWidth: labelW,
              required: true,
              child: ItemTextBox(
                controller: nameController,
                focusNode: nameFocusNode,
                readOnly: readOnly,
                errorText: nameError,
                onChanged: onNameChanged,
              ),
            ),
            const SizedBox(height: AppSizes.spaceMd),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: leftColumn),
                  const SizedBox(width: AppSizes.spaceXl),
                  Expanded(child: rightColumn),
                ],
              )
            else ...[
              leftColumn,
              const SizedBox(height: AppSizes.spaceMd),
              Divider(color: posColors.cardBorder),
              const SizedBox(height: AppSizes.spaceMd),
              rightColumn,
            ],
            const SizedBox(height: AppSizes.spaceMd),
            Divider(color: posColors.cardBorder),
            const SizedBox(height: AppSizes.spaceMd),
            if (isWide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(child: notesFields),
                  const SizedBox(width: AppSizes.spaceXl),
                  ItemPicturePreview(picturePath: pictureController.text),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  notesFields,
                  const SizedBox(height: AppSizes.spaceMd),
                  Align(
                    alignment: Alignment.centerLeft,
                    child:
                        ItemPicturePreview(picturePath: pictureController.text),
                  ),
                ],
              ),
          ],
        );
      },
    );
  }
}
