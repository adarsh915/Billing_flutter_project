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
    required this.morningTimeFromController,
    required this.morningTimeToController,
    required this.eveningTimeFromController,
    required this.eveningTimeToController,
    required this.closingStockController,
    required this.leastQtyController,
    required this.reorderLevelController,
    required this.nextReorderLevelController,
    required this.onlineRateController,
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
  final TextEditingController morningTimeFromController;
  final TextEditingController morningTimeToController;
  final TextEditingController eveningTimeFromController;
  final TextEditingController eveningTimeToController;
  final TextEditingController closingStockController;
  final TextEditingController leastQtyController;
  final TextEditingController reorderLevelController;
  final TextEditingController nextReorderLevelController;
  final TextEditingController onlineRateController;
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
        final useCompactDesktop = constraints.maxWidth >= 700;
        final isMobile = constraints.maxWidth < 480;
        final labelW = isMobile ? 124.0 : 148.0;

        // When rendered inside a non-scrolling desktop card, `constraints.maxHeight`
        // is bounded — size rows dynamically so ALL 39 fields fit with zero scroll.
        final availH = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : MediaQuery.sizeOf(context).height - 320;
        final gap =
            useCompactDesktop ? (availH < 430 ? 4.0 : 6.0) : AppSizes.spaceSm;
        final computedH = useCompactDesktop
            ? ((availH - (11 * gap) - 18) / 12).clamp(26.0, 38.0)
            : 36.0;
        final barH = computedH.clamp(28.0, 38.0);

        final codeLabel = Text(
          'Item Code :',
          style: (computedH < 31 ? textTheme.bodySmall : textTheme.titleSmall)
              ?.copyWith(
            color: posColors.cardContent,
            fontWeight: FontWeight.w700,
          ),
        );
        final codeBox = ItemTextBox(
          controller: idController,
          readOnly: idReadOnly,
          width: 120,
          height: useCompactDesktop ? barH : 36,
        );
        final lookupButton = SizedBox(
          height: useCompactDesktop ? barH : 36,
          child: FilledButton.icon(
            onPressed: onLookup,
            style: FilledButton.styleFrom(
              backgroundColor: posColors.accent,
              foregroundColor: posColors.onHeader,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spaceMd,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              ),
            ),
            icon: Icon(
              Icons.search_rounded,
              size: useCompactDesktop ? 16 : 18,
            ),
            label: Text(
              'Lookup [F2]',
              style: (useCompactDesktop
                      ? textTheme.bodySmall
                      : textTheme.bodyMedium)
                  ?.copyWith(
                color: posColors.onHeader,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
        final namePreview = Container(
          height: useCompactDesktop ? barH : 36,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
          decoration: BoxDecoration(
            color: posColors.fieldBackground,
            borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
            border: Border.all(color: posColors.fieldBorder),
          ),
          child: Tooltip(
            message: nameController.text,
            child: Text(
              nameController.text.isEmpty ? '—' : nameController.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: (useCompactDesktop
                      ? textTheme.bodySmall
                      : textTheme.bodyMedium)
                  ?.copyWith(
                color: posColors.cardContent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );

        final idBar = Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.spaceMd,
            vertical: useCompactDesktop ? 5 : AppSizes.spaceMd,
          ),
          decoration: BoxDecoration(
            color: posColors.softBlueBar,
            borderRadius: BorderRadius.circular(AppSizes.radiusCard),
          ),
          child: constraints.maxWidth >= 520
              ? Row(
                  children: [
                    codeLabel,
                    const SizedBox(width: AppSizes.spaceSm),
                    codeBox,
                    const SizedBox(width: AppSizes.spaceSm),
                    lookupButton,
                    const SizedBox(width: AppSizes.spaceSm),
                    Expanded(child: namePreview),
                  ],
                )
              : Wrap(
                  spacing: AppSizes.spaceMd,
                  runSpacing: AppSizes.spaceSm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    codeLabel,
                    codeBox,
                    lookupButton,
                    if (constraints.maxWidth >= 340) namePreview,
                  ],
                ),
        );

        if (useCompactDesktop) {
          return _buildCompactDesktop(
            context: context,
            idBar: idBar,
            moneyFmt: moneyFmt,
            digitsFmt: digitsFmt,
            rowHeight: computedH,
            gap: gap,
          );
        }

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
              label: 'Online Rate',
              labelWidth: labelW,
              child: ItemTextBox(
                controller: onlineRateController,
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
            _StockAndTimingSection(
              labelWidth: labelW,
              readOnly: readOnly,
              moneyFmt: moneyFmt,
              openingStockController: openingStockController,
              closingStockController: closingStockController,
              leastQtyController: leastQtyController,
              reorderLevelController: reorderLevelController,
              nextReorderLevelController: nextReorderLevelController,
              morningTimeFromController: morningTimeFromController,
              morningTimeToController: morningTimeToController,
              eveningTimeFromController: eveningTimeFromController,
              eveningTimeToController: eveningTimeToController,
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
            leftColumn,
            const SizedBox(height: AppSizes.spaceMd),
            Divider(color: posColors.cardBorder),
            const SizedBox(height: AppSizes.spaceMd),
            rightColumn,
            const SizedBox(height: AppSizes.spaceMd),
            Divider(color: posColors.cardBorder),
            const SizedBox(height: AppSizes.spaceMd),
            notesFields,
            const SizedBox(height: AppSizes.spaceMd),
            Align(
              alignment: Alignment.centerLeft,
              child: ItemPicturePreview(picturePath: pictureController.text),
            ),
          ],
        );
      },
    );
  }

  /// Adaptive 3-column desktop layout displaying ALL 39 Item Master fields on a single screen
  /// sized mathematically to `availableHeight` — zero scrollbars on 720p, 900p, and 1080p.
  Widget _buildCompactDesktop({
    required BuildContext context,
    required Widget idBar,
    required TextInputFormatter moneyFmt,
    required TextInputFormatter digitsFmt,
    required double rowHeight,
    required double gap,
  }) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final h = rowHeight;
    final isTall = h >= 34;
    final compactText = h < 34;
    final lw1 = isTall ? 112.0 : 102.0;
    final lw2 = isTall ? 114.0 : 104.0;
    final lw3 = isTall ? 92.0 : 84.0;
    final pL = isTall ? 72.0 : 66.0;
    final pR = isTall ? 68.0 : 62.0;

    final col1 = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ItemFieldRow(
          label: 'SUNIT',
          labelWidth: lw1,
          compact: compactText,
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: ItemDropdownBox<String>(
                  value: saleUnit,
                  items: itemUnitsDummy,
                  labelBuilder: (v) => v,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onSaleUnitChanged,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: ItemTextBox(
                  controller: saleUnitFactorController,
                  readOnly: readOnly,
                  height: h,
                  textAlign: TextAlign.right,
                  keyboardType: TextInputType.number,
                  inputFormatters: [moneyFmt],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'PUNIT',
          labelWidth: lw1,
          compact: compactText,
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: ItemDropdownBox<String>(
                  value: purchaseUnit,
                  items: itemUnitsDummy,
                  labelBuilder: (v) => v,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onPurchaseUnitChanged,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 2,
                child: ItemTextBox(
                  controller: purchaseUnitFactorController,
                  readOnly: readOnly,
                  height: h,
                  textAlign: TextAlign.right,
                  keyboardType: TextInputType.number,
                  inputFormatters: [moneyFmt],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Sale Rate',
          labelWidth: lw1,
          compact: compactText,
          child: ItemTextBox(
            controller: saleRateController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'MRP',
          labelWidth: lw1,
          compact: compactText,
          child: ItemTextBox(
            controller: mrpController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Online Rate',
          labelWidth: lw1,
          compact: compactText,
          child: ItemTextBox(
            controller: onlineRateController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Happy Hour',
          labelWidth: lw1,
          compact: compactText,
          child: ItemTextBox(
            controller: happyHourRateController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Purchase Rate',
          labelWidth: lw1,
          compact: compactText,
          child: ItemTextBox(
            controller: purchaseRateController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'GST @',
          labelWidth: lw1,
          compact: compactText,
          child: Row(
            children: [
              SizedBox(
                width: 60,
                child: ItemDropdownBox<int>(
                  value: gstPercent,
                  items: itemGstRatesDummy,
                  labelBuilder: (v) => '$v',
                  readOnly: readOnly,
                  height: h,
                  onChanged: onGstChanged,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ItemDropdownBox<String>(
                  value: taxType,
                  items: itemTaxTypesDummy,
                  labelBuilder: (v) => v,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onTaxTypeChanged,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final col2 = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ItemFieldRow(
          label: 'Opening Stock',
          labelWidth: lw2,
          compact: compactText,
          child: ItemTextBox(
            controller: openingStockController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Closing Stock',
          labelWidth: lw2,
          compact: compactText,
          child: ItemTextBox(
            controller: closingStockController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Least Qty',
          labelWidth: lw2,
          compact: compactText,
          child: ItemTextBox(
            controller: leastQtyController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Reorder Lvl',
          labelWidth: lw2,
          compact: compactText,
          child: ItemTextBox(
            controller: reorderLevelController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Next Reorder',
          labelWidth: lw2,
          compact: compactText,
          child: ItemTextBox(
            controller: nextReorderLevelController,
            readOnly: readOnly,
            height: h,
            textAlign: TextAlign.right,
            inputFormatters: [moneyFmt],
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Morning Time',
          labelWidth: lw2,
          compact: compactText,
          child: _InlineTimeRange(
            fromController: morningTimeFromController,
            toController: morningTimeToController,
            readOnly: readOnly,
            height: h,
            defaultFrom: const TimeOfDay(hour: 9, minute: 0),
            defaultTo: const TimeOfDay(hour: 12, minute: 0),
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Evening Time',
          labelWidth: lw2,
          compact: compactText,
          child: _InlineTimeRange(
            fromController: eveningTimeFromController,
            toController: eveningTimeToController,
            readOnly: readOnly,
            height: h,
            defaultFrom: const TimeOfDay(hour: 17, minute: 0),
            defaultTo: const TimeOfDay(hour: 21, minute: 0),
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Prod. Branch',
          labelWidth: lw2,
          compact: compactText,
          child: ItemDropdownBox<String>(
            value: productionBranch,
            items: itemBranchesDummy,
            labelBuilder: (v) => v,
            readOnly: readOnly,
            height: h,
            onChanged: onProductionBranchChanged,
          ),
        ),
      ],
    );

    final col3 = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ItemFieldRow(
          label: 'HSN Code',
          labelWidth: lw3,
          compact: compactText,
          child: ItemTextBox(
            controller: hsnController,
            readOnly: readOnly,
            height: h,
          ),
        ),
        SizedBox(height: gap),
        ItemFieldRow(
          label: 'Parent Item',
          labelWidth: lw3,
          compact: compactText,
          child: ItemTextBox(
            controller: parentItemController,
            readOnly: readOnly,
            height: h,
          ),
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: ItemFieldRow(
                label: 'Disp. Loc.',
                labelWidth: pL,
                compact: compactText,
                child: ItemTextBox(
                  controller: displayLocationController,
                  readOnly: readOnly,
                  height: h,
                  textAlign: TextAlign.right,
                  inputFormatters: [digitsFmt],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ItemFieldRow(
                label: 'Validity',
                labelWidth: pR,
                compact: compactText,
                child: ItemTextBox(
                  controller: validityDaysController,
                  readOnly: readOnly,
                  height: h,
                  textAlign: TextAlign.right,
                  inputFormatters: [digitsFmt],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: ItemFieldRow(
                label: 'Weight',
                labelWidth: pL,
                compact: compactText,
                child: ItemTextBox(
                  controller: weightController,
                  readOnly: readOnly,
                  height: h,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ItemFieldRow(
                label: 'Prep Min',
                labelWidth: pR,
                compact: compactText,
                child: ItemTextBox(
                  controller: prepMinutesController,
                  readOnly: readOnly,
                  height: h,
                  textAlign: TextAlign.right,
                  inputFormatters: [digitsFmt],
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: ItemFieldRow(
                label: 'Item Type',
                labelWidth: pL,
                compact: compactText,
                child: ItemDropdownBox<String>(
                  value: itemType,
                  items: itemTypesDummy,
                  labelBuilder: (v) => v,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onItemTypeChanged,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ItemFieldRow(
                label: 'Inv. Type',
                labelWidth: pR,
                compact: compactText,
                child: ItemDropdownBox<String>(
                  value: inventoryType,
                  items: itemInventoryTypesDummy,
                  labelBuilder: (v) => v,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onInventoryTypeChanged,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: ItemFieldRow(
                label: 'Share %',
                labelWidth: pL,
                compact: compactText,
                child: ItemTextBox(
                  controller: salesmanShareController,
                  readOnly: readOnly,
                  height: h,
                  textAlign: TextAlign.right,
                  inputFormatters: [digitsFmt],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _CompactColorSwatch(
                colorValue: colorValue,
                readOnly: readOnly,
                height: h,
                labelWidth: pR,
                compact: compactText,
                onChanged: onColorChanged,
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: ItemFieldRow(
                label: 'Screen ?',
                labelWidth: pL,
                compact: compactText,
                child: ItemDropdownBox<bool>(
                  value: displayOnScreen,
                  items: _yesNo,
                  labelBuilder: _yesNoLabel,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onDisplayOnScreenChanged,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ItemFieldRow(
                label: 'Inv. Item ?',
                labelWidth: pR,
                compact: compactText,
                child: ItemDropdownBox<bool>(
                  value: isInventoryItem,
                  items: _yesNo,
                  labelBuilder: _yesNoLabel,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onInventoryItemChanged,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              child: ItemFieldRow(
                label: 'Coupon ?',
                labelWidth: 62,
                compact: compactText,
                child: ItemDropdownBox<bool>(
                  value: printInCoupon,
                  items: _yesNo,
                  labelBuilder: _yesNoLabel,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onPrintInCouponChanged,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ItemFieldRow(
                label: 'Dept Stk',
                labelWidth: 56,
                compact: compactText,
                child: ItemDropdownBox<bool>(
                  value: departmentStock,
                  items: _yesNo,
                  labelBuilder: _yesNoLabel,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onDepartmentStockChanged,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ItemFieldRow(
                label: 'Expiry',
                labelWidth: 46,
                compact: compactText,
                child: ItemDropdownBox<bool>(
                  value: expiryApplied,
                  items: _yesNo,
                  labelBuilder: _yesNoLabel,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onExpiryAppliedChanged,
                ),
              ),
            ),
          ],
        ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        idBar,
        SizedBox(height: gap),
        Row(
          children: [
            Expanded(
              flex: 5,
              child: ItemFieldRow(
                label: 'ITEM NAME',
                labelWidth: lw1,
                required: true,
                compact: compactText,
                child: ItemTextBox(
                  controller: nameController,
                  focusNode: nameFocusNode,
                  readOnly: readOnly,
                  height: h,
                  errorText: nameError,
                  onChanged: onNameChanged,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spaceLg),
            Expanded(
              flex: 3,
              child: ItemFieldRow(
                label: 'Dept',
                labelWidth: 46,
                compact: compactText,
                child: ItemDropdownBox<String>(
                  value: department,
                  items: itemDepartmentsDummy,
                  labelBuilder: (v) => v,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onDepartmentChanged,
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spaceLg),
            Expanded(
              flex: 3,
              child: ItemFieldRow(
                label: 'MENU',
                labelWidth: 50,
                compact: compactText,
                child: ItemDropdownBox<String>(
                  value: menuName,
                  items: itemMenusDummy,
                  labelBuilder: (v) => v,
                  readOnly: readOnly,
                  height: h,
                  onChanged: onMenuChanged,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: gap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: col1),
            const SizedBox(width: AppSizes.spaceLg),
            Expanded(child: col2),
            const SizedBox(width: AppSizes.spaceLg),
            Expanded(child: col3),
          ],
        ),
        SizedBox(height: gap),
        Divider(height: 1, color: posColors.cardBorder),
        SizedBox(height: gap),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ItemFieldRow(
                          label: 'Remark',
                          labelWidth: 74,
                          compact: compactText,
                          child: ItemTextBox(
                            controller: remarkController,
                            readOnly: readOnly,
                            height: h,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceLg),
                      Expanded(
                        child: ItemFieldRow(
                          label: 'Ingredient',
                          labelWidth: 82,
                          compact: compactText,
                          child: ItemTextBox(
                            controller: ingredientController,
                            readOnly: readOnly,
                            height: h,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: gap),
                  Row(
                    children: [
                      Expanded(
                        child: ItemFieldRow(
                          label: 'L. Name',
                          labelWidth: 74,
                          compact: compactText,
                          child: ItemTextBox(
                            controller: localNameController,
                            readOnly: readOnly,
                            height: h,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSizes.spaceLg),
                      Expanded(
                        child: ItemFieldRow(
                          label: 'Picture',
                          labelWidth: 82,
                          compact: compactText,
                          child: Row(
                            children: [
                              Expanded(
                                child: ItemTextBox(
                                  controller: pictureController,
                                  readOnly: readOnly,
                                  height: h,
                                  hintText: 'No file selected',
                                ),
                              ),
                              const SizedBox(width: 6),
                              SizedBox(
                                height: h,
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
                                  icon: const Icon(
                                    Icons.folder_open_rounded,
                                    size: 15,
                                  ),
                                  label: Text(
                                    'Select',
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
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSizes.spaceLg),
            ItemPicturePreview(
              picturePath: pictureController.text,
              width: isTall ? 104 : 90,
              height: h * 2 + gap,
            ),
          ],
        ),
      ],
    );
  }
}

/// Inline single-row time range picker (`From` to `To`) reusing `_EnterTimeDialog`.
class _InlineTimeRange extends StatefulWidget {
  const _InlineTimeRange({
    required this.fromController,
    required this.toController,
    required this.readOnly,
    required this.height,
    required this.defaultFrom,
    required this.defaultTo,
  });

  final TextEditingController fromController;
  final TextEditingController toController;
  final bool readOnly;
  final double height;
  final TimeOfDay defaultFrom;
  final TimeOfDay defaultTo;

  @override
  State<_InlineTimeRange> createState() => _InlineTimeRangeState();
}

class _InlineTimeRangeState extends State<_InlineTimeRange> {
  TimeOfDay _parseOrFallback(String raw, TimeOfDay fallback) {
    final trimmed = raw.trim().toUpperCase();
    final match =
        RegExp(r'^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?$').firstMatch(trimmed);
    if (match != null) {
      var h = int.tryParse(match.group(1) ?? '');
      final m = int.tryParse(match.group(2) ?? '');
      final period = match.group(3);
      if (h != null && m != null && m >= 0 && m < 60) {
        if (period == 'AM') {
          if (h == 12) h = 0;
          if (h >= 0 && h < 12) return TimeOfDay(hour: h, minute: m);
        } else if (period == 'PM') {
          if (h >= 1 && h < 12) h += 12;
          if (h >= 12 && h < 24) return TimeOfDay(hour: h, minute: m);
        } else if (h >= 0 && h < 24) {
          return TimeOfDay(hour: h, minute: m);
        }
      }
    }
    return fallback;
  }

  String _formatTime(TimeOfDay time) {
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final h12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final h = h12.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  Future<void> _pick(
    TextEditingController controller,
    TimeOfDay fallback,
  ) async {
    if (widget.readOnly) return;
    final initial = _parseOrFallback(controller.text, fallback);
    final result = await showDialog<Object>(
      context: context,
      builder: (_) => _EnterTimeDialog(initialTime: initial),
    );
    if (!mounted || result == null) return;

    TimeOfDay? picked;
    if (result is _SwitchToDialPicker) {
      picked = await showTimePicker(
        context: context,
        initialTime: result.currentTime,
        initialEntryMode: TimePickerEntryMode.dial,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child ?? const SizedBox.shrink(),
        ),
      );
    } else if (result is TimeOfDay) {
      picked = result;
    }

    if (picked != null && mounted) {
      setState(() => controller.text = _formatTime(picked!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    Widget buildSlot(TextEditingController ctrl, String hint, TimeOfDay fb) {
      final radius = BorderRadius.circular(AppSizes.masterFieldRadius);
      return Expanded(
        child: Material(
          color: widget.readOnly
              ? posColors.fieldReadOnlyBackground
              : posColors.fieldBackground,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(
              color: widget.readOnly ? posColors.fieldBorder : posColors.accent,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.readOnly ? null : () => _pick(ctrl, fb),
            borderRadius: radius,
            child: SizedBox(
              height: widget.height,
              child: Center(
                child: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: ctrl,
                  builder: (_, val, _) {
                    final hasValue = val.text.trim().isNotEmpty;
                    return Text(
                      hasValue ? val.text.trim() : hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: hasValue
                            ? colorScheme.onSurface
                            : colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        buildSlot(widget.fromController, 'From', widget.defaultFrom),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'to',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        buildSlot(widget.toController, 'To', widget.defaultTo),
      ],
    );
  }
}

/// Compact color swatch button used inside the 3-column desktop Item Master grid.
class _CompactColorSwatch extends StatelessWidget {
  const _CompactColorSwatch({
    required this.colorValue,
    required this.readOnly,
    required this.height,
    required this.labelWidth,
    required this.compact,
    required this.onChanged,
  });

  final int colorValue;
  final bool readOnly;
  final double height;
  final double labelWidth;
  final bool compact;
  final ValueChanged<int> onChanged;

  static const List<int> _palette = [
    0xFFFFFFFF,
    0xFFE3F2FD,
    0xFFBBDEFB,
    0xFFE8F5E9,
    0xFFFFF8E1,
    0xFFFCE4EC,
    0xFFEDE7F6,
    0xFFFFF3E0,
    0xFF1769D2,
    0xFF1E9E3E,
    0xFFF57C00,
    0xFFE53935,
  ];

  Future<void> _pickColor(BuildContext context) async {
    if (readOnly) return;
    final picked = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Select Item Color'),
        content: Wrap(
          spacing: AppSizes.spaceSm,
          runSpacing: AppSizes.spaceSm,
          children: [
            for (final hex in _palette)
              InkWell(
                onTap: () => Navigator.of(dialogContext).pop(hex),
                child: Container(
                  width: 38,
                  height: 30,
                  decoration: BoxDecoration(
                    color: Color(hex),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(
                      color: hex == colorValue
                          ? context.posColors.accent
                          : context.posColors.fieldBorder,
                      width: hex == colorValue ? 2 : 1,
                    ),
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    return ItemFieldRow(
      label: 'Color',
      labelWidth: labelWidth,
      compact: compact,
      child: Tooltip(
        message: readOnly ? 'Item Color' : 'Click to pick touch screen color',
        child: InkWell(
          onTap: readOnly ? null : () => _pickColor(context),
          onDoubleTap: readOnly ? null : () => _pickColor(context),
          borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
          child: Container(
            height: height,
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
    );
  }
}

/// Side-by-side stock inputs and Morning/Evening time range pickers matching the reference layout.
class _StockAndTimingSection extends StatelessWidget {
  const _StockAndTimingSection({
    required this.labelWidth,
    required this.readOnly,
    required this.moneyFmt,
    required this.openingStockController,
    required this.closingStockController,
    required this.leastQtyController,
    required this.reorderLevelController,
    required this.nextReorderLevelController,
    required this.morningTimeFromController,
    required this.morningTimeToController,
    required this.eveningTimeFromController,
    required this.eveningTimeToController,
  });

  final double labelWidth;
  final bool readOnly;
  final TextInputFormatter moneyFmt;
  final TextEditingController openingStockController;
  final TextEditingController closingStockController;
  final TextEditingController leastQtyController;
  final TextEditingController reorderLevelController;
  final TextEditingController nextReorderLevelController;
  final TextEditingController morningTimeFromController;
  final TextEditingController morningTimeToController;
  final TextEditingController eveningTimeFromController;
  final TextEditingController eveningTimeToController;

  @override
  Widget build(BuildContext context) {
    final stockColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ItemFieldRow(
          label: 'Opening Stock',
          labelWidth: labelWidth,
          child: ItemTextBox(
            controller: openingStockController,
            readOnly: readOnly,
            width: 96,
            textAlign: TextAlign.right,
            inputFormatters: [moneyFmt],
          ),
        ),
        const SizedBox(height: AppSizes.spaceSm),
        ItemFieldRow(
          label: 'Closing Stock',
          labelWidth: labelWidth,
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
          labelWidth: labelWidth,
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
          labelWidth: labelWidth,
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
          label: 'Next To Reorder Lvl.',
          labelWidth: labelWidth,
          child: ItemTextBox(
            controller: nextReorderLevelController,
            readOnly: readOnly,
            width: 96,
            textAlign: TextAlign.right,
            inputFormatters: [moneyFmt],
          ),
        ),
      ],
    );

    final timingColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TimeRangeField(
          title: 'Morning Time',
          fromController: morningTimeFromController,
          toController: morningTimeToController,
          readOnly: readOnly,
          defaultFrom: const TimeOfDay(hour: 9, minute: 0),
          defaultTo: const TimeOfDay(hour: 12, minute: 0),
        ),
        const SizedBox(height: AppSizes.spaceMd),
        _TimeRangeField(
          title: 'Evening Time',
          fromController: eveningTimeFromController,
          toController: eveningTimeToController,
          readOnly: readOnly,
          defaultFrom: const TimeOfDay(hour: 17, minute: 0),
          defaultTo: const TimeOfDay(hour: 21, minute: 0),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 430) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: labelWidth + AppSizes.spaceMd + 96,
                child: stockColumn,
              ),
              const SizedBox(width: AppSizes.spaceLg),
              Expanded(child: timingColumn),
            ],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            stockColumn,
            const SizedBox(height: AppSizes.spaceMd),
            timingColumn,
          ],
        );
      },
    );
  }
}

class _TimeRangeField extends StatefulWidget {
  const _TimeRangeField({
    required this.title,
    required this.fromController,
    required this.toController,
    required this.readOnly,
    required this.defaultFrom,
    required this.defaultTo,
  });

  final String title;
  final TextEditingController fromController;
  final TextEditingController toController;
  final bool readOnly;
  final TimeOfDay defaultFrom;
  final TimeOfDay defaultTo;

  @override
  State<_TimeRangeField> createState() => _TimeRangeFieldState();
}

class _TimeRangeFieldState extends State<_TimeRangeField> {
  TimeOfDay _parseOrFallback(String raw, TimeOfDay fallback) {
    final trimmed = raw.trim().toUpperCase();
    final match =
        RegExp(r'^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?$').firstMatch(trimmed);
    if (match != null) {
      var h = int.tryParse(match.group(1) ?? '');
      final m = int.tryParse(match.group(2) ?? '');
      final period = match.group(3);
      if (h != null && m != null && m >= 0 && m < 60) {
        if (period == 'AM') {
          if (h == 12) h = 0;
          if (h >= 0 && h < 12) return TimeOfDay(hour: h, minute: m);
        } else if (period == 'PM') {
          if (h >= 1 && h < 12) h += 12;
          if (h >= 12 && h < 24) return TimeOfDay(hour: h, minute: m);
        } else if (h >= 0 && h < 24) {
          return TimeOfDay(hour: h, minute: m);
        }
      }
    }
    return fallback;
  }

  String _formatTime(TimeOfDay time) {
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    final h12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final h = h12.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m $period';
  }

  Future<void> _pickTime(
    TextEditingController controller,
    TimeOfDay fallback,
  ) async {
    if (widget.readOnly) return;
    final initial = _parseOrFallback(controller.text, fallback);
    final result = await showDialog<Object>(
      context: context,
      builder: (_) => _EnterTimeDialog(initialTime: initial),
    );
    if (!mounted || result == null) return;

    TimeOfDay? picked;
    if (result is _SwitchToDialPicker) {
      picked = await showTimePicker(
        context: context,
        initialTime: result.currentTime,
        initialEntryMode: TimePickerEntryMode.dial,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
          child: child ?? const SizedBox.shrink(),
        ),
      );
    } else if (result is TimeOfDay) {
      picked = result;
    }

    if (picked != null && mounted) {
      setState(() => controller.text = _formatTime(picked!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodySmall?.copyWith(
            color: posColors.cardContent,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSizes.spaceXs),
        Wrap(
          spacing: AppSizes.spaceXs,
          runSpacing: AppSizes.spaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _TimeBox(
              controller: widget.fromController,
              hint: 'From',
              readOnly: widget.readOnly,
              onTap: () => _pickTime(
                widget.fromController,
                widget.defaultFrom,
              ),
            ),
            Text(
              'to',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            _TimeBox(
              controller: widget.toController,
              hint: 'To',
              readOnly: widget.readOnly,
              onTap: () => _pickTime(
                widget.toController,
                widget.defaultTo,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox({
    required this.controller,
    required this.hint,
    required this.readOnly,
    required this.onTap,
  });

  final TextEditingController controller;
  final String hint;
  final bool readOnly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final borderRadius = BorderRadius.circular(AppSizes.masterFieldRadius);

    return Material(
      color: readOnly
          ? posColors.fieldReadOnlyBackground
          : posColors.fieldBackground,
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius,
        side: BorderSide(
          color: readOnly ? posColors.fieldBorder : posColors.accent,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: readOnly ? null : onTap,
        borderRadius: borderRadius,
        hoverColor: posColors.cardHoverBackground,
        child: Container(
          width: 86,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
          alignment: Alignment.center,
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) {
              final hasValue = value.text.trim().isNotEmpty;
              return Text(
                hasValue ? value.text.trim() : hint,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: hasValue
                      ? colorScheme.onSurface
                      : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Internal sentinel returned when the user taps the clock icon in [_EnterTimeDialog].
class _SwitchToDialPicker {
  const _SwitchToDialPicker(this.currentTime);

  final TimeOfDay currentTime;
}

/// Custom themed `Enter time` dialog with guaranteed `Hour`, `Minute`, and `AM`/`PM` controls
/// across both Web and Desktop, plus a clock icon button to switch to the dial picker.
class _EnterTimeDialog extends StatefulWidget {
  const _EnterTimeDialog({required this.initialTime});

  final TimeOfDay initialTime;

  @override
  State<_EnterTimeDialog> createState() => _EnterTimeDialogState();
}

class _EnterTimeDialogState extends State<_EnterTimeDialog> {
  late final TextEditingController _hourController;
  late final TextEditingController _minuteController;
  late DayPeriod _period;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final h12 = widget.initialTime.hourOfPeriod == 0
        ? 12
        : widget.initialTime.hourOfPeriod;
    _hourController =
        TextEditingController(text: h12.toString().padLeft(2, '0'));
    _minuteController = TextEditingController(
      text: widget.initialTime.minute.toString().padLeft(2, '0'),
    );
    _period = widget.initialTime.period;
  }

  @override
  void dispose() {
    _hourController.dispose();
    _minuteController.dispose();
    super.dispose();
  }

  TimeOfDay _currentOrInitial() {
    final hour = int.tryParse(_hourController.text.trim());
    final minute = int.tryParse(_minuteController.text.trim());
    if (hour == null ||
        hour < 1 ||
        hour > 12 ||
        minute == null ||
        minute < 0 ||
        minute > 59) {
      return widget.initialTime;
    }
    var hour24 = hour % 12;
    if (_period == DayPeriod.pm) {
      hour24 += 12;
    }
    return TimeOfDay(hour: hour24, minute: minute);
  }

  void _openDialPicker() {
    Navigator.of(context).pop(_SwitchToDialPicker(_currentOrInitial()));
  }

  void _submit() {
    final hour = int.tryParse(_hourController.text.trim());
    final minute = int.tryParse(_minuteController.text.trim());
    if (hour == null ||
        hour < 1 ||
        hour > 12 ||
        minute == null ||
        minute < 0 ||
        minute > 59) {
      setState(() => _errorText = 'Enter hour (1-12) and minute (00-59)');
      return;
    }

    var hour24 = hour % 12;
    if (_period == DayPeriod.pm) {
      hour24 += 12;
    }
    Navigator.of(context).pop(TimeOfDay(hour: hour24, minute: minute));
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.masterCardRadius * 1.5),
        side: BorderSide(color: posColors.cardBorder),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spaceXl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Enter time',
                style: textTheme.labelLarge?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSizes.spaceLg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _TimeNumberInput(
                      controller: _hourController,
                      caption: 'Hour',
                      autofocus: true,
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceSm,
                      vertical: 14,
                    ),
                    child: Text(
                      ':',
                      style: textTheme.displaySmall?.copyWith(
                        color: posColors.cardContent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _TimeNumberInput(
                      controller: _minuteController,
                      caption: 'Minute',
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceMd),
                  _PeriodToggle(
                    period: _period,
                    onChanged: (next) => setState(() => _period = next),
                  ),
                ],
              ),
              if (_errorText != null) ...[
                const SizedBox(height: AppSizes.spaceSm),
                Text(
                  _errorText!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: AppSizes.spaceXl),
              Row(
                children: [
                  IconButton(
                    tooltip: 'Switch to clock picker',
                    onPressed: _openDialPicker,
                    icon: Icon(
                      Icons.schedule_outlined,
                      color: posColors.cardContent,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: AppSizes.spaceSm),
                  FilledButton(
                    onPressed: _submit,
                    child: const Text('OK'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimeNumberInput extends StatelessWidget {
  const _TimeNumberInput({
    required this.controller,
    required this.caption,
    required this.onSubmitted,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String caption;
  final ValueChanged<String> onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 76,
          child: TextField(
            controller: controller,
            autofocus: autofocus,
            textAlign: TextAlign.center,
            textAlignVertical: TextAlignVertical.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            onSubmitted: onSubmitted,
            style: textTheme.displaySmall?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w600,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: posColors.softBlueBar.withValues(alpha: 0.55),
              contentPadding: EdgeInsets.zero,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                borderSide: BorderSide(color: posColors.fieldBorder),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                borderSide: BorderSide(color: posColors.accent, width: 2),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSizes.spaceXs),
        Text(
          caption,
          style: textTheme.bodySmall?.copyWith(
            color: posColors.cardContent,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({
    required this.period,
    required this.onChanged,
  });

  final DayPeriod period;
  final ValueChanged<DayPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;

    return Container(
      width: 58,
      height: 76,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radiusCard),
        border: Border.all(color: posColors.fieldBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Expanded(
            child: _PeriodOption(
              label: 'AM',
              selected: period == DayPeriod.am,
              onTap: () => onChanged(DayPeriod.am),
            ),
          ),
          Divider(height: 1, color: posColors.fieldBorder),
          Expanded(
            child: _PeriodOption(
              label: 'PM',
              selected: period == DayPeriod.pm,
              onTap: () => onChanged(DayPeriod.pm),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodOption extends StatelessWidget {
  const _PeriodOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: selected ? posColors.accent : posColors.fieldBackground,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              color: selected ? posColors.onHeader : posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
