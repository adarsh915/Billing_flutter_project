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
import '../../data/models/modifier.dart';
import 'providers/modifier_provider.dart';
import 'widgets/modifier_form.dart';

/// Modifier Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class ModifierScreen extends ConsumerStatefulWidget {
  const ModifierScreen({super.key});

  @override
  ConsumerState<ModifierScreen> createState() => _ModifierScreenState();
}

class _ModifierScreenState extends ConsumerState<ModifierScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'MODIFIER NAME', flex: 3),
    AppDataColumn(label: 'CODE', width: 72),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(modifierLookupOpenProvider.notifier).setOpen(
            width >= AppSizes.masterLookupDockBreakpoint,
          );
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(Modifier? record) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _loadedRecordId = record.id;
  }

  String _nextModifierId(List<Modifier> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<Modifier> records) {
    _idController.text = _nextModifierId(records);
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

  void _onAdd(List<Modifier> records) {
    if (ref.read(modifierModeProvider) != ModifierFormMode.view) return;
    ref.read(modifierModeProvider.notifier).setMode(ModifierFormMode.add);
    setState(() => _clearForNew(records));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<Modifier> records) {
    if (ref.read(modifierModeProvider) != ModifierFormMode.view ||
        records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedModifierProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(modifierModeProvider.notifier).setMode(ModifierFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(modifierModeProvider);
    if (mode == ModifierFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final record = Modifier(
      id: _idController.text.trim(),
      name: name,
    );

    final isNew = mode == ModifierFormMode.add;
    final saved = await ref
        .read(modifierListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedModifierIdProvider.notifier).select(saved.id);
    ref.read(modifierModeProvider.notifier).setMode(ModifierFormMode.view);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Modifier added.' : 'Modifier updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(modifierModeProvider) != ModifierFormMode.view) return;
    final selected = ref.read(selectedModifierProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Modifier',
      message: 'Delete "${selected.name}" (Code ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(modifierListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(modifierListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedModifierIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Modifier deleted.');
  }

  void _onCancel() {
    if (ref.read(modifierModeProvider) == ModifierFormMode.view) return;
    ref.read(modifierModeProvider.notifier).setMode(ModifierFormMode.view);
    final selected = ref.read(selectedModifierProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(modifierLookupOpenProvider)) {
      ref.read(modifierLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(Modifier record) {
    if (ref.read(modifierModeProvider) != ModifierFormMode.view) return;
    ref.read(selectedModifierIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(modifierListProvider);
    final mode = ref.watch(modifierModeProvider);
    final isLookupOpen = ref.watch(modifierLookupOpenProvider);
    final selected = ref.watch(selectedModifierProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading modifiers...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load modifier records.',
        onRetry: () => ref.invalidate(modifierListProvider),
      ),
      data: (records) {
        final isViewMode = mode == ModifierFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(modifierModeProvider) == ModifierFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((m) => m.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No modifiers yet',
                subtitle: 'Press Add [F5] to create the first modifier record.',
                icon: Icons.tune_rounded,
              )
            : ModifierForm(
                idController: _idController,
                nameController: _nameController,
                readOnly: isViewMode,
                idReadOnly: mode != ModifierFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookup: () =>
                    ref.read(modifierLookupOpenProvider.notifier).toggle(),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(modifierLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.tune_rounded,
              title: 'Modifier Master',
              subtitle: 'Manage Your Modifiers',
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
                  ref.read(modifierLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final item in records)
                    AppDataRow(id: item.id, cells: [item.name, item.id]),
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
                        .read(modifierLookupOpenProvider.notifier)
                        .setOpen(false);
                  }
                },
                onClose: () => ref
                    .read(modifierLookupOpenProvider.notifier)
                    .setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
