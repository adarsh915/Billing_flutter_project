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
import '../../data/models/unit_item.dart';
import 'providers/unit_provider.dart';
import 'widgets/unit_form.dart';

/// Unit Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class UnitScreen extends ConsumerStatefulWidget {
  const UnitScreen({super.key});

  @override
  ConsumerState<UnitScreen> createState() => _UnitScreenState();
}

class _UnitScreenState extends ConsumerState<UnitScreen> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'UNIT', flex: 3),
    AppDataColumn(label: 'ID', width: 68),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(unitLookupOpenProvider.notifier).setOpen(
            width >= AppSizes.masterLookupDockBreakpoint,
          );
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(UnitItem? record) {
    if (record == null) {
      _nameController.clear();
      _loadedRecordId = null;
      return;
    }

    _nameController.text = record.name;
    _loadedRecordId = record.id;
  }

  void _clearForNew() {
    _nameController.clear();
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
    if (ref.read(unitModeProvider) != UnitFormMode.view) return;
    ref.read(unitModeProvider.notifier).setMode(UnitFormMode.add);
    setState(_clearForNew);
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<UnitItem> records) {
    if (ref.read(unitModeProvider) != UnitFormMode.view || records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedUnitProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(unitModeProvider.notifier).setMode(UnitFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(unitModeProvider);
    if (mode == UnitFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Unit is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final isNew = mode == UnitFormMode.add;
    final selected = ref.read(selectedUnitProvider);
    final record = UnitItem(
      id: isNew ? '' : (selected?.id ?? ''),
      name: name,
    );

    final saved = await ref
        .read(unitListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedUnitIdProvider.notifier).select(saved.id);
    ref.read(unitModeProvider.notifier).setMode(UnitFormMode.view);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Unit added.' : 'Unit updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(unitModeProvider) != UnitFormMode.view) return;
    final selected = ref.read(selectedUnitProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Unit',
      message: 'Delete "${selected.name}"?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(unitListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(unitListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedUnitIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Unit deleted.');
  }

  void _onCancel() {
    if (ref.read(unitModeProvider) == UnitFormMode.view) return;
    ref.read(unitModeProvider.notifier).setMode(UnitFormMode.view);
    final selected = ref.read(selectedUnitProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(unitLookupOpenProvider)) {
      ref.read(unitLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(UnitItem record) {
    if (ref.read(unitModeProvider) != UnitFormMode.view) return;
    ref.read(selectedUnitIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(unitListProvider);
    final mode = ref.watch(unitModeProvider);
    final isLookupOpen = ref.watch(unitLookupOpenProvider);
    final selected = ref.watch(selectedUnitProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading units...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load unit records.',
        onRetry: () => ref.invalidate(unitListProvider),
      ),
      data: (records) {
        final isViewMode = mode == UnitFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(unitModeProvider) == UnitFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((u) => u.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No units yet',
                subtitle: 'Press Add [F5] to create the first unit record.',
                icon: Icons.straighten_rounded,
              )
            : UnitForm(
                nameController: _nameController,
                readOnly: isViewMode,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookup: () =>
                    ref.read(unitLookupOpenProvider.notifier).toggle(),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(unitLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.straighten_rounded,
              title: 'Unit',
              subtitle: 'Manage Your Unit',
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
                  ref.read(unitLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final unit in records)
                    AppDataRow(id: unit.id, cells: [unit.name, unit.id]),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (u) => u.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) {
                  if (MediaQuery.sizeOf(context).width <
                      AppSizes.masterLookupDockBreakpoint) {
                    ref.read(unitLookupOpenProvider.notifier).setOpen(false);
                  }
                },
                onClose: () =>
                    ref.read(unitLookupOpenProvider.notifier).setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
