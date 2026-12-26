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
import '../../data/models/department.dart';
import 'providers/department_provider.dart' show resolveCounterName;
import 'providers/menu_provider.dart';
import 'widgets/department_form.dart';

/// Menu Master CRUD screen opened from Group Master → MENU.
/// Reuses [DepartmentForm] and `MasterScaffold` with independent menu data and state.
class MenuScreen extends ConsumerStatefulWidget {
  const MenuScreen({super.key});

  @override
  ConsumerState<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends ConsumerState<MenuScreen> {
  final TextEditingController _idController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _counterIdController = TextEditingController();
  final TextEditingController _counterNameController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();

  bool _displayOnScreen = true;
  int _colorValue = 0xFFFFFFFF;
  String? _nameError;
  String? _loadedRecordId;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _menuLookupColumns = [
    AppDataColumn(label: 'MENU', flex: 3),
    AppDataColumn(label: 'CODE', width: 72),
  ];

  static const List<AppDataColumn> _counterLookupColumns = [
    AppDataColumn(label: 'COUNTER', flex: 3),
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
        ref.read(menuLookupModeProvider.notifier).open(MenuLookupMode.menus);
      }
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _locationController.dispose();
    _counterIdController.dispose();
    _counterNameController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _populateFromRecord(
    Department? record,
    List<CounterLookupOption> counters,
  ) {
    if (record == null) {
      _idController.clear();
      _nameController.clear();
      _locationController.text = '1';
      _counterIdController.text = '0';
      _counterNameController.text = resolveCounterName(counters, '0');
      _displayOnScreen = true;
      _colorValue = 0xFFFFFFFF;
      _loadedRecordId = null;
      return;
    }

    _idController.text = record.id;
    _nameController.text = record.name;
    _locationController.text = record.displayLocation.toString();
    _counterIdController.text = record.counterId;
    _counterNameController.text =
        resolveCounterName(counters, record.counterId);
    _displayOnScreen = record.displayOnScreen;
    _colorValue = record.colorValue;
    _loadedRecordId = record.id;
  }

  String _nextMenuId(List<Department> records) {
    var maxId = 0;
    for (final record in records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }

  void _clearForNew(
    List<Department> records,
    List<CounterLookupOption> counters,
  ) {
    _idController.text = _nextMenuId(records);
    _nameController.clear();
    _locationController.text = '1';
    _counterIdController.text = '0';
    _counterNameController.text = resolveCounterName(counters, '0');
    _displayOnScreen = true;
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

  void _onAdd(
    List<Department> records,
    List<CounterLookupOption> counters,
  ) {
    if (ref.read(menuModeProvider) != MenuFormMode.view) return;
    ref.read(menuModeProvider.notifier).setMode(MenuFormMode.add);
    setState(() => _clearForNew(records, counters));
    _nameFocusNode.requestFocus();
  }

  void _onEdit(
    List<Department> records,
    List<CounterLookupOption> counters,
  ) {
    if (ref.read(menuModeProvider) != MenuFormMode.view || records.isEmpty) {
      return;
    }
    final selected = ref.read(selectedMenuProvider);
    if (selected == null) return;
    _populateFromRecord(selected, counters);
    setState(() => _nameError = null);
    ref.read(menuModeProvider.notifier).setMode(MenuFormMode.edit);
    _nameFocusNode.requestFocus();
  }

  Future<void> _onSave(List<CounterLookupOption> counters) async {
    final mode = ref.read(menuModeProvider);
    if (mode == MenuFormMode.view) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = 'MENU name is required');
      _nameFocusNode.requestFocus();
      return;
    }

    final record = Department(
      id: _idController.text.trim(),
      name: name,
      displayOnScreen: _displayOnScreen,
      displayLocation: int.tryParse(_locationController.text.trim()) ?? 1,
      colorValue: _colorValue,
      counterId: _counterIdController.text.trim().isEmpty
          ? '0'
          : _counterIdController.text.trim(),
    );

    final isNew = mode == MenuFormMode.add;
    final saved = await ref
        .read(menuListProvider.notifier)
        .saveRecord(record, isNew: isNew);

    if (!mounted) return;
    ref.read(selectedMenuIdProvider.notifier).select(saved.id);
    ref.read(menuModeProvider.notifier).setMode(MenuFormMode.view);
    ref.read(menuLookupModeProvider.notifier).open(MenuLookupMode.menus);
    setState(() {
      _nameError = null;
      _populateFromRecord(saved, counters);
    });
    _showMessage(isNew ? 'Menu added.' : 'Menu updated.');
  }

  Future<void> _onDelete(List<CounterLookupOption> counters) async {
    if (ref.read(menuModeProvider) != MenuFormMode.view) return;
    final selected = ref.read(selectedMenuProvider);
    if (selected == null) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete Menu',
      message: 'Delete "${selected.name}" (Code ${selected.id})?',
      confirmLabel: 'Delete',
    );
    if (!confirmed || !mounted) return;

    await ref.read(menuListProvider.notifier).deleteRecord(selected.id);
    if (!mounted) return;
    final remaining = ref.read(menuListProvider).value ?? const [];
    final nextSelected = remaining.isEmpty ? null : remaining.first;
    ref.read(selectedMenuIdProvider.notifier).select(nextSelected?.id);
    setState(() => _populateFromRecord(nextSelected, counters));
    _showMessage('Menu deleted.');
  }

