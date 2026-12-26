import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/dummy/menu_dummy.dart';
import '../../../data/models/department.dart';
import '../../../data/repositories/department_repository.dart';

enum MenuFormMode { view, add, edit }

enum MenuLookupMode { menus, counters }

/// Separate repository instance backed by [initialMenusDummy] so Menu Master and
/// Department Master never share mutable dummy state.
final menuRepositoryProvider = Provider<DepartmentRepository>(
  (ref) => DummyDepartmentRepository(seed: initialMenusDummy),
);

class MenuListNotifier extends AsyncNotifier<List<Department>> {
  @override
  Future<List<Department>> build() =>
      ref.watch(menuRepositoryProvider).fetchAll();

  Future<Department> saveRecord(
    Department menu, {
    required bool isNew,
  }) async {
    final saved =
        await ref.read(menuRepositoryProvider).save(menu, isNew: isNew);
    final updated = await ref.read(menuRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(menuRepositoryProvider).delete(id);
    final updated = await ref.read(menuRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final menuListProvider =
    AsyncNotifierProvider<MenuListNotifier, List<Department>>(
  MenuListNotifier.new,
);

final menuCounterOptionsProvider = FutureProvider<List<CounterLookupOption>>(
  (ref) => ref.watch(menuRepositoryProvider).fetchCounterOptions(),
);

class MenuModeNotifier extends Notifier<MenuFormMode> {
  @override
  MenuFormMode build() => MenuFormMode.view;

  void setMode(MenuFormMode mode) => state = mode;
}

final menuModeProvider = NotifierProvider<MenuModeNotifier, MenuFormMode>(
  MenuModeNotifier.new,
);

class SelectedMenuIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedMenuIdProvider =
    NotifierProvider<SelectedMenuIdNotifier, String?>(
  SelectedMenuIdNotifier.new,
);

class MenuLookupModeNotifier extends Notifier<MenuLookupMode?> {
  @override
  MenuLookupMode? build() => null;

  void open(MenuLookupMode mode) => state = mode;

  void toggleMenus() {
    state = state == MenuLookupMode.menus ? null : MenuLookupMode.menus;
  }

  void close() => state = null;
}

final menuLookupModeProvider =
    NotifierProvider<MenuLookupModeNotifier, MenuLookupMode?>(
  MenuLookupModeNotifier.new,
);

final selectedMenuProvider = Provider<Department?>((ref) {
  final list = ref.watch(menuListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedMenuIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (m) => m.id == selectedId,
    orElse: () => list.first,
  );
});
