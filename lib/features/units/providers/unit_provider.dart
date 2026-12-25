import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/unit_item.dart';
import '../../../data/repositories/unit_repository.dart';

enum UnitFormMode { view, add, edit }

final unitRepositoryProvider = Provider<UnitRepository>(
  (ref) => DummyUnitRepository(),
);

class UnitListNotifier extends AsyncNotifier<List<UnitItem>> {
  @override
  Future<List<UnitItem>> build() =>
      ref.watch(unitRepositoryProvider).fetchAll();

  Future<UnitItem> saveRecord(UnitItem unit, {required bool isNew}) async {
    final saved =
        await ref.read(unitRepositoryProvider).save(unit, isNew: isNew);
    final updated = await ref.read(unitRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(unitRepositoryProvider).delete(id);
    final updated = await ref.read(unitRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final unitListProvider =
    AsyncNotifierProvider<UnitListNotifier, List<UnitItem>>(
  UnitListNotifier.new,
);

class UnitModeNotifier extends Notifier<UnitFormMode> {
  @override
  UnitFormMode build() => UnitFormMode.view;

  void setMode(UnitFormMode mode) => state = mode;
}

final unitModeProvider = NotifierProvider<UnitModeNotifier, UnitFormMode>(
  UnitModeNotifier.new,
);

class SelectedUnitIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedUnitIdProvider =
    NotifierProvider<SelectedUnitIdNotifier, String?>(
  SelectedUnitIdNotifier.new,
);

class UnitLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final unitLookupOpenProvider =
    NotifierProvider<UnitLookupOpenNotifier, bool>(
  UnitLookupOpenNotifier.new,
);

/// Currently selected unit, falling back to the first record when available.
final selectedUnitProvider = Provider<UnitItem?>((ref) {
  final list = ref.watch(unitListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedUnitIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (u) => u.id == selectedId,
    orElse: () => list.first,
  );
});
