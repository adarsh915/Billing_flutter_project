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
import '../../data/models/floor.dart';
import 'providers/floor_provider.dart';
import 'widgets/floor_form.dart';

/// Floor Master CRUD screen reusing `MasterScaffold` inside the shared `PosShell` `ShellRoute`.
class FloorScreen extends ConsumerStatefulWidget {
  const FloorScreen({super.key});

  @override
  ConsumerState<FloorScreen> createState() => _FloorScreenState();
}

class _FloorScreenState extends ConsumerState<FloorScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  int _colorValue = 0xFFFFFFFF;
  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _lookupColumns = [
    AppDataColumn(label: 'FLOOR NAME', flex: 3),
    AppDataColumn(label: 'CODE', width: 72),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      final width = MediaQuery.sizeOf(context).width;
      ref.read(floorLookupOpenProvider.notifier).setOpen(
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

  void _populateFromRecord(Floor? record) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _colorValue = 0xFFFFFFFF;
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _colorValue = record.colorValue;
    _loadedRecordId = record.id;
  }

  String _nextFloorId(List<Floor> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(List<Floor> records) {
    _idController.text = _nextFloorId(records);
    _nameController.clear();
    _colorValue = 0xFFFFFFFF;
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

  void _onAdd(List<Floor> records) {
    if (ref.read(floorModeProvider) != FloorFormMode.view) return;
    ref.read(floorModeProvider.notifier).setMode(FloorFormMode.add);
    setState(() => _clearForNew(records));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(List<Floor> records) {
    if (ref.read(floorModeProvider) != FloorFormMode.view || records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedFloorProvider);
    if (selected == null) return;
    _populateFromRecord(selected);
    setState(() => _nameError = null);
    ref.read(floorModeProvider.notifier).setMode(FloorFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave() async {
    final mode = ref.read(floorModeProvider);
    if (mode == FloorFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'Floor Name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final record = Floor(
      id: _idController.text.trim(),
      name: name,
      colorValue: _colorValue,
    );

    final isNew = mode == FloorFormMode.add;
    final saved = await ref
        .read(floorListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedFloorIdProvider.notifier).select(saved.id);
    ref.read(floorModeProvider.notifier).setMode(FloorFormMode.view);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved);
    });
    _showMessage(isNew ? 'Floor added.' : 'Floor updated.');
  }

  Future<void> _onDelete() async {
    if (ref.read(floorModeProvider) != FloorFormMode.view) return;
    final selected = ref.read(selectedFloorProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Floor',
      message: 'Delete "${selected.name}" (Code ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(floorListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(floorListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedFloorIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected));
    _showMessage('Floor deleted.');
  }

  void _onCancel() {
    if (ref.read(floorModeProvider) == FloorFormMode.view) return;
    ref.read(floorModeProvider.notifier).setMode(FloorFormMode.view);
    final selected = ref.read(selectedFloorProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected);
    });
  }

  void _onExit() {
    if (ref.read(floorLookupOpenProvider)) {
      ref.read(floorLookupOpenProvider.notifier).setOpen(false);
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(Floor record) {
    if (ref.read(floorModeProvider) != FloorFormMode.view) return;
    ref.read(selectedFloorIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record);
    });
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(floorListProvider);
    final mode = ref.watch(floorModeProvider);
    final isLookupOpen = ref.watch(floorLookupOpenProvider);
    final selected = ref.watch(selectedFloorProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading floors...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load floor records.',
        onRetry: () => ref.invalidate(floorListProvider),
      ),
      data: (records) {
        final isViewMode = mode == FloorFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(floorModeProvider) == FloorFormMode.view) {
              setState(() => _populateFromRecord(selected));
            }
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((f) => f.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No floors yet',
                subtitle: 'Press Add [F5] to create the first floor record.',
                icon: Icons.layers_outlined,
              )
            : FloorForm(
                idController: _idController,
                nameController: _nameController,
                colorValue: _colorValue,
                readOnly: isViewMode,
                idReadOnly: mode != FloorFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookup: () =>
                    ref.read(floorLookupOpenProvider.notifier).toggle(),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                onColorChanged: (value) =>
                    setState(() => _colorValue = value),
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(floorLookupOpenProvider.notifier).toggle(),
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
              titleIcon: Icons.layers_rounded,
              title: 'Floor Master',
              subtitle: 'Manage Your Floor & Tables',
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
                  ref.read(floorLookupOpenProvider.notifier).setOpen(false),
              lookupPanel: LookupPanel(
                columns: _lookupColumns,
                rows: [
                  for (final floor in records)
                    AppDataRow(id: floor.id, cells: [floor.name, floor.id]),
                ],
                selectedId: selected?.id,
                onSelect: (id) {
                  final match = records.firstWhere(
                    (f) => f.id == id,
                    orElse: () => records.first,
                  );
                  _onSelectRecord(match);
                },
                onConfirm: (_) {
                  if (MediaQuery.sizeOf(context).width <
                      AppSizes.masterLookupDockBreakpoint) {
                    ref.read(floorLookupOpenProvider.notifier).setOpen(false);
                  }
                },
                onClose: () =>
                    ref.read(floorLookupOpenProvider.notifier).setOpen(false),
              ),
            ),
          ),
        );
      },
    );
  }
}
