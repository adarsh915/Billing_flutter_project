import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/floor.dart';
import '../../../data/repositories/floor_repository.dart';

enum FloorFormMode { view, add, edit }

final floorRepositoryProvider = Provider<FloorRepository>(
  (ref) => DummyFloorRepository(),
);

class FloorListNotifier extends AsyncNotifier<List<Floor>> {
  @override
  Future<List<Floor>> build() =>
      ref.watch(floorRepositoryProvider).fetchAll();

  Future<Floor> saveRecord(Floor floor, {required bool isNew}) async {
    final saved =
        await ref.read(floorRepositoryProvider).save(floor, isNew: isNew);
    final updated = await ref.read(floorRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(floorRepositoryProvider).delete(id);
    final updated = await ref.read(floorRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final floorListProvider =
    AsyncNotifierProvider<FloorListNotifier, List<Floor>>(
  FloorListNotifier.new,
);

class FloorModeNotifier extends Notifier<FloorFormMode> {
  @override
  FloorFormMode build() => FloorFormMode.view;

  void setMode(FloorFormMode mode) => state = mode;
}

final floorModeProvider = NotifierProvider<FloorModeNotifier, FloorFormMode>(
  FloorModeNotifier.new,
);

class SelectedFloorIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedFloorIdProvider =
    NotifierProvider<SelectedFloorIdNotifier, String?>(
  SelectedFloorIdNotifier.new,
);

class FloorLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final floorLookupOpenProvider =
    NotifierProvider<FloorLookupOpenNotifier, bool>(
  FloorLookupOpenNotifier.new,
);

/// Currently selected floor, falling back to the first record when available.
final selectedFloorProvider = Provider<Floor?>((ref) {
  final list = ref.watch(floorListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedFloorIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (f) => f.id == selectedId,
    orElse: () => list.first,
  );
});
