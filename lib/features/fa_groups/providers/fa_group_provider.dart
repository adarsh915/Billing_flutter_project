import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/fa_group.dart';
import '../../../data/repositories/fa_group_repository.dart';

enum FaGroupFormMode { view, add, edit }

final faGroupRepositoryProvider = Provider<FaGroupRepository>(
  (ref) => DummyFaGroupRepository(),
);

class FaGroupListNotifier extends AsyncNotifier<List<FaGroup>> {
  @override
  Future<List<FaGroup>> build() =>
      ref.watch(faGroupRepositoryProvider).fetchAll();

  Future<FaGroup> saveRecord(FaGroup group, {required bool isNew}) async {
    final saved =
        await ref.read(faGroupRepositoryProvider).save(group, isNew: isNew);
    final updated = await ref.read(faGroupRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(faGroupRepositoryProvider).delete(id);
    final updated = await ref.read(faGroupRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final faGroupListProvider =
    AsyncNotifierProvider<FaGroupListNotifier, List<FaGroup>>(
  FaGroupListNotifier.new,
);

class FaGroupModeNotifier extends Notifier<FaGroupFormMode> {
  @override
  FaGroupFormMode build() => FaGroupFormMode.view;

  void setMode(FaGroupFormMode mode) => state = mode;
}

final faGroupModeProvider =
    NotifierProvider<FaGroupModeNotifier, FaGroupFormMode>(
  FaGroupModeNotifier.new,
);

class SelectedFaGroupIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedFaGroupIdProvider =
    NotifierProvider<SelectedFaGroupIdNotifier, String?>(
  SelectedFaGroupIdNotifier.new,
);

class FaGroupLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final faGroupLookupOpenProvider =
    NotifierProvider<FaGroupLookupOpenNotifier, bool>(
  FaGroupLookupOpenNotifier.new,
);

/// Currently selected FA Group, falling back to the first record when available.
final selectedFaGroupProvider = Provider<FaGroup?>((ref) {
  final list = ref.watch(faGroupListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedFaGroupIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (g) => g.id == selectedId,
    orElse: () => list.first,
  );
});
