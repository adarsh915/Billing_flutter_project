import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/branch.dart';
import '../../../data/repositories/branch_repository.dart';

enum BranchFormMode { view, add, edit }

final branchRepositoryProvider = Provider<BranchRepository>(
  (ref) => DummyBranchRepository(),
);

class BranchListNotifier extends AsyncNotifier<List<Branch>> {
  @override
  Future<List<Branch>> build() =>
      ref.watch(branchRepositoryProvider).fetchAll();

  Future<Branch> saveRecord(Branch branch, {required bool isNew}) async {
    final saved =
        await ref.read(branchRepositoryProvider).save(branch, isNew: isNew);
    final updated = await ref.read(branchRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(branchRepositoryProvider).delete(id);
    final updated = await ref.read(branchRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final branchListProvider =
    AsyncNotifierProvider<BranchListNotifier, List<Branch>>(
  BranchListNotifier.new,
);

class BranchModeNotifier extends Notifier<BranchFormMode> {
  @override
  BranchFormMode build() => BranchFormMode.view;

  void setMode(BranchFormMode mode) => state = mode;
}

final branchModeProvider =
    NotifierProvider<BranchModeNotifier, BranchFormMode>(
  BranchModeNotifier.new,
);

class SelectedBranchIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedBranchIdProvider =
    NotifierProvider<SelectedBranchIdNotifier, String?>(
  SelectedBranchIdNotifier.new,
);

class BranchLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final branchLookupOpenProvider =
    NotifierProvider<BranchLookupOpenNotifier, bool>(
  BranchLookupOpenNotifier.new,
);

/// Currently selected branch, falling back to the first record when available.
final selectedBranchProvider = Provider<Branch?>((ref) {
  final list = ref.watch(branchListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedBranchIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (b) => b.id == selectedId,
    orElse: () => list.first,
  );
});
