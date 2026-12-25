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
import '../../data/dummy/fa_group_dummy.dart';
import '../../data/models/fa_group.dart';
import 'providers/fa_group_provider.dart';
import 'widgets/fa_group_form.dart';

/// FA Group Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class FaGroupScreen extends ConsumerStatefulWidget {
  const FaGroupScreen({super.key});

  @override
  ConsumerState<FaGroupScreen> createState() => _FaGroupScreenState();
}

class _FaGroupScreenState extends ConsumerState<FaGroupScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _aliasController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  String _underGroup = faParentGroupChoicesDummy.first;
  BalanceSheetType _balanceSheetType = BalanceSheetType.assets;
  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'GROUP NAME', flex: 3),
    AppDataColumn(label: 'CODE', width: 72),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(faGroupLookupOpenProvider.notifier).setOpen(
            width >= AppSizes.masterLookupDockBreakpoint,
          );
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _aliasController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(FaGroup? record) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _aliasController.clear();
      _underGroup = faParentGroupChoicesDummy.first;
      _balanceSheetType = BalanceSheetType.assets;
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _aliasController.text = record.alias;
    _underGroup = record.underGroup;
    _balanceSheetType = record.balanceSheetType;
    _loadedRecordId = record.id;
  }

  String _nextGroupId(List<FaGroup> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<FaGroup> records) {
    _idController.text = _nextGroupId(records);
    _nameController.clear();
    _aliasController.clear();
    _underGroup = faParentGroupChoicesDummy.first;
    _balanceSheetType = BalanceSheetType.assets;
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

  void _onAdd(List<FaGroup> records) {
    if (ref.read(faGroupModeProvider) != FaGroupFormMode.view) return;
    ref.read(faGroupModeProvider.notifier).setMode(FaGroupFormMode.add);
    setState(() => _clearForNew(records));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<FaGroup> records) {
    if (ref.read(faGroupModeProvider) != FaGroupFormMode.view ||
        records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedFaGroupProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(faGroupModeProvider.notifier).setMode(FaGroupFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(faGroupModeProvider);
    if (mode == FaGroupFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Group Name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final record = FaGroup(
      id: _idController.text.trim(),
      name: name,
      alias: _aliasController.text.trim(),
      underGroup: _underGroup,
      balanceSheetType: _balanceSheetType,
    );

    final isNew = mode == FaGroupFormMode.add;
    final saved = await ref
        .read(faGroupListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedFaGroupIdProvider.notifier).select(saved.id);
    ref.read(faGroupModeProvider.notifier).setMode(FaGroupFormMode.view);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'FA Group added.' : 'FA Group updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(faGroupModeProvider) != FaGroupFormMode.view) return;
    final selected = ref.read(selectedFaGroupProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete FA Group',
      message: 'Delete "${selected.name}" (Code ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(faGroupListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(faGroupListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedFaGroupIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('FA Group deleted.');
  }

  void _onCancel() {
    if (ref.read(faGroupModeProvider) == FaGroupFormMode.view) return;
    ref.read(faGroupModeProvider.notifier).setMode(FaGroupFormMode.view);
    final selected = ref.read(selectedFaGroupProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(faGroupLookupOpenProvider)) {
      ref.read(faGroupLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(FaGroup record) {
    if (ref.read(faGroupModeProvider) != FaGroupFormMode.view) return;
    ref.read(selectedFaGroupIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  List<String> _buildUnderOptions(List<FaGroup> records) {
    final merged = <String>{...faParentGroupChoicesDummy};
    for (final record in records) {
      if (record.name.trim().isNotEmpty) {
        merged.add(record.name.trim());
      }
    }
    return merged.toList();
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(faGroupListProvider);
    final mode = ref.watch(faGroupModeProvider);
    final isLookupOpen = ref.watch(faGroupLookupOpenProvider);
    final selected = ref.watch(selectedFaGroupProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading FA groups...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load FA group records.',
        onRetry: () => ref.invalidate(faGroupListProvider),
      ),
      data: (records) {
        final isViewMode = mode == FaGroupFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(faGroupModeProvider) == FaGroupFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((g) => g.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No FA groups yet',
                subtitle: 'Press Add [F5] to create the first FA group record.',
                icon: Icons.account_balance_outlined,
              )
            : FaGroupForm(
                idController: _idController,
                nameController: _nameController,
                aliasController: _aliasController,
                underGroup: _underGroup,
                underGroupOptions: _buildUnderOptions(records),
                balanceSheetType: _balanceSheetType,
                readOnly: isViewMode,
                idReadOnly: mode != FaGroupFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookup: () =>
                    ref.read(faGroupLookupOpenProvider.notifier).toggle(),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                onUnderGroupChanged: (value) =>
                    setState(() => _underGroup = value),
                onBalanceSheetTypeChanged: (value) =>
                    setState(() => _balanceSheetType = value),
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(faGroupLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.account_balance_rounded,
              title: 'FA Group Master',
              subtitle: 'Manage Your Groups',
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
                  ref.read(faGroupLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final group in records)
                    AppDataRow(id: group.id, cells: [group.name, group.id]),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (g) => g.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) {
                  if (MediaQuery.sizeOf(context).width <
                      AppSizes.masterLookupDockBreakpoint) {
                    ref.read(faGroupLookupOpenProvider.notifier).setOpen(false);
                  }
                },
                onClose: () =>
                    ref.read(faGroupLookupOpenProvider.notifier).setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
