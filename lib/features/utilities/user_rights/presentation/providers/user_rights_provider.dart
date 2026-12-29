import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/models/user_rights.dart';
import '../../../../../data/repositories/user_rights_repository.dart';

final userRightsRepositoryProvider = Provider<UserRightsRepository>(
  (ref) => DummyUserRightsRepository(),
);

final userRightsUsersProvider = FutureProvider<List<UserAccountSummary>>(
  (ref) => ref.watch(userRightsRepositoryProvider).fetchUsers(),
);

class SelectedUserRightsIdNotifier extends Notifier<String> {
  @override
  String build() => 'USR_ADMIN';

  void select(String userId) => state = userId;
}

final selectedUserRightsIdProvider =
    NotifierProvider<SelectedUserRightsIdNotifier, String>(
  SelectedUserRightsIdNotifier.new,
);

class UserRightsNotifier extends AsyncNotifier<UserRightsProfile> {
  @override
  Future<UserRightsProfile> build() {
    final userId = ref.watch(selectedUserRightsIdProvider);
    return ref.watch(userRightsRepositoryProvider).fetchRights(userId);
  }

  Future<UserRightsProfile> save(UserRightsProfile profile) async {
    final saved =
        await ref.read(userRightsRepositoryProvider).saveRights(profile);
    state = AsyncData(saved);
    return saved;
  }
}

final userRightsProvider =
    AsyncNotifierProvider<UserRightsNotifier, UserRightsProfile>(
  UserRightsNotifier.new,
);
