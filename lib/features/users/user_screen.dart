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
import '../../data/dummy/user_dummy.dart';
import '../../data/models/pos_user.dart';
import 'providers/user_provider.dart';
import 'widgets/user_form.dart';
import 'widgets/user_rights_dialog.dart';

/// User Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class UserScreen extends ConsumerStatefulWidget {
  const UserScreen({super.key});

  @override
  ConsumerState<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends ConsumerState<UserScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _branchIdController = TextEditingController();
  final TextEditingController _branchNameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  String _userType = userTypeChoicesDummy.first;
  DateTime _dateOfJoining = DateTime.utc(2002, 2, 10);
  List<String> _rights = List<String>.from(userRightsChoicesDummy);
  String? _nameError;
  String? _confirmPasswordError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _userLookupColumns = [
    AppDataColumn(label: 'CASHIER NAME', flex: 3),
    AppDataColumn(label: 'ID', width: 68),
  ];

  static const List<AppDataColumn> _branchLookupColumns = [
    AppDataColumn(label: 'BRANCH NAME', flex: 3),
    AppDataColumn(label: 'ID', width: 68),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      if (width >= AppSizes.masterLookupDockBreakpoint) {
        ref.read(userLookupModeProvider.notifier).open(UserLookupMode.users);
      }
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _branchIdController.dispose();
    _branchNameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(
    PosUser? record,
    List<BranchLookupOption> branches,
  ) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _passwordController.clear();
      _confirmPasswordController.clear();
      _branchIdController.text = '0';
      _branchNameController.text = resolveBranchName(branches, '0');
      _userType = userTypeChoicesDummy.first;
      _dateOfJoining = DateTime.now().toUtc();
      _rights = const [];
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _passwordController.text = record.password;
    _confirmPasswordController.text = record.password;
    _branchIdController.text = record.branchId;
    _branchNameController.text = resolveBranchName(branches, record.branchId);
    _userType = record.userType;
    _dateOfJoining = record.dateOfJoining;
    _rights = List<String>.from(record.rights);
    _loadedRecordId = record.id;
  }

  String _nextUserId(List<PosUser> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<PosUser> records, List<BranchLookupOption> branches) {
    _idController.text = _nextUserId(records);
    _nameController.clear();
    _passwordController.clear();
    _confirmPasswordController.clear();
    _branchIdController.text = '0';
    _branchNameController.text = resolveBranchName(branches, '0');
    _userType = 'Cashier';
    _dateOfJoining = DateTime.now().toUtc();
    _rights = const ['POS Billing'];
    _nameError = null;
    _confirmPasswordError = null;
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

  void _onAdd(List<PosUser> records, List<BranchLookupOption> branches) {
    if (ref.read(userModeProvider) != UserFormMode.view) return;
    ref.read(userModeProvider.notifier).setMode(UserFormMode.add);
    setState(() => _clearForNew(records, branches));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<PosUser> records, List<BranchLookupOption> branches) {
    if (ref.read(userModeProvider) != UserFormMode.view || records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedUserProvider);
    if (selected == null) return;
    _populateFromRecord(selected, branches);
    setState(() {
      _nameError = null;
      _confirmPasswordError = null;
    });
    ref.read(userModeProvider.notifier).setMode(UserFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave(List<BranchLookupOption> branches) async {
    final mode = ref.read(userModeProvider);
    if (mode == UserFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Cashier Name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      setState(() => _confirmPasswordError = 'Passwords do not match');
      return;
    }

    final record = PosUser(
      id: _idController.text.trim(),
      name: name,
      userType: _userType,
      password: _passwordController.text,
      dateOfJoining: _dateOfJoining,
      branchId: _branchIdController.text.trim().isEmpty
          ? '0'
          : _branchIdController.text.trim(),
      rights: List<String>.unmodifiable(_rights),
    );

    final isNew = mode == UserFormMode.add;
    final saved = await ref
        .read(userListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedUserIdProvider.notifier).select(saved.id);
    ref.read(userModeProvider.notifier).setMode(UserFormMode.view);
    ref.read(userLookupModeProvider.notifier).open(UserLookupMode.users);
    setState(() {
      _nameError = null;
      _confirmPasswordError = null;
      _populateFromRecord(saved, branches);
    });
    _showMessage(isNew ? 'User added.' : 'User updated.');
  }

  Future<void> _onDelete(List<BranchLookupOption> branches) async {
    if (ref.read(userModeProvider) != UserFormMode.view) return;
    final selected = ref.read(selectedUserProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete User',
      message: 'Delete "${selected.name}" (ID ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(userListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(userListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedUserIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected, branches));
    _showMessage('User deleted.');
  }

  void _onCancel(List<BranchLookupOption> branches) {
    if (ref.read(userModeProvider) == UserFormMode.view) return;
    ref.read(userModeProvider.notifier).setMode(UserFormMode.view);
    final selected = ref.read(selectedUserProvider);
    setState(() {
      _nameError = null;
      _confirmPasswordError = null;
      _populateFromRecord(selected, branches);
    });
  }

  Future<void> _onOpenRights({required bool readOnly}) async {
    final updated = await UserRightsDialog.show(
      context,
      userName: _nameController.text.trim(),
      availableRights: userRightsChoicesDummy,
      selectedRights: _rights,
      readOnly: readOnly,
    );
    if (updated != null && mounted) {
      setState(() => _rights = updated);
    }
  }

  void _onExit() {
    if (ref.read(userLookupModeProvider) != null) {
      ref.read(userLookupModeProvider.notifier).close();
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(PosUser record, List<BranchLookupOption> branches) {
    if (ref.read(userModeProvider) != UserFormMode.view) return;
    ref.read(selectedUserIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _confirmPasswordError = null;
      _populateFromRecord(record, branches);
    });
  }

  void _closeLookupIfNarrow() {
    if (MediaQuery.sizeOf(context).width <
        AppSizes.masterLookupDockBreakpoint) {
      ref.read(userLookupModeProvider.notifier).close();
    }
  }

  Widget _buildLookupPanel({
    required UserLookupMode? lookupMode,
    required List<PosUser> records,
    required List<BranchLookupOption> branches,
    required PosUser? selected,
    required bool isEditing,
  }) {
    if (lookupMode == UserLookupMode.branches) {
      return LookupPanel(
        title: 'BRANCH LOOK-UP',
        columns: _branchLookupColumns,
        rows: [
          for (final branch in branches)
            AppDataRow(id: branch.id, cells: [branch.name, branch.id]),
        ],
        selectedId: _branchIdController.text.trim(),
        onSelect: (id) {
          if (!isEditing) return;
          setState(() {
            _branchIdController.text = id;
            _branchNameController.text = resolveBranchName(branches, id);
          });
        },
        onConfirm: (_) {
          if (isEditing) {
            ref
                .read(userLookupModeProvider.notifier)
                .open(UserLookupMode.users);
          }
          _closeLookupIfNarrow();
        },
        onClose: () => ref.read(userLookupModeProvider.notifier).close(),
      );
    }

    return LookupPanel(
      title: 'LOOK-UP',
      columns: _userLookupColumns,
      rows: [
        for (final user in records)
          AppDataRow(id: user.id, cells: [user.name, user.id]),
      ],
      selectedId: selected?.id,
      onSelect: (id) {
        final match = records.firstWhere(
          (u) => u.id == id,
          orElse: () => records.first,
        );
        _onSelectRecord(match, branches);
      },
      onConfirm: (_) => _closeLookupIfNarrow(),
      onClose: () => ref.read(userLookupModeProvider.notifier).close(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(userListProvider);
    final branches = ref.watch(userBranchOptionsProvider).value ?? const [];
    final mode = ref.watch(userModeProvider);
    final lookupMode = ref.watch(userLookupModeProvider);
    final selected = ref.watch(selectedUserProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading users...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load user records.',
        onRetry: () => ref.invalidate(userListProvider),
      ),
      data: (records) {
        final isViewMode = mode == UserFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(userModeProvider) == UserFormMode.view) {
              setState(() => _populateFromRecord(selected, branches));
            }
          });
        } else if (isViewMode &&
            selected != null &&
            _branchNameController.text.isEmpty &&
            branches.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {
              _branchNameController.text =
                  resolveBranchName(branches, selected.branchId);
            });
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((u) => u.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No users yet',
                subtitle: 'Press Add [F5] to create the first user record.',
                icon: Icons.manage_accounts_outlined,
              )
            : UserForm(
                idController: _idController,
                nameController: _nameController,
                passwordController: _passwordController,
                confirmPasswordController: _confirmPasswordController,
                branchIdController: _branchIdController,
                branchNameController: _branchNameController,
                userType: _userType,
                userTypeOptions: userTypeChoicesDummy,
                dateOfJoining: _dateOfJoining,
                rightsCount: _rights.length,
                readOnly: isViewMode,
                idReadOnly: mode != UserFormMode.add,
                nameError: _nameError,
                confirmPasswordError: _confirmPasswordError,
                nameFocusNode: _nameFocusNode,
                onLookupUser: () =>
                    ref.read(userLookupModeProvider.notifier).toggleUsers(),
                onLookupBranch: () => ref
                    .read(userLookupModeProvider.notifier)
                    .open(UserLookupMode.branches),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                onUserTypeChanged: (value) => setState(() => _userType = value),
                onConfirmPasswordChanged: (_) {
                  if (_confirmPasswordError != null) {
                    setState(() => _confirmPasswordError = null);
                  }
                },
                onDateChanged: (picked) =>
                    setState(() => _dateOfJoining = picked),
                onBranchIdChanged: (value) {
                  _branchNameController.text =
                      resolveBranchName(branches, value);
                },
                onOpenRights: () => _onOpenRights(readOnly: isViewMode),
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(userLookupModeProvider.notifier).toggleUsers(),
            MasterShortcuts.add: () => _onAdd(records, branches),
            MasterShortcuts.edit: () => _onEdit(records, branches),
            MasterShortcuts.save: () => _onSave(branches),
            MasterShortcuts.delete: () => _onDelete(branches),
            MasterShortcuts.cancel: () => _onCancel(branches),
            MasterShortcuts.exit: _onExit,
          },
          child: Focus(
            autofocus: true,
            child: MasterScaffold(
              titleIcon: Icons.manage_accounts_rounded,
              title: 'User Master',
              subtitle: 'Manage Users',
              formBody: formBody,
              actions: [
                MasterActionButton(
                  icon: Icons.add_circle_rounded,
                  label: 'Add',
                  shortcut: 'F5',
                  variant: MasterActionVariant.add,
                  onPressed: isViewMode ? () => _onAdd(records, branches) : null,
                ),
                MasterActionButton(
                  icon: Icons.edit_rounded,
                  label: 'Edit',
                  shortcut: 'F6',
                  variant: MasterActionVariant.edit,
                  onPressed: isViewMode && records.isNotEmpty
                      ? () => _onEdit(records, branches)
                      : null,
                ),
                MasterActionButton(
                  icon: Icons.save_rounded,
                  label: 'Save',
                  shortcut: 'F12',
                  variant: MasterActionVariant.save,
                  onPressed: isEditing ? () => _onSave(branches) : null,
                ),
                MasterActionButton(
                  icon: Icons.remove_circle_rounded,
                  label: 'Delete',
                  shortcut: 'F7',
                  variant: MasterActionVariant.delete,
                  onPressed:
                      isViewMode && selected != null ? () => _onDelete(branches) : null,
                ),
                MasterActionButton(
                  icon: Icons.close_rounded,
                  label: 'Cancel',
                  shortcut: 'F8',
                  variant: MasterActionVariant.cancel,
                  onPressed: isEditing ? () => _onCancel(branches) : null,
                ),
              ],
              navigator: RecordNavigator(
                enabled: isViewMode && records.isNotEmpty,
                onFirst: currentIndex > 0
                    ? () => _onSelectRecord(records.first, branches)
                    : null,
                onPrev: currentIndex > 0
                    ? () => _onSelectRecord(records[currentIndex - 1], branches)
                    : null,
                onNext: currentIndex >= 0 && currentIndex < records.length - 1
                    ? () => _onSelectRecord(records[currentIndex + 1], branches)
                    : null,
                onLast: currentIndex >= 0 && currentIndex < records.length - 1
                    ? () => _onSelectRecord(records.last, branches)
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
              isLookupOpen: lookupMode != null,
              onDismissLookup: () =>
                  ref.read(userLookupModeProvider.notifier).close(),
              lookupPanel: _buildLookupPanel(
                lookupMode: lookupMode,
                records: records,
                branches: branches,
                selected: selected,
                isEditing: isEditing,
              ),
            ),
          ),
        );
      },
    );
  }
}
