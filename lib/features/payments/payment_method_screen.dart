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
import '../../data/dummy/payment_method_dummy.dart';
import '../../data/models/payment_method.dart';
import 'providers/payment_method_provider.dart';
import 'widgets/payment_method_form.dart';

/// Payment Method Master CRUD screen reusing `MasterScaffold` inside `PosShell` `ShellRoute`.
class PaymentMethodScreen extends ConsumerStatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  ConsumerState<PaymentMethodScreen> createState() =>
      _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends ConsumerState<PaymentMethodScreen> {
  final TextEditingController _idController = TextEditingController();

  String _modeName = paymentModeChoicesDummy.first;
  bool _isAccepted = false;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'PAYMENT MODE', flex: 3),
    AppDataColumn(label: 'CODE', width: 64),
    AppDataColumn(label: 'ACC', width: 56, alignment: Alignment.center),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(paymentMethodLookupOpenProvider.notifier).setOpen(
            width >= AppSizes.masterLookupDockBreakpoint,
          );
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    super.dispose();
  }

  void _populateFromRecord(PaymentMethod? record) {
    if (record == null) {
      _idController.clear();
      _modeName = paymentModeChoicesDummy.first;
      _isAccepted = false;
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _modeName = record.modeName;
    _isAccepted = record.isAccepted;
    _loadedRecordId = record.id;
  }

  String _nextPaymentId(List<PaymentMethod> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<PaymentMethod> records) {
    _idController.text = _nextPaymentId(records);
    _modeName = paymentModeChoicesDummy.first;
    _isAccepted = false;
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

  void _onAdd(List<PaymentMethod> records) {
    if (ref.read(paymentMethodModeProvider) != PaymentMethodFormMode.view) {
      return;
    }
    ref
        .read(paymentMethodModeProvider.notifier)
        .setMode(PaymentMethodFormMode.add);
    setState(() => _clearForNew(records));
  }

  void _onEdit(List<PaymentMethod> records) {
    if (ref.read(paymentMethodModeProvider) != PaymentMethodFormMode.view ||
        records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedPaymentMethodProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    ref
        .read(paymentMethodModeProvider.notifier)
        .setMode(PaymentMethodFormMode.edit);
  }

  Future<void> _onSave() async {
    final mode = ref.read(paymentMethodModeProvider);
    if (mode == PaymentMethodFormMode.view) return;

    final record = PaymentMethod(
      id: _idController.text.trim(),
      modeName: _modeName,
      isAccepted: _isAccepted,
    );

    final isNew = mode == PaymentMethodFormMode.add;
    final saved = await ref
        .read(paymentMethodListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedPaymentMethodIdProvider.notifier).select(saved.id);
    ref
        .read(paymentMethodModeProvider.notifier)
        .setMode(PaymentMethodFormMode.view);
    setState(() => _populateFromRecord(saved));
    _showMessage(
      isNew ? 'Payment method added.' : 'Payment method updated.',
    );
  }

  Future<void> _onDelete() async {
    if (ref.read(paymentMethodModeProvider) != PaymentMethodFormMode.view) {
      return;
    }
    final selected = ref.read(selectedPaymentMethodProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Payment Method',
      message: 'Delete "${selected.modeName}" (Code ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref
        .read(paymentMethodListProvider.notifier)
        .deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(paymentMethodListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref
        .read(selectedPaymentMethodIdProvider.notifier)
        .select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Payment method deleted.');
  }

  void _onCancel() {
    if (ref.read(paymentMethodModeProvider) == PaymentMethodFormMode.view) {
      return;
    }
    ref
        .read(paymentMethodModeProvider.notifier)
        .setMode(PaymentMethodFormMode.view);
    final selected = ref.read(selectedPaymentMethodProvider);
    setState(() => _populateFromRecord(selected));
  }

  void _onExit() {
    if (ref.read(paymentMethodLookupOpenProvider)) {
      ref.read(paymentMethodLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(PaymentMethod record) {
    if (ref.read(paymentMethodModeProvider) != PaymentMethodFormMode.view) {
      return;
    }
    ref.read(selectedPaymentMethodIdProvider.notifier).select(record.id);
    setState(() => _populateFromRecord(record));
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(paymentMethodListProvider);
    final mode = ref.watch(paymentMethodModeProvider);
    final isLookupOpen = ref.watch(paymentMethodLookupOpenProvider);
    final selected = ref.watch(selectedPaymentMethodProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading payment methods...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load payment method records.',
        onRetry: () => ref.invalidate(paymentMethodListProvider),
      ),
      data: (records) {
        final isViewMode = mode == PaymentMethodFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(paymentMethodModeProvider) ==
                PaymentMethodFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((m) => m.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No payment methods yet',
                subtitle: 'Press Add [F5] to create the first payment method.',
                icon: Icons.payments_outlined,
              )
            : PaymentMethodForm(
                idController: _idController,
                modeName: _modeName,
                modeOptions: paymentModeChoicesDummy,
                isAccepted: _isAccepted,
                readOnly: isViewMode,
                idReadOnly: mode != PaymentMethodFormMode.add,
                onLookup: () =>
                    ref.read(paymentMethodLookupOpenProvider.notifier).toggle(),
                onModeChanged: (value) => setState(() => _modeName = value),
                onAcceptedChanged: (value) =>
                    setState(() => _isAccepted = value),
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(paymentMethodLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.payments_rounded,
              title: 'Payment Method Master',
              subtitle: 'Manage Payment Methods',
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
              onDismissLookup: () => ref
                  .read(paymentMethodLookupOpenProvider.notifier)
                  .setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final method in records)
                    AppDataRow(
                      id: method.id,
                      cells: [
                        method.modeName,
                        method.id,
                        method.isAccepted ? 'Y' : 'N',
                      ],
                    ),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (m) => m.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) {
                  if (MediaQuery.sizeOf(context).width <
                      AppSizes.masterLookupDockBreakpoint) {
                    ref
                        .read(paymentMethodLookupOpenProvider.notifier)
                        .setOpen(false);
                  }
                },
                onClose: () => ref
                    .read(paymentMethodLookupOpenProvider.notifier)
                    .setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
