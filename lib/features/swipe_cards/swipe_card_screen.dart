import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/master/app_data_table.dart';
import '../../core/widgets/master/lookup_panel.dart';
import '../../core/widgets/master/master_action_button.dart';
import '../../core/widgets/master/master_scaffold.dart';
import '../../core/widgets/master/record_navigator.dart';
import '../../data/dummy/swipe_card_dummy.dart';
import '../../data/models/swipe_card.dart';
import 'providers/swipe_card_provider.dart';
import 'widgets/swipe_card_form.dart';

/// Swipe Card Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class SwipeCardScreen extends ConsumerStatefulWidget {
  const SwipeCardScreen({super.key});

  @override
  ConsumerState<SwipeCardScreen> createState() => _SwipeCardScreenState();
}

class _SwipeCardScreenState extends ConsumerState<SwipeCardScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _cardNameController = TextEditingController();
  final TextEditingController _pointsAdjController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _address1Controller = TextEditingController();
  final TextEditingController _address2Controller = TextEditingController();
  final TextEditingController _bfFromController = TextEditingController();
  final TextEditingController _bfToController = TextEditingController();
  final TextEditingController _lunchFromController = TextEditingController();
  final TextEditingController _lunchToController = TextEditingController();
  final TextEditingController _dinnerFromController = TextEditingController();
  final TextEditingController _dinnerToController = TextEditingController();
  final TextEditingController _rangeFromController = TextEditingController();
  final TextEditingController _rangeToController = TextEditingController();
  final FocusNode _cardNameFocusNode = FocusNode();

  String _cardType = swipeCardTypeChoicesDummy.first;
  int _basePoints = 0;
  String? _cardNameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'CARD NAME', flex: 3),
    AppDataColumn(label: 'CARD NO', width: 84),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(swipeCardLookupOpenProvider.notifier).setOpen(
            width >= AppSizes.masterLookupDockBreakpoint,
          );
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _cardNameController.dispose();
    _pointsAdjController.dispose();
    _mobileController.dispose();
    _discountController.dispose();
    _customerNameController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _bfFromController.dispose();
    _bfToController.dispose();
    _lunchFromController.dispose();
    _lunchToController.dispose();
    _dinnerFromController.dispose();
    _dinnerToController.dispose();
    _rangeFromController.dispose();
    _rangeToController.dispose();
    _cardNameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(SwipeCard? record) {
    if (record == null) {
      _idController.clear();
      _cardNameController.clear();
      _cardType = swipeCardTypeChoicesDummy.first;
      _basePoints = 0;
      _pointsAdjController.clear();
      _mobileController.clear();
      _discountController.text = '0';
      _customerNameController.clear();
      _address1Controller.clear();
      _address2Controller.clear();
      _bfFromController.text = '0';
      _bfToController.text = '9.3';
      _lunchFromController.text = '12.3';
      _lunchToController.text = '14.3';
      _dinnerFromController.text = '20';
      _dinnerToController.text = '21.3';
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _cardNameController.text = record.cardName;
    _cardType = record.cardType;
    _basePoints = record.points;
    _pointsAdjController.clear();
    _mobileController.text = record.customerMobile;
    _discountController.text = record.discountPercent.toString();
    _customerNameController.text = record.customerName;
    _address1Controller.text = record.address1;
    _address2Controller.text = record.address2;
    _bfFromController.text = record.bfFrom;
    _bfToController.text = record.bfTo;
    _lunchFromController.text = record.lunchFrom;
    _lunchToController.text = record.lunchTo;
    _dinnerFromController.text = record.dinnerFrom;
    _dinnerToController.text = record.dinnerTo;
    _loadedRecordId = record.id;
  }

  String _nextPaddedCardNo(List<SwipeCard> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return (maxId + 1).toString().padLeft(5, '0');
  }

  void _clearForNew(List<SwipeCard> records) {
    _idController.text = _nextPaddedCardNo(records);
    _cardNameController.clear();
    _cardType = swipeCardTypeChoicesDummy.first;
    _basePoints = 0;
    _pointsAdjController.clear();
    _mobileController.clear();
    _discountController.text = '0';
    _customerNameController.clear();
    _address1Controller.clear();
    _address2Controller.clear();
    _bfFromController.text = '0';
    _bfToController.text = '9.3';
    _lunchFromController.text = '12.3';
    _lunchToController.text = '14.3';
    _dinnerFromController.text = '20';
    _dinnerToController.text = '21.3';
    _cardNameError = null;
    _loadedRecordId = null;
  }

  int _computedPoints() {
    final adj = int.tryParse(_pointsAdjController.text.trim()) ?? 0;
    return _basePoints + adj;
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

  void _onAdd(List<SwipeCard> records) {
    if (ref.read(swipeCardModeProvider) != SwipeCardFormMode.view) return;
    ref.read(swipeCardModeProvider.notifier).setMode(SwipeCardFormMode.add);
    setState(() => _clearForNew(records));
    _cardNameFocusNode.requestFocus();
  }

  void _onEdit(List<SwipeCard> records) {
    if (ref.read(swipeCardModeProvider) != SwipeCardFormMode.view ||
        records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedSwipeCardProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _cardNameError = null);
    ref.read(swipeCardModeProvider.notifier).setMode(SwipeCardFormMode.edit);
    _cardNameFocusNode.requestFocus();
  }

  SwipeCard _buildDraft(String name) {
    return SwipeCard(
      id: _idController.text.trim(),
      cardName: name,
      cardType: _cardType,
      points: _computedPoints(),
      customerMobile: _mobileController.text.trim(),
      customerName: _customerNameController.text.trim(),
      address1: _address1Controller.text.trim(),
      address2: _address2Controller.text.trim(),
      discountPercent: int.tryParse(_discountController.text.trim()) ?? 0,
      bfFrom: _bfFromController.text.trim(),
      bfTo: _bfToController.text.trim(),
      lunchFrom: _lunchFromController.text.trim(),
      lunchTo: _lunchToController.text.trim(),
      dinnerFrom: _dinnerFromController.text.trim(),
      dinnerTo: _dinnerToController.text.trim(),
    );
  }

  Future<void> _onSave() async {
    final mode = ref.read(swipeCardModeProvider);
    if (mode == SwipeCardFormMode.view) return;

    final name = _cardNameController.text.trim();
    if (name.isEmpty) {
      setState(() => _cardNameError = 'Card Name is required');
      _cardNameFocusNode.requestFocus();
      return;
    }

    final isNew = mode == SwipeCardFormMode.add;
    final saved = await ref
        .read(swipeCardListProvider.notifier)
        .saveRecord(_buildDraft(name), isNew: isNew);

    if (!mounted) return;
    ref.read(selectedSwipeCardIdProvider.notifier).select(saved.id);
    ref.read(swipeCardModeProvider.notifier).setMode(SwipeCardFormMode.view);
    setState(() {
      _cardNameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Swipe card added.' : 'Swipe card updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(swipeCardModeProvider) != SwipeCardFormMode.view) return;
    final selected = ref.read(selectedSwipeCardProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Swipe Card',
      message: 'Delete "${selected.cardName}" (Card ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(swipeCardListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(swipeCardListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedSwipeCardIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Swipe card deleted.');
  }

  void _onCancel() {
    if (ref.read(swipeCardModeProvider) == SwipeCardFormMode.view) return;
    ref.read(swipeCardModeProvider.notifier).setMode(SwipeCardFormMode.view);
    final selected = ref.read(selectedSwipeCardProvider);
    setState(() {
      _cardNameError = null;
      _populateFromRecord(selected);
    });
  }

  Future<void> _onGenerateRange() async {
    final fromNum = int.tryParse(_rangeFromController.text.trim());
    final toNum = int.tryParse(_rangeToController.text.trim());
    if (fromNum == null || toNum == null) {
      _showMessage('Enter valid Card No. From and To numbers.');
      return;
    }

    final template = _buildDraft(_cardNameController.text.trim());
    final count = await ref.read(swipeCardListProvider.notifier).generateRange(
          fromNumber: fromNum,
          toNumber: toNum,
          template: template,
        );
    if (!mounted) return;
    _rangeFromController.clear();
    _rangeToController.clear();
    _showMessage('Generated $count swipe card(s).');
  }

  void _onCustomerOk() {
    final customerName = _customerNameController.text.trim();
    if (customerName.isNotEmpty && _cardNameController.text.trim().isEmpty) {
      _cardNameController.text = customerName;
    }
    _showMessage('Customer details applied to card.');
  }

  void _onCustomerCancel() {
    setState(() {
      _mobileController.clear();
      _discountController.text = '0';
      _customerNameController.clear();
      _address1Controller.clear();
      _address2Controller.clear();
    });
    _showMessage('Customer entry cleared.');
  }

  void _onExit() {
    if (ref.read(swipeCardLookupOpenProvider)) {
      ref.read(swipeCardLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(SwipeCard record) {
    if (ref.read(swipeCardModeProvider) != SwipeCardFormMode.view) return;
    ref.read(selectedSwipeCardIdProvider.notifier).select(record.id);
    setState(() {
      _cardNameError = null;
      _populateFromRecord(record);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(swipeCardListProvider);
    final mode = ref.watch(swipeCardModeProvider);
    final isLookupOpen = ref.watch(swipeCardLookupOpenProvider);
    final selected = ref.watch(selectedSwipeCardProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading swipe cards...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load swipe card records.',
        onRetry: () => ref.invalidate(swipeCardListProvider),
      ),
      data: (records) {
        final isViewMode = mode == SwipeCardFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(swipeCardModeProvider) == SwipeCardFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((c) => c.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No swipe cards yet',
                subtitle: 'Press Add [F5] to create the first swipe card.',
                icon: Icons.credit_card_outlined,
              )
            : SwipeCardForm(
                idController: _idController,
                cardNameController: _cardNameController,
                cardType: _cardType,
                cardTypeOptions: swipeCardTypeChoicesDummy,
                pointsAdjController: _pointsAdjController,
                displayPoints: _computedPoints(),
                mobileController: _mobileController,
                discountController: _discountController,
                customerNameController: _customerNameController,
                address1Controller: _address1Controller,
                address2Controller: _address2Controller,
                bfFromController: _bfFromController,
                bfToController: _bfToController,
                lunchFromController: _lunchFromController,
                lunchToController: _lunchToController,
                dinnerFromController: _dinnerFromController,
                dinnerToController: _dinnerToController,
                rangeFromController: _rangeFromController,
                rangeToController: _rangeToController,
                readOnly: isViewMode,
                idReadOnly: mode != SwipeCardFormMode.add,
                cardNameError: _cardNameError,
                cardNameFocusNode: _cardNameFocusNode,
                onLookup: () =>
                    ref.read(swipeCardLookupOpenProvider.notifier).toggle(),
                onCardNameChanged: (_) {
                  if (_cardNameError != null) {
                    setState(() => _cardNameError = null);
                  }
                },
                onCardTypeChanged: (value) => setState(() => _cardType = value),
                onPointsAdjChanged: (_) => setState(() {}),
                onMobileLookup: () =>
                    ref.read(swipeCardLookupOpenProvider.notifier).setOpen(true),
                onCustomerOk: _onCustomerOk,
                onCustomerCancel: _onCustomerCancel,
                onGenerateRange: _onGenerateRange,
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(swipeCardLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.credit_card_rounded,
              title: 'Swipe Card Master',
              subtitle: 'Manage Your Cards',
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
                  ref.read(swipeCardLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final card in records)
                    AppDataRow(id: card.id, cells: [card.cardName, card.id]),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (c) => c.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) {
                  if (MediaQuery.sizeOf(context).width <
                      AppSizes.masterLookupDockBreakpoint) {
                    ref
                        .read(swipeCardLookupOpenProvider.notifier)
                        .setOpen(false);
                  }
                },
                onClose: () => ref
                    .read(swipeCardLookupOpenProvider.notifier)
                    .setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