  void _onCancel(List<CounterLookupOption> counters) {
    if (ref.read(menuModeProvider) == MenuFormMode.view) return;
    ref.read(menuModeProvider.notifier).setMode(MenuFormMode.view);
    final selected = ref.read(selectedMenuProvider);
    setState(() {
      _nameError = null;
      _populateFromRecord(selected, counters);
    });
  }

  void _onExit() {
    if (ref.read(menuLookupModeProvider) != null) {
      ref.read(menuLookupModeProvider.notifier).close();
      return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _onSelectRecord(
    Department record,
    List<CounterLookupOption> counters,
  ) {
    if (ref.read(menuModeProvider) != MenuFormMode.view) return;
    ref.read(selectedMenuIdProvider.notifier).select(record.id);
    setState(() {
      _nameError = null;
      _populateFromRecord(record, counters);
    });
  }

  void _closeLookupIfNarrow() {
    if (MediaQuery.sizeOf(context).width <
        AppSizes.masterLookupDockBreakpoint) {
      ref.read(menuLookupModeProvider.notifier).close();
    }
  }

  Widget _buildLookupPanel({
    required MenuLookupMode? lookupMode,
    required List<Department> records,
    required List<CounterLookupOption> counters,
    required Department? selected,
    required bool isEditing,
  }) {
    if (lookupMode == MenuLookupMode.counters) {
      return LookupPanel(
        title: 'COUNTER LOOK-UP',
        columns: _counterLookupColumns,
        rows: [
          for (final counter in counters)
            AppDataRow(id: counter.id, cells: [counter.name, counter.id]),
        ],
        selectedId: _counterIdController.text.trim(),
        onSelect: (id) {
          if (!isEditing) return;
          setState(() {
            _counterIdController.text = id;
            _counterNameController.text = resolveCounterName(counters, id);
          });
        },
        onConfirm: (_) {
          if (isEditing) {
            ref
                .read(menuLookupModeProvider.notifier)
                .open(MenuLookupMode.menus);
          }
          _closeLookupIfNarrow();
        },
        onClose: () => ref.read(menuLookupModeProvider.notifier).close(),
      );
    }

    return LookupPanel(
      title: 'LOOK-UP',
      columns: _menuLookupColumns,
      rows: [
        for (final menu in records)
          AppDataRow(id: menu.id, cells: [menu.name, menu.id]),
      ],
      selectedId: selected?.id,
      onSelect: (id) {
        final match = records.firstWhere(
          (m) => m.id == id,
          orElse: () => records.first,
        );
        _onSelectRecord(match, counters);
      },
      onConfirm: (_) => _closeLookupIfNarrow(),
      onClose: () => ref.read(menuLookupModeProvider.notifier).close(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recordsAsync = ref.watch(menuListProvider);
    final counters = ref.watch(menuCounterOptionsProvider).value ?? const [];
    final mode = ref.watch(menuModeProvider);
    final lookupMode = ref.watch(menuLookupModeProvider);
    final selected = ref.watch(selectedMenuProvider);

    return recordsAsync.when(
      loading: () => const LoadingState(message: 'Loading menus...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load menu records.',
        onRetry: () => ref.invalidate(menuListProvider),
      ),
      data: (records) {
        final isViewMode = mode == MenuFormMode.view;
        final isEditing = !isViewMode;

        if (isViewMode && _loadedRecordId != selected?.id) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            if (ref.read(menuModeProvider) == MenuFormMode.view) {
              setState(() => _populateFromRecord(selected, counters));
            }
          });
        } else if (isViewMode &&
            selected != null &&
            _counterNameController.text.isEmpty &&
            counters.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            setState(() {
              _counterNameController.text =
                  resolveCounterName(counters, selected.counterId);
            });
          });
        }

        final currentIndex = selected == null
            ? -1
            : records.indexWhere((m) => m.id == selected.id);

        final formBody = records.isEmpty && isViewMode
            ? const EmptyState(
                title: 'No menus yet',
                subtitle: 'Press Add [F5] to create the first menu record.',
                icon: Icons.menu_outlined,
              )
            : DepartmentForm(
                idController: _idController,
                nameController: _nameController,
                locationController: _locationController,
                counterIdController: _counterIdController,
                counterNameController: _counterNameController,
                displayOnScreen: _displayOnScreen,
                colorValue: _colorValue,
                readOnly: isViewMode,
                idReadOnly: mode != MenuFormMode.add,
                nameError: _nameError,
                nameFocusNode: _nameFocusNode,
                onLookupDepartment: () =>
                    ref.read(menuLookupModeProvider.notifier).toggleMenus(),
                onLookupCounter: () => ref
                    .read(menuLookupModeProvider.notifier)
                    .open(MenuLookupMode.counters),
                onNameChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                onDisplayOnScreenChanged: (value) =>
                    setState(() => _displayOnScreen = value),
                onColorChanged: (value) => setState(() => _colorValue = value),
                onCounterIdChanged: (value) {
                  _counterNameController.text =
                      resolveCounterName(counters, value);
                },
              );

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () =>
                ref.read(menuLookupModeProvider.notifier).toggleMenus(),
            MasterShortcuts.add: () => _onAdd(records, counters),
            MasterShortcuts.edit: () => _onEdit(records, counters),
            MasterShortcuts.save: () => _onSave(counters),
            MasterShortcuts.delete: () => _onDelete(counters),
            MasterShortcuts.cancel: () => _onCancel(counters),
            MasterShortcuts.exit: _onExit,
          },
          child: Focus(
            autofocus: true,
            child: MasterScaffold(
              titleIcon: Icons.menu_rounded,
              title: 'Menu Master',
              subtitle: 'Manage Menu',
              formBody: formBody,
              actions: [
                MasterActionButton(
                  icon: Icons.add_circle_rounded,
                  label: 'Add',
                  shortcut: 'F5',
                  variant: MasterActionVariant.add,
                  onPressed: isViewMode ? () => _onAdd(records, counters) : null,
                ),
                MasterActionButton(
                  icon: Icons.edit_rounded,
                  label: 'Edit',
                  shortcut: 'F6',
                  variant: MasterActionVariant.edit,
                  onPressed: isViewMode && records.isNotEmpty
                      ? () => _onEdit(records, counters)
                      : null,
                ),
                MasterActionButton(
                  icon: Icons.save_rounded,
                  label: 'Save',
                  shortcut: 'F12',
                  variant: MasterActionVariant.save,
                  onPressed: isEditing ? () => _onSave(counters) : null,
                ),
                MasterActionButton(
                  icon: Icons.remove_circle_rounded,
                  label: 'Delete',
                  shortcut: 'F7',
                  variant: MasterActionVariant.delete,
                  onPressed: isViewMode && selected != null
                      ? () => _onDelete(counters)
                      : null,
                ),
                MasterActionButton(
                  icon: Icons.close_rounded,
                  label: 'Cancel',
                  shortcut: 'F8',
                  variant: MasterActionVariant.cancel,
                  onPressed: isEditing ? () => _onCancel(counters) : null,
                ),
              ],
              navigator: RecordNavigator(
                enabled: isViewMode && records.isNotEmpty,
                onFirst: currentIndex > 0
                    ? () => _onSelectRecord(records.first, counters)
                    : null,
                onPrev: currentIndex > 0
                    ? () => _onSelectRecord(records[currentIndex - 1], counters)
                    : null,
                onNext: currentIndex >= 0 && currentIndex < records.length - 1
                    ? () => _onSelectRecord(records[currentIndex + 1], counters)
                    : null,
                onLast: currentIndex >= 0 && currentIndex < records.length - 1
                    ? () => _onSelectRecord(records.last, counters)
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
                  ref.read(menuLookupModeProvider.notifier).close(),
              lookupPanel: _buildLookupPanel(
                lookupMode: lookupMode,
                records: records,
                counters: counters,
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
