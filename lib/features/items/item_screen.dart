import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/master/app_data_table.dart';
import '../../core/widgets/master/lookup_panel.dart';
import '../../core/widgets/master/master_action_button.dart';
import '../../core/widgets/master/master_scaffold.dart';
import '../../core/widgets/master/record_navigator.dart';
import '../../data/dummy/item_dummy.dart';
import '../../data/models/pos_item.dart';
import 'providers/item_provider.dart';
import 'widgets/item_form.dart';

/// Item Master CRUD screen reusing `MasterScaffold` inside `PosShell` `ShellRoute`.
/// Supports 500+ items with debounced lookup search and responsive desktop/tablet/mobile layouts.
class ItemScreen extends ConsumerStatefulWidget {
  const ItemScreen({super.key});

  @override
  ConsumerState<ItemScreen> createState() => _ItemScreenState();
}

class _ItemScreenState extends ConsumerState<ItemScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _saleUnitFactorController =
      TextEditingController();
  final TextEditingController _purchaseUnitFactorController =
      TextEditingController();
  final TextEditingController _saleRateController = TextEditingController();
  final TextEditingController _mrpController = TextEditingController();
  final TextEditingController _happyHourRateController =
      TextEditingController();
  final TextEditingController _purchaseRateController = TextEditingController();
  final TextEditingController _openingStockController = TextEditingController();
  final TextEditingController _morningTimeFromController =
      TextEditingController();
  final TextEditingController _morningTimeToController =
      TextEditingController();
  final TextEditingController _eveningTimeFromController =
      TextEditingController();
  final TextEditingController _eveningTimeToController =
      TextEditingController();
  final TextEditingController _closingStockController = TextEditingController();
  final TextEditingController _leastQtyController = TextEditingController();
  final TextEditingController _reorderLevelController = TextEditingController();
  final TextEditingController _nextReorderLevelController =
      TextEditingController();
  final TextEditingController _onlineRateController = TextEditingController();
  final TextEditingController _hsnController = TextEditingController();
  final TextEditingController _parentItemController = TextEditingController();
  final TextEditingController _displayLocationController =
      TextEditingController();
  final TextEditingController _validityDaysController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _prepMinutesController = TextEditingController();
  final TextEditingController _salesmanShareController =
      TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final TextEditingController _ingredientController = TextEditingController();
  final TextEditingController _localNameController = TextEditingController();
  final TextEditingController _pictureController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  Timer? _searchDebounce;
  String _department = itemDepartmentsDummy.first;
  String _menuName = itemMenusDummy.first;
  String _saleUnit = itemUnitsDummy.first;
  String _purchaseUnit = itemUnitsDummy.first;
  int _gstPercent = 5;
  String _taxType = itemTaxTypesDummy.first;
  bool _displayOnScreen = true;
  int _colorValue = 0xFFFFFFFF;
  bool _isInventoryItem = false;
  bool _printInCoupon = true;
  String _productionBranch = itemBranchesDummy.first;
  String _itemType = itemTypesDummy.first;
  bool _departmentStock = false;
  bool _expiryApplied = true;
  String _inventoryType = itemInventoryTypesDummy.first;
  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'ITEM NAME', flex: 3),
    AppDataColumn(label: 'CODE', width: 78),
    AppDataColumn(label: 'RATE', width: 84, alignment: Alignment.centerRight),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(itemLookupOpenProvider.notifier).setOpen(width >= 1180);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _idController.dispose();
    _nameController.dispose();
    _saleUnitFactorController.dispose();
    _purchaseUnitFactorController.dispose();
    _saleRateController.dispose();
    _mrpController.dispose();
    _happyHourRateController.dispose();
    _purchaseRateController.dispose();
    _openingStockController.dispose();
    _morningTimeFromController.dispose();
    _morningTimeToController.dispose();
    _eveningTimeFromController.dispose();
    _eveningTimeToController.dispose();
    _closingStockController.dispose();
    _leastQtyController.dispose();
    _reorderLevelController.dispose();
    _nextReorderLevelController.dispose();
    _onlineRateController.dispose();
    _hsnController.dispose();
    _parentItemController.dispose();
    _displayLocationController.dispose();
    _validityDaysController.dispose();
    _weightController.dispose();
    _prepMinutesController.dispose();
    _salesmanShareController.dispose();
    _remarkController.dispose();
    _ingredientController.dispose();
    _localNameController.dispose();
    _pictureController.dispose();
    _searchController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 200), () {
      if (mounted) {
        ref.read(itemSearchQueryProvider.notifier).update(query);
      }
    });
  }

  void _populateFromRecord(PosItem? record) {
    if (record == null) {
      _clearFields();
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _department = record.department;
    _menuName = record.menuName;
    _saleUnit = record.saleUnit;
    _saleUnitFactorController.text = record.saleUnitFactor;
    _purchaseUnit = record.purchaseUnit;
    _purchaseUnitFactorController.text = record.purchaseUnitFactor;
    _saleRateController.text = Money.toInputString(record.saleRatePaise);
    _mrpController.text = Money.toInputString(record.mrpPaise);
    _happyHourRateController.text = record.happyHourRatePaise == 0
        ? ''
        : Money.toInputString(record.happyHourRatePaise);
    _purchaseRateController.text =
        Money.toInputString(record.purchaseRatePaise);
    _openingStockController.text = record.openingStock;
    _morningTimeFromController.text = record.morningTimeFrom;
    _morningTimeToController.text = record.morningTimeTo;
    _eveningTimeFromController.text = record.eveningTimeFrom;
    _eveningTimeToController.text = record.eveningTimeTo;
    _closingStockController.text = record.closingStock;
    _leastQtyController.text = record.leastQuantity;
    _reorderLevelController.text = record.reorderLevel;
    _nextReorderLevelController.text = record.nextReorderLevel;
    _gstPercent = record.gstPercent;
    _taxType = record.taxType;
    _onlineRateController.text = Money.toInputString(record.onlineRatePaise);
    _displayOnScreen = record.displayOnScreen;
    _colorValue = record.colorValue;
    _isInventoryItem = record.isInventoryItem;
    _printInCoupon = record.printInCoupon;
    _productionBranch = record.productionBranch;
    _hsnController.text = record.hsnCode;
    _parentItemController.text = record.parentItemCode;
    _displayLocationController.text = record.displayLocation.toString();
    _validityDaysController.text = record.validityDays.toString();
    _weightController.text = record.weight;
    _itemType = record.itemType;
    _departmentStock = record.departmentStock;
    _expiryApplied = record.expiryApplied;
    _inventoryType = record.inventoryType;
    _prepMinutesController.text = record.prepMinutes;
    _salesmanShareController.text = record.salesmanSharePercent.toString();
    _remarkController.text = record.remark;
    _ingredientController.text = record.ingredient;
    _localNameController.text = record.localName;
    _pictureController.text = record.picturePath;
    _loadedRecordId = record.id;
  }

  void _clearFields() {
    _idController.clear();
    _nameController.clear();
    _department = itemDepartmentsDummy.first;
    _menuName = itemMenusDummy.first;
    _saleUnit = itemUnitsDummy.first;
    _saleUnitFactorController.text = '1';
    _purchaseUnit = itemUnitsDummy.first;
    _purchaseUnitFactorController.text = '1';
    _saleRateController.text = '0';
    _mrpController.text = '0';
    _happyHourRateController.clear();
    _purchaseRateController.text = '0';
    _openingStockController.text = '0';
    _morningTimeFromController.clear();
    _morningTimeToController.clear();
    _eveningTimeFromController.clear();
    _eveningTimeToController.clear();
    _closingStockController.text = '0';
    _leastQtyController.text = '1';
    _reorderLevelController.text = '0';
    _nextReorderLevelController.text = '0';
    _gstPercent = 5;
    _taxType = itemTaxTypesDummy.first;
    _onlineRateController.text = '0';
    _displayOnScreen = true;
    _colorValue = 0xFFFFFFFF;
    _isInventoryItem = false;
    _printInCoupon = true;
    _productionBranch = itemBranchesDummy.first;
    _hsnController.clear();
    _parentItemController.clear();
    _displayLocationController.text = '0';
    _validityDaysController.text = '0';
    _weightController.clear();
    _itemType = itemTypesDummy.first;
    _departmentStock = false;
    _expiryApplied = true;
    _inventoryType = itemInventoryTypesDummy.first;
    _prepMinutesController.clear();
    _salesmanShareController.text = '0';
    _remarkController.clear();
    _ingredientController.clear();
    _localNameController.clear();
    _pictureController.clear();
    _nameError = null;
    _loadedRecordId = null;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _onAdd() {
    if (ref.read(itemModeProvider) != ItemFormMode.view) return;
    ref.read(itemModeProvider.notifier).setMode(ItemFormMode.add);
    setState(_clearFields);
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<PosItem> records) {
    if (ref.read(itemModeProvider) != ItemFormMode.view || records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedItemProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(itemModeProvider.notifier).setMode(ItemFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(itemModeProvider);
    if (mode == ItemFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'ITEM NAME is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final record = PosItem(
      id: _idController.text.trim(),
      name: name,
      department: _department,
      menuName: _menuName,
      saleUnit: _saleUnit,
      saleUnitFactor: _saleUnitFactorController.text.trim(),
      purchaseUnit: _purchaseUnit,
      purchaseUnitFactor: _purchaseUnitFactorController.text.trim(),
      saleRatePaise: Money.parseRupeesToPaise(_saleRateController.text) ?? 0,
      mrpPaise: Money.parseRupeesToPaise(_mrpController.text) ?? 0,
      happyHourRatePaise:
          Money.parseRupeesToPaise(_happyHourRateController.text) ?? 0,
      purchaseRatePaise:
          Money.parseRupeesToPaise(_purchaseRateController.text) ?? 0,
      openingStock: _openingStockController.text.trim(),
      morningTimeFrom: _morningTimeFromController.text.trim(),
      morningTimeTo: _morningTimeToController.text.trim(),
      eveningTimeFrom: _eveningTimeFromController.text.trim(),
      eveningTimeTo: _eveningTimeToController.text.trim(),
      closingStock: _closingStockController.text.trim(),
      leastQuantity: _leastQtyController.text.trim(),
      reorderLevel: _reorderLevelController.text.trim(),
      nextReorderLevel: _nextReorderLevelController.text.trim(),
      gstPercent: _gstPercent,
      taxType: _taxType,
      onlineRatePaise:
          Money.parseRupeesToPaise(_onlineRateController.text) ?? 0,
      displayOnScreen: _displayOnScreen,
      colorValue: _colorValue,
      isInventoryItem: _isInventoryItem,
      printInCoupon: _printInCoupon,
      productionBranch: _productionBranch,
      hsnCode: _hsnController.text.trim(),
      parentItemCode: _parentItemController.text.trim(),
      displayLocation:
          int.tryParse(_displayLocationController.text.trim()) ?? 0,
      validityDays: int.tryParse(_validityDaysController.text.trim()) ?? 0,
      weight: _weightController.text.trim(),
      itemType: _itemType,
      departmentStock: _departmentStock,
      expiryApplied: _expiryApplied,
      inventoryType: _inventoryType,
      prepMinutes: _prepMinutesController.text.trim(),
      salesmanSharePercent:
          int.tryParse(_salesmanShareController.text.trim()) ?? 0,
      remark: _remarkController.text.trim(),
      ingredient: _ingredientController.text.trim(),
      localName: _localNameController.text.trim(),
      picturePath: _pictureController.text.trim(),
    );

    final isNew = mode == ItemFormMode.add;
    final saved = await ref
        .read(itemListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedItemIdProvider.notifier).select(saved.id);
    ref.read(itemModeProvider.notifier).setMode(ItemFormMode.view);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Item added.' : 'Item updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(itemModeProvider) != ItemFormMode.view) return;
    final selected = ref.read(selectedItemProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Item',
      message: 'Delete "${selected.name}" (${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(itemListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(itemListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedItemIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Item deleted.');
  }

  void _onCancel() {
    if (ref.read(itemModeProvider) == ItemFormMode.view) return;
    ref.read(itemModeProvider.notifier).setMode(ItemFormMode.view);
    final selected = ref.read(selectedItemProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(itemLookupOpenProvider)) {
      ref.read(itemLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(PosItem record) {
    if (ref.read(itemModeProvider) != ItemFormMode.view) return;
    ref.read(selectedItemIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final recordsAsync = ref.watch(itemListProvider);
    final filteredRecords = ref.watch(filteredItemListProvider);
    final mode = ref.watch(itemModeProvider);
    final isLookupOpen = ref.watch(itemLookupOpenProvider);
    final selected = ref.watch(selectedItemProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading items...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load item records.',
        onRetry: () => ref.invalidate(itemListProvider),
      ),
      data: (records) {
        final isViewMode = mode == ItemFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(itemModeProvider) == ItemFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((e) => e.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No items yet',
                subtitle: 'Press Add [F5] to create the first item record.',
                icon: Icons.inventory_2_outlined,
              )
            : ItemForm(
                idController: _idController,
                nameController: _nameController,
                saleUnitFactorController: _saleUnitFactorController,
                purchaseUnitFactorController: _purchaseUnitFactorController,
                saleRateController: _saleRateController,
                mrpController: _mrpController,
                happyHourRateController: _happyHourRateController,
                purchaseRateController: _purchaseRateController,
                openingStockController: _openingStockController,
                morningTimeFromController: _morningTimeFromController,
                morningTimeToController: _morningTimeToController,
                eveningTimeFromController: _eveningTimeFromController,
                eveningTimeToController: _eveningTimeToController,
                closingStockController: _closingStockController,
                leastQtyController: _leastQtyController,
                reorderLevelController: _reorderLevelController,
                nextReorderLevelController: _nextReorderLevelController,
                onlineRateController: _onlineRateController,
                hsnController: _hsnController,
                parentItemController: _parentItemController,
                displayLocationController: _displayLocationController,
                validityDaysController: _validityDaysController,
                weightController: _weightController,
                prepMinutesController: _prepMinutesController,
                salesmanShareController: _salesmanShareController,
                remarkController: _remarkController,
                ingredientController: _ingredientController,
                localNameController: _localNameController,
                pictureController: _pictureController,
                department: _department,
                menuName: _menuName,
                saleUnit: _saleUnit,
                purchaseUnit: _purchaseUnit,
                gstPercent: _gstPercent,
                taxType: _taxType,
                displayOnScreen: _displayOnScreen,
                colorValue: _colorValue,
                isInventoryItem: _isInventoryItem,
                printInCoupon: _printInCoupon,
                productionBranch: _productionBranch,
                itemType: _itemType,
                departmentStock: _departmentStock,
                expiryApplied: _expiryApplied,
                inventoryType: _inventoryType,
                readOnly: isViewMode,
                idReadOnly: mode != ItemFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookup: () =>
                    ref.read(itemLookupOpenProvider.notifier).toggle(),
                onNameChanged: (_) {
                  if (_nameError != null) {
                    setState(() => _nameError = null);
                  } else {
                    setState(() {});
                  }
                },
                onDepartmentChanged: (v) => setState(() => _department = v),
                onMenuChanged: (v) => setState(() => _menuName = v),
                onSaleUnitChanged: (v) => setState(() => _saleUnit = v),
                onPurchaseUnitChanged: (v) => setState(() => _purchaseUnit = v),
                onGstChanged: (v) => setState(() => _gstPercent = v),
                onTaxTypeChanged: (v) => setState(() => _taxType = v),
                onDisplayOnScreenChanged: (v) =>
                    setState(() => _displayOnScreen = v),
                onColorChanged: (v) => setState(() => _colorValue = v),
                onInventoryItemChanged: (v) =>
                    setState(() => _isInventoryItem = v),
                onPrintInCouponChanged: (v) =>
                    setState(() => _printInCoupon = v),
                onProductionBranchChanged: (v) =>
                    setState(() => _productionBranch = v),
                onItemTypeChanged: (v) => setState(() => _itemType = v),
                onDepartmentStockChanged: (v) =>
                    setState(() => _departmentStock = v),
                onExpiryAppliedChanged: (v) =>
                    setState(() => _expiryApplied = v),
                onInventoryTypeChanged: (v) =>
                    setState(() => _inventoryType = v),
                onSelectFile: () {
                  setState(() => _pictureController.text = 'item_photo.png');
                  _showMessage('Demo file selected: item_photo.png');
                },
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(itemLookupOpenProvider.notifier).toggle(),
            MasterShortcuts.add: _onAdd,
            MasterShortcuts.edit: () => _onEdit(records),
            MasterShortcuts.save: _onSave,
            MasterShortcuts.delete: _onDelete,
            MasterShortcuts.cancel: _onCancel,
            MasterShortcuts.exit: _onExit,
          },
          child: Focus(
            autofocus: true,
            child: MasterScaffold(
              titleIcon: Icons.inventory_2_rounded,
              title: 'Item Master',
              subtitle: 'Manage Items',
              formScrollable: false,
              formBody: formBody,
              actions: [
                MasterActionButton(
                  icon: Icons.add_circle_rounded,
                  label: 'Add',
                  shortcut: 'F5',
                  variant: MasterActionVariant.add,
                  onPressed: isViewMode ? _onAdd : null,
                ),
                MasterActionButton(
                  icon: Icons.edit_rounded,
                  label: 'Edit',
                  shortcut: 'F6',
                  variant: MasterActionVariant.edit,
                  onPressed: isViewMode && records.isNotEmpty
                      ? () => _onEdit(records)
                      : null,
                ),
                MasterActionButton(
                  icon: Icons.save_rounded,
                  label: 'Save',
                  shortcut: 'F12',
                  variant: MasterActionVariant.save,
                  onPressed: isEditing ? _onSave : null,
                ),
                MasterActionButton(
                  icon: Icons.remove_circle_rounded,
                  label: 'Delete',
                  shortcut: 'F7',
                  variant: MasterActionVariant.delete,
                  onPressed: isViewMode && selected != null ? _onDelete : null,
                ),
                MasterActionButton(
                  icon: Icons.close_rounded,
                  label: 'Cancel',
                  shortcut: 'F8',
                  variant: MasterActionVariant.cancel,
                  onPressed: isEditing ? _onCancel : null,
                ),
              ],
              navigator: RecordNavigator(
                enabled: isViewMode && records.isNotEmpty,
                onFirst: currentIndex > 0
                    ? () => _onSelectRecord(records.first)
                    : null,
                onPrev: currentIndex > 0
                    ? () => _onSelectRecord(records[currentIndex - 1])
                    : null,
                onNext: currentIndex >= 0 && currentIndex < records.length - 1
                    ? () => _onSelectRecord(records[currentIndex + 1])
                    : null,
                onLast: currentIndex >= 0 && currentIndex < records.length - 1
                    ? () => _onSelectRecord(records.last)
                    : null,
              ),
              exitButton: MasterActionButton(
                icon: Icons.exit_to_app_rounded,
                label: 'Exit',
                shortcut: 'ESC',
                variant: MasterActionVariant.exit,
                compactHorizontal: true,
                onPressed: _onExit,
              ),
              isLookupOpen: isLookupOpen,
              onDismissLookup: () =>
                  ref.read(itemLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSizes.spaceSm),
                    decoration: BoxDecoration(
                      color: posColors.softBlueBar,
                      borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                      border: Border.all(color: posColors.cardBorder),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: _onSearchChanged,
                      decoration: InputDecoration(
                        isDense: true,
                        hintText: 'Search name, code, HSN...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 18),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                icon: const Icon(Icons.close_rounded, size: 16),
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                      .read(itemSearchQueryProvider.notifier)
                                      .clear();
                                  setState(() {});
                                },
                              ),
                        filled: true,
                        fillColor: posColors.fieldBackground,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.masterFieldRadius,
                          ),
                          borderSide: BorderSide(color: posColors.fieldBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(
                            AppSizes.masterFieldRadius,
                          ),
                          borderSide: BorderSide(color: posColors.fieldBorder),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  Expanded(
                    child: LookupPanel(
                      title: 'LOOK-UP (${filteredRecords.length})',
                      enableSearch: false,
                      columns: _lookupColumns,
                      rows: [
                        for (final item in filteredRecords)
                          AppDataRow(
                            id: item.id,
                            cells: [
                              item.name,
                              item.id,
                              Money.format(item.saleRatePaise),
                            ],
                          ),
                      ],
                      selectedId: selected?.id,
                      onSelect: (id) {
                        final match = filteredRecords.firstWhere(
                          (item) => item.id == id,
                          orElse: () => records.first,
                        );
                        _onSelectRecord(match);
                      },
                      onConfirm: (_) {
                        if (MediaQuery.sizeOf(context).width <
                            AppSizes.masterLookupDockBreakpoint) {
                          ref
                              .read(itemLookupOpenProvider.notifier)
                              .setOpen(false);
                        }
                      },
                      onClose: () => ref
                          .read(itemLookupOpenProvider.notifier)
                          .setOpen(false),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
