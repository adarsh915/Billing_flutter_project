import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/modifier.dart';
import '../../../data/repositories/modifier_repository.dart';

enum ModifierFormMode { view, add, edit }

final modifierRepositoryProvider = Provider<ModifierRepository>(
  (ref) => DummyModifierRepository(),
);

class ModifierListNotifier extends AsyncNotifier<List<Modifier>> {
  @override
  Future<List<Modifier>> build() =>
      ref.watch(modifierRepositoryProvider).fetchAll();

  Future<Modifier> saveRecord(Modifier modifier, {required bool isNew}) async {
    final saved =
        await ref.read(modifierRepositoryProvider).save(modifier, isNew: isNew);
    final updated = await ref.read(modifierRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(modifierRepositoryProvider).delete(id);
    final updated = await ref.read(modifierRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final modifierListProvider =
    AsyncNotifierProvider<ModifierListNotifier, List<Modifier>>(
  ModifierListNotifier.new,
);

class ModifierModeNotifier extends Notifier<ModifierFormMode> {
  @override
  ModifierFormMode build() => ModifierFormMode.view;

  void setMode(ModifierFormMode mode) => state = mode;
}

final modifierModeProvider =
    NotifierProvider<ModifierModeNotifier, ModifierFormMode>(
  ModifierModeNotifier.new,
);

class SelectedModifierIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedModifierIdProvider =
    NotifierProvider<SelectedModifierIdNotifier, String?>(
  SelectedModifierIdNotifier.new,
);

class ModifierLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final modifierLookupOpenProvider =
    NotifierProvider<ModifierLookupOpenNotifier, bool>(
  ModifierLookupOpenNotifier.new,
);

/// Currently selected modifier, falling back to the first record when available.
final selectedModifierProvider = Provider<Modifier?>((ref) {
  final list = ref.watch(modifierListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedModifierIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (m) => m.id == selectedId,
    orElse: () => list.first,
  );
});
