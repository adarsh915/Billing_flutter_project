import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/item_help_dialog.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/master/app_data_table.dart';
import '../../core/widgets/master/lookup_panel.dart';
import '../../core/widgets/master/master_action_button.dart';
import '../../core/widgets/master/master_scaffold.dart';
import '../../core/widgets/master/record_navigator.dart';
import '../../data/models/discount.dart';
import '../../data/models/pos_item.dart';
import 'providers/discount_provider.dart';
import 'widgets/discount_form.dart';

/// Discount Master CRUD screen reusing `MasterScaffold`, `LookupPanel`, and `ItemHelpDialog`.
class DiscountScreen extends ConsumerStatefulWidget {
  const DiscountScreen({super.key});

  @override
  ConsumerState<DiscountScreen> createState() => _DiscountScreenState();
}

class _DiscountScreenState extends ConsumerState<DiscountScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _billAmountController = TextEditingController();
  final TextEditingController _billDiscountController = TextEditingController();
  final TextEditingController _itemCodeController = TextEditingController();
  final TextEditingController _itemNameController = TextEditingController();
  final TextEditingController _buyQtyController = TextEditingController();
  final TextEditingController _onRateController = TextEditingController();
  final TextEditingController _buyDiscPercentController =
      TextEditingController();
  final TextEditingController _discRsController = TextEditingController();
  final TextEditingController _discountedItemCodeController =
      TextEditingController();
  final TextEditingController _discountedItemNameController =
      TextEditingController();
  final TextEditingController _getQtyController = TextEditingController();
  final TextEditingController _getDiscountPercentController =
      TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  bool _isActive = true;
  DateTime _activeFrom = _todayUtc();
  DateTime _activeTo = _todayUtc();
  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'DISCOUNT', flex: 3),
    AppDataColumn(label: 'CODE', width: 64),
    AppDataColumn(label: 'ACTIVE', width: 64, alignment: Alignment.center),
  ];

  static DateTime _todayUtc() {
    final now = DateTime.now().toUtc();
    return DateTime.utc(now.year, now.month, now.day);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      if (MediaQuery.sizeOf(context).width >=
          AppSizes.masterLookupDockBreakpoint) {
        ref.read(discountLookupOpenProvider.notifier).open();
      }
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _billAmountController.dispose();
    _billDiscountController.dispose();
    _itemCodeController.dispose();
    _itemNameController.dispose();
    _buyQtyController.dispose();
    _onRateController.dispose();
    _buyDiscPercentController.dispose();
    _discRsController.dispose();
    _discountedItemCodeController.dispose();
    _discountedItemNameController.dispose();
    _getQtyController.dispose();
    _getDiscountPercentController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(DiscountRule? record) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _billAmountController.text = '0';
      _billDiscountController.text = '0';
      _itemCodeController.clear();
      _itemNameController.clear();
      _buyQtyController.text = '0';
      _onRateController.text = '0';
      _buyDiscPercentController.text = '0';
      _discRsController.text = '0';
      _discountedItemCodeController.clear();
      _discountedItemNameController.clear();
      _getQtyController.text = '0';
      _getDiscountPercentController.text = '0';
      _isActive = true;
      _activeFrom = _todayUtc();
      _activeTo = _todayUtc();
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _billAmountController.text = Money.toInputString(record.billAmountPaise);
    _billDiscountController.text = record.billDiscountPercent.toString();
    _itemCodeController.text = record.itemCode;
    _itemNameController.text = record.itemName;
    _buyQtyController.text = record.buyQty.toString();
    _onRateController.text = Money.toInputString(record.onRatePaise);
    _buyDiscPercentController.text = record.buyDiscPercent.toString();
    _discRsController.text = Money.toInputString(record.discAmountPaise);
    _discountedItemCodeController.text = record.discountedItemCode;
    _discountedItemNameController.text = record.discountedItemName;
    _getQtyController.text = record.getQty.toString();
    _getDiscountPercentController.text = record.getDiscountPercent.toString();
    _isActive = record.isActive;
    _activeFrom = record.activeFrom;
    _activeTo = record.activeTo;
    _loadedRecordId = record.id;
  }

  String _nextId(List<DiscountRule> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<DiscountRule> records) {
    _populateFromRecord(null);
    _idController.text = _nextId(records);
    _nameError = null;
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

  String _lookupItemName(List<PosItem> items, String code) {
    final trimmed = code.trim().toLowerCase();
    if (trimmed.isEmpty) return '';
    for (final item in items) {
      if (item.id.toLowerCase() == trimmed) return item.name;
    }
    return '';
  }

  Future<void> _openItemHelp(
    List<PosItem> items, {
    required bool isDiscountedItem,
  }) async {
    final codeController =
        isDiscountedItem ? _discountedItemCodeController : _itemCodeController;
    final nameController =
        isDiscountedItem ? _discountedItemNameController : _itemNameController;

    final chosen = await ItemHelpDialog.show(
      context,
      items: items,
      initialSelectedId:
          codeController.text.trim().isEmpty ? null : codeController.text.trim(),
      onPrint: (item) => _showMessage(
        'Queued item details print for ${item.name} (${item.id}).',
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      codeController.text = chosen.id;
      nameController.text = chosen.name;
      if (!isDiscountedItem) {
        _onRateController.text = Money.toInputString(chosen.saleRatePaise);
      }
    });
  }

  void _onAdd(List<DiscountRule> records) {
    if (ref.read(discountModeProvider) != DiscountFormMode.view) return;
    ref.read(discountModeProvider.notifier).setMode(DiscountFormMode.add);
    setState(() => _clearForNew(records));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<DiscountRule> records) {
    if (ref.read(discountModeProvider) != DiscountFormMode.view ||
        records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedDiscountProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(discountModeProvider.notifier).setMode(DiscountFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(discountModeProvider);
    if (mode == DiscountFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Discount Name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final rule = DiscountRule(
      id: _idController.text.trim(),
      name: name,
      billAmountPaise: Money.parseRupeesToPaise(_billAmountController.text) ?? 0,
      billDiscountPercent: int.tryParse(_billDiscountController.text.trim()) ?? 0,
      itemCode: _itemCodeController.text.trim(),
      itemName: _itemNameController.text.trim(),
      buyQty: int.tryParse(_buyQtyController.text.trim()) ?? 0,
      onRatePaise: Money.parseRupeesToPaise(_onRateController.text) ?? 0,
      buyDiscPercent: int.tryParse(_buyDiscPercentController.text.trim()) ?? 0,
      discAmountPaise: Money.parseRupeesToPaise(_discRsController.text) ?? 0,
      discountedItemCode: _discountedItemCodeController.text.trim(),
      discountedItemName: _discountedItemNameController.text.trim(),
      getQty: int.tryParse(_getQtyController.text.trim()) ?? 0,
      getDiscountPercent:
          int.tryParse(_getDiscountPercentController.text.trim()) ?? 0,
      isActive: _isActive,
      activeFrom: _activeFrom,
      activeTo: _activeTo,
    );

    final isNew = mode == DiscountFormMode.add;
    final saved = await ref
        .read(discountListProvider.notifier)
        .saveRecord(rule, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedDiscountIdProvider.notifier).select(saved.id);
    ref.read(discountModeProvider.notifier).setMode(DiscountFormMode.view);
    ref.read(discountLookupOpenProvider.notifier).open();
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Discount added.' : 'Discount updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(discountModeProvider) != DiscountFormMode.view) return;
    final selected = ref.read(selectedDiscountProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Discount',
      message: 'Delete "${selected.name}" (Code ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(discountListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(discountListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedDiscountIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Discount deleted.');
  }

  void _onCancel() {
    if (ref.read(discountModeProvider) == DiscountFormMode.view) return;
    ref.read(discountModeProvider.notifier).setMode(DiscountFormMode.view);
    final selected = ref.read(selectedDiscountProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(discountLookupOpenProvider)) {
      ref.read(discountLookupOpenProvider.notifier).close();
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(DiscountRule record) {
    if (ref.read(discountModeProvider) != DiscountFormMode.view) return;
    ref.read(selectedDiscountIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  void _closeLookupIfNarrow() {
    if (MediaQuery.sizeOf(context).width <
        AppSizes.masterLookupDockBreakpoint) {
      ref.read(discountLookupOpenProvider.notifier).close();
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(discountListProvider);
    final items = ref.watch(discountItemCatalogProvider).value ?? const [];
    final mode = ref.watch(discountModeProvider);
    final isLookupOpen = ref.watch(discountLookupOpenProvider);
    final selected = ref.watch(selectedDiscountProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading discounts...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load discount records.',
        onRetry: () => ref.invalidate(discountListProvider),
      ),
      data: (records) {
        final isViewMode = mode == DiscountFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(discountModeProvider) == DiscountFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((d) => d.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No discounts yet',
                subtitle: 'Press Add [F5] to create the first discount rule.',
                icon: Icons.discount_outlined,
              )
            : DiscountForm(
                idController: _idController,
                nameController: _nameController,
                billAmountController: _billAmountController,
                billDiscountController: _billDiscountController,
                itemCodeController: _itemCodeController,
                itemNameController: _itemNameController,
                buyQtyController: _buyQtyController,
                onRateController: _onRateController,
                buyDiscPercentController: _buyDiscPercentController,
                discRsController: _discRsController,
                discountedItemCodeController: _discountedItemCodeController,
                discountedItemNameController: _discountedItemNameController,
                getQtyController: _getQtyController,
                getDiscountPercentController: _getDiscountPercentController,
                isActive: _isActive,
                activeFrom: _activeFrom,
                activeTo: _activeTo,
                readOnly: isViewMode,
                idReadOnly: mode != DiscountFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookupDiscount: () =>
                    ref.read(discountLookupOpenProvider.notifier).toggle(),
                onLookupItem: () =>
                    _openItemHelp(items, isDiscountedItem: false),
                onLookupDiscountedItem: () =>
                    _openItemHelp(items, isDiscountedItem: true),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                onItemCodeChanged: (code) {
                  _itemNameController.text = _lookupItemName(items, code);
                },
                onDiscountedItemCodeChanged: (code) {
                  _discountedItemNameController.text =
                      _lookupItemName(items, code);
                },
                onActiveChanged: (value) => setState(() => _isActive = value),
                onActiveFromChanged: (date) =>
                    setState(() => _activeFrom = date),
                onActiveToChanged: (date) => setState(() => _activeTo = date),
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(discountLookupOpenProvider.notifier).toggle(),
            MasterShortcuts.add: () => _onAdd(records),
            MasterShortcuts.edit: () => _onEdit(records),
            MasterShortcuts.save: _onSave,
            MasterShortcuts.delete: _onDelete,
            MasterShortcuts.cancel: _onCancel,
            MasterShortcuts.exit: _onExit,
          },
          child: Focus(
            autofocus: true,
            child: MasterScaffold(
              titleIcon: Icons.discount_rounded,
              title: 'Discount Master',
              subtitle: 'Manage Discounts',
              formBody: formBody,
              actions: [
                MasterActionButton(
                  icon: Icons.add_circle_rounded,
                  label: 'Add',
                  shortcut: 'F5',
                  variant: MasterActionVariant.add,
                  onPressed: isViewMode ? () => _onAdd(records) : null,
                ),
                MasterActionButton(
                  icon: Icons.edit_rounded,
                  label: 'Edit',
                  shortcut: 'F6',
                  variant: MasterActionVariant.edit,
                  onPressed:
                      isViewMode && records.isNotEmpty ? () => _onEdit(records) : null,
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
                onFirst:
                    currentIndex > 0 ? () => _onSelectRecord(records.first) : null,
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
                  ref.read(discountLookupOpenProvider.notifier).close(),
              lookupPanel: LookupPanel(
                title: 'LOOK-UP',
                columns: _lookupColumns,
                rows: [
                  for (final rule in records)
                    AppDataRow(
                      id: rule.id,
                      cells: [rule.name, rule.id, rule.isActive ? 'Y' : 'N'],
                    ),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (d) => d.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) => _closeLookupIfNarrow(),
                onClose: () =>
                    ref.read(discountLookupOpenProvider.notifier).close(),
              ),
            ),
          ),
        );
      },
    );
  }
}
