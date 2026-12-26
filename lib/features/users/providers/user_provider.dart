import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/pos_user.dart';
import '../../../data/repositories/user_repository.dart';

enum UserFormMode { view, add, edit }

enum UserLookupMode { users, branches }

final userRepositoryProvider = Provider<UserRepository>(
  (ref) => DummyUserRepository(),
);

class UserListNotifier extends AsyncNotifier<List<PosUser>> {
  @override
  Future<List<PosUser>> build() =>
      ref.watch(userRepositoryProvider).fetchAll();

  Future<PosUser> saveRecord(PosUser user, {required bool isNew}) async {
    final saved =
        await ref.read(userRepositoryProvider).save(user, isNew: isNew);
    final updated = await ref.read(userRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(userRepositoryProvider).delete(id);
    final updated = await ref.read(userRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final userListProvider =
    AsyncNotifierProvider<UserListNotifier, List<PosUser>>(
  UserListNotifier.new,
);

final userBranchOptionsProvider = FutureProvider<List<BranchLookupOption>>(
  (ref) => ref.watch(userRepositoryProvider).fetchBranchOptions(),
);

class UserModeNotifier extends Notifier<UserFormMode> {
  @override
  UserFormMode build() => UserFormMode.view;

  void setMode(UserFormMode mode) => state = mode;
}

final userModeProvider = NotifierProvider<UserModeNotifier, UserFormMode>(
  UserModeNotifier.new,
);

class SelectedUserIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedUserIdProvider =
    NotifierProvider<SelectedUserIdNotifier, String?>(
  SelectedUserIdNotifier.new,
);

class UserLookupModeNotifier extends Notifier<UserLookupMode?> {
  @override
  UserLookupMode? build() => null;

  void open(UserLookupMode mode) => state = mode;

  void toggleUsers() {
    state = state == UserLookupMode.users ? null : UserLookupMode.users;
  }

  void close() => state = null;
}

final userLookupModeProvider =
    NotifierProvider<UserLookupModeNotifier, UserLookupMode?>(
  UserLookupModeNotifier.new,
);

final selectedUserProvider = Provider<PosUser?>((ref) {
  final list = ref.watch(userListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedUserIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (u) => u.id == selectedId,
    orElse: () => list.first,
  );
});

String resolveBranchName(List<BranchLookupOption> branches, String branchId) {
  final trimmed = branchId.trim();
  for (final branch in branches) {
    if (branch.id == trimmed) return branch.name;
  }
  return '';
}
