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
import '../../data/models/branch.dart';
import 'providers/branch_provider.dart';
import 'widgets/branch_form.dart';

/// Branch Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class BranchScreen extends ConsumerStatefulWidget {
  const BranchScreen({super.key});

  @override
  ConsumerState<BranchScreen> createState() => _BranchScreenState();
}

class _BranchScreenState extends ConsumerState<BranchScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _gstinController = TextEditingController();
  final TextEditingController _cityPincodeController = TextEditingController();
  final TextEditingController _ipAddressController = TextEditingController();
  final TextEditingController _databaseNameController = TextEditingController();
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passcodeController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'BRANCH NAME', flex: 3),
    AppDataColumn(label: 'CODE', width: 72),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(branchLookupOpenProvider.notifier).setOpen(
            width >= AppSizes.masterLookupDockBreakpoint,
          );
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _stateController.dispose();
    _gstinController.dispose();
    _cityPincodeController.dispose();
    _ipAddressController.dispose();
    _databaseNameController.dispose();
    _userController.dispose();
    _passcodeController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(Branch? record) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _addressController.clear();
      _stateController.clear();
      _gstinController.clear();
      _cityPincodeController.clear();
      _ipAddressController.clear();
      _databaseNameController.clear();
      _userController.clear();
      _passcodeController.clear();
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _addressController.text = record.address;
    _stateController.text = record.state;
    _gstinController.text = record.gstinNo;
    _cityPincodeController.text = record.cityAndPincode;
    _ipAddressController.text = record.ipAddress;
    _databaseNameController.text = record.databaseName;
    _userController.text = record.user;
    _passcodeController.text = record.passcode;
    _loadedRecordId = record.id;
  }

  String _nextBranchId(List<Branch> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<Branch> records) {
    _idController.text = _nextBranchId(records);
    _nameController.clear();
    _addressController.clear();
    _stateController.clear();
    _gstinController.clear();
    _cityPincodeController.clear();
    _ipAddressController.clear();
    _databaseNameController.clear();
    _userController.clear();
    _passcodeController.clear();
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

  void _onAdd(List<Branch> records) {
    if (ref.read(branchModeProvider) != BranchFormMode.view) return;
    ref.read(branchModeProvider.notifier).setMode(BranchFormMode.add);
    setState(() => _clearForNew(records));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<Branch> records) {
    if (ref.read(branchModeProvider) != BranchFormMode.view ||
        records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedBranchProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(branchModeProvider.notifier).setMode(BranchFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(branchModeProvider);
    if (mode == BranchFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Branch Name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final record = Branch(
      id: _idController.text.trim(),
      name: name,
      address: _addressController.text.trim(),
      state: _stateController.text.trim(),
      gstinNo: _gstinController.text.trim(),
      cityAndPincode: _cityPincodeController.text.trim(),
      ipAddress: _ipAddressController.text.trim(),
      databaseName: _databaseNameController.text.trim(),
      user: _userController.text.trim(),
      passcode: _passcodeController.text,
    );

    final isNew = mode == BranchFormMode.add;
    final saved = await ref
        .read(branchListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedBranchIdProvider.notifier).select(saved.id);
    ref.read(branchModeProvider.notifier).setMode(BranchFormMode.view);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Branch added.' : 'Branch updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(branchModeProvider) != BranchFormMode.view) return;
    final selected = ref.read(selectedBranchProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Branch',
      message: 'Delete "${selected.name}" (Code ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(branchListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(branchListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedBranchIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Branch deleted.');
  }

  void _onCancel() {
    if (ref.read(branchModeProvider) == BranchFormMode.view) return;
    ref.read(branchModeProvider.notifier).setMode(BranchFormMode.view);
    final selected = ref.read(selectedBranchProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(branchLookupOpenProvider)) {
      ref.read(branchLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(Branch record) {
    if (ref.read(branchModeProvider) != BranchFormMode.view) return;
    ref.read(selectedBranchIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(branchListProvider);
    final mode = ref.watch(branchModeProvider);
    final isLookupOpen = ref.watch(branchLookupOpenProvider);
    final selected = ref.watch(selectedBranchProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading branches...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load branch records.',
        onRetry: () => ref.invalidate(branchListProvider),
      ),
      data: (records) {
        final isViewMode = mode == BranchFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(branchModeProvider) == BranchFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((b) => b.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No branches yet',
                subtitle: 'Press Add [F5] to create the first branch record.',
                icon: Icons.store_outlined,
              )
            : BranchForm(
                idController: _idController,
                nameController: _nameController,
                addressController: _addressController,
                stateController: _stateController,
                gstinController: _gstinController,
                cityPincodeController: _cityPincodeController,
                ipAddressController: _ipAddressController,
                databaseNameController: _databaseNameController,
                userController: _userController,
                passcodeController: _passcodeController,
                readOnly: isViewMode,
                idReadOnly: mode != BranchFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookup: () =>
                    ref.read(branchLookupOpenProvider.notifier).toggle(),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(branchLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.store_rounded,
              title: 'Branch Master',
              subtitle: 'Manage Your Branches',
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
                  ref.read(branchLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final branch in records)
                    AppDataRow(id: branch.id, cells: [branch.name, branch.id]),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (b) => b.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) {
                  if (MediaQuery.sizeOf(context).width <
                      AppSizes.masterLookupDockBreakpoint) {
                    ref.read(branchLookupOpenProvider.notifier).setOpen(false);
                  }
                },
                onClose: () =>
                    ref.read(branchLookupOpenProvider.notifier).setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
