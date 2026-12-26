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
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/master/app_data_table.dart';
import '../../core/widgets/master/lookup_panel.dart';
import '../../core/widgets/master/master_action_button.dart';
import '../../core/widgets/master/master_scaffold.dart';
import '../../core/widgets/master/record_navigator.dart';
import '../../data/dummy/account_dummy.dart';
import '../../data/models/account.dart';
import 'providers/account_provider.dart';
import 'widgets/account_form.dart';

/// Account Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class AccountScreen extends ConsumerStatefulWidget {
  const AccountScreen({super.key});

  @override
  ConsumerState<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends ConsumerState<AccountScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _gstinController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _transportController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _openingBalanceController =
      TextEditingController();
  final TextEditingController _creditLimitController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _salaryController = TextEditingController();
  final TextEditingController _pictureController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  DateTime _entryDate = DateTime.utc(2014, 7, 18);
  DateTime _dateOfBirth = DateTime.utc(2021, 6, 22);
  DateTime _dateOfJoining = DateTime.utc(2021, 6, 22);
  String _groupName = accountGroupChoicesDummy.first;
  bool _isLeft = false;
  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'ACCOUNT NAME', flex: 3),
    AppDataColumn(label: 'ID', width: 72),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(accountLookupOpenProvider.notifier).setOpen(
            width >= AppSizes.masterLookupDockBreakpoint,
          );
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _gstinController.dispose();
    _stateController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _transportController.dispose();
    _cityController.dispose();
    _pinCodeController.dispose();
    _openingBalanceController.dispose();
    _creditLimitController.dispose();
    _discountController.dispose();
    _salaryController.dispose();
    _pictureController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(Account? record) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _addressController.clear();
      _gstinController.clear();
      _stateController.clear();
      _phoneController.clear();
      _emailController.clear();
      _transportController.clear();
      _cityController.clear();
      _pinCodeController.clear();
      _openingBalanceController.text = '0.00';
      _creditLimitController.text = '0';
      _discountController.text = '0';
      _salaryController.text = '0';
      _pictureController.clear();
      final now = DateTime.now().toUtc();
      _entryDate = now;
      _dateOfBirth = now;
      _dateOfJoining = now;
      _groupName = accountGroupChoicesDummy.first;
      _isLeft = false;
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _addressController.text = record.address;
    _gstinController.text = record.gstinNo;
    _stateController.text = record.state;
    _phoneController.text = record.phone;
    _emailController.text = record.email;
    _transportController.text = record.transportVehicle;
    _cityController.text = record.city;
    _pinCodeController.text = record.pinCode;
    _openingBalanceController.text =
        (record.openingBalancePaise / 100).toStringAsFixed(2);
    _creditLimitController.text = Money.toInputString(record.creditLimitPaise);
    _discountController.text = record.discountPercent.toString();
    _salaryController.text = Money.toInputString(record.salaryPaise);
    _pictureController.text = record.picturePath;
    _entryDate = record.entryDate;
    _dateOfBirth = record.dateOfBirth;
    _dateOfJoining = record.dateOfJoining;
    _groupName = record.groupName;
    _isLeft = record.isLeft;
    _loadedRecordId = record.id;
  }

  String _nextAccountId(List<Account> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<Account> records) {
    _idController.text = _nextAccountId(records);
    _nameController.clear();
    _addressController.clear();
    _gstinController.clear();
    _stateController.clear();
    _phoneController.clear();
    _emailController.clear();
    _transportController.clear();
    _cityController.clear();
    _pinCodeController.clear();
    _openingBalanceController.text = '0.00';
    _creditLimitController.text = '0';
    _discountController.text = '0';
    _salaryController.text = '0';
    _pictureController.clear();
    final now = DateTime.now().toUtc();
    _entryDate = now;
    _dateOfBirth = now;
    _dateOfJoining = now;
    _groupName = accountGroupChoicesDummy.first;
    _isLeft = false;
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

  void _onAdd(List<Account> records) {
    if (ref.read(accountModeProvider) != AccountFormMode.view) return;
    ref.read(accountModeProvider.notifier).setMode(AccountFormMode.add);
    setState(() => _clearForNew(records));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<Account> records) {
    if (ref.read(accountModeProvider) != AccountFormMode.view ||
        records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedAccountProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(accountModeProvider.notifier).setMode(AccountFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(accountModeProvider);
    if (mode == AccountFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final record = Account(
      id: _idController.text.trim(),
      entryDate: _entryDate,
      name: name,
      groupName: _groupName,
      address: _addressController.text.trim(),
      gstinNo: _gstinController.text.trim(),
      state: _stateController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      transportVehicle: _transportController.text.trim(),
      city: _cityController.text.trim(),
      pinCode: _pinCodeController.text.trim(),
      openingBalancePaise:
          Money.parseRupeesToPaise(_openingBalanceController.text) ?? 0,
      creditLimitPaise:
          Money.parseRupeesToPaise(_creditLimitController.text) ?? 0,
      discountPercent: int.tryParse(_discountController.text.trim()) ?? 0,
      salaryPaise: Money.parseRupeesToPaise(_salaryController.text) ?? 0,
      dateOfBirth: _dateOfBirth,
      dateOfJoining: _dateOfJoining,
      isLeft: _isLeft,
      picturePath: _pictureController.text.trim(),
    );

    final isNew = mode == AccountFormMode.add;
    final saved = await ref
        .read(accountListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedAccountIdProvider.notifier).select(saved.id);
    ref.read(accountModeProvider.notifier).setMode(AccountFormMode.view);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Account added.' : 'Account updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(accountModeProvider) != AccountFormMode.view) return;
    final selected = ref.read(selectedAccountProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Account',
      message: 'Delete "${selected.name}" (ID ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(accountListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(accountListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedAccountIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Account deleted.');
  }

  void _onCancel() {
    if (ref.read(accountModeProvider) == AccountFormMode.view) return;
    ref.read(accountModeProvider.notifier).setMode(AccountFormMode.view);
    final selected = ref.read(selectedAccountProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(accountLookupOpenProvider)) {
      ref.read(accountLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(Account record) {
    if (ref.read(accountModeProvider) != AccountFormMode.view) return;
    ref.read(selectedAccountIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(accountListProvider);
    final mode = ref.watch(accountModeProvider);
    final isLookupOpen = ref.watch(accountLookupOpenProvider);
    final selected = ref.watch(selectedAccountProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading accounts...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load account records.',
        onRetry: () => ref.invalidate(accountListProvider),
      ),
      data: (records) {
        final isViewMode = mode == AccountFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(accountModeProvider) == AccountFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((a) => a.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No accounts yet',
                subtitle: 'Press Add [F5] to create the first account record.',
                icon: Icons.person_outline,
              )
            : AccountForm(
                idController: _idController,
                nameController: _nameController,
                addressController: _addressController,
                gstinController: _gstinController,
                stateController: _stateController,
                phoneController: _phoneController,
                emailController: _emailController,
                transportController: _transportController,
                cityController: _cityController,
                pinCodeController: _pinCodeController,
                openingBalanceController: _openingBalanceController,
                creditLimitController: _creditLimitController,
                discountController: _discountController,
                salaryController: _salaryController,
                pictureController: _pictureController,
                entryDate: _entryDate,
                dateOfBirth: _dateOfBirth,
                dateOfJoining: _dateOfJoining,
                groupName: _groupName,
                groupOptions: accountGroupChoicesDummy,
                isLeft: _isLeft,
                readOnly: isViewMode,
                idReadOnly: mode != AccountFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookup: () =>
                    ref.read(accountLookupOpenProvider.notifier).toggle(),
                onEntryDateChanged: (picked) =>
                    setState(() => _entryDate = picked),
                onDateOfBirthChanged: (picked) =>
                    setState(() => _dateOfBirth = picked),
                onDateOfJoiningChanged: (picked) =>
                    setState(() => _dateOfJoining = picked),
                onGroupChanged: (value) => setState(() => _groupName = value),
                onLeftChanged: (value) => setState(() => _isLeft = value),
                onSelectFile: () {
                  setState(() => _pictureController.text = 'ledger_photo.png');
                  _showMessage('Demo file selected: ledger_photo.png');
                },
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(accountLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.person_rounded,
              title: 'Account Master',
              subtitle: 'Manage Your Accounts',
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
                  ref.read(accountLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final account in records)
                    AppDataRow(id: account.id, cells: [account.name, account.id]),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (a) => a.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) {
                  if (MediaQuery.sizeOf(context).width <
                      AppSizes.masterLookupDockBreakpoint) {
                    ref.read(accountLookupOpenProvider.notifier).setOpen(false);
                  }
                },
                onClose: () =>
                    ref.read(accountLookupOpenProvider.notifier).setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
