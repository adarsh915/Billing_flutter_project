import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/models/group_setup.dart';
import '../../../../../data/repositories/group_setup_repository.dart';

final groupSetupRepositoryProvider = Provider<GroupSetupRepository>(
  (ref) => DummyGroupSetupRepository(),
);

class GroupSetupNotifier extends AsyncNotifier<GroupSetupConfig> {
  @override
  Future<GroupSetupConfig> build() {
    return ref.watch(groupSetupRepositoryProvider).fetchConfig();
  }

  Future<GroupSetupConfig> save(GroupSetupConfig config) async {
    final saved =
        await ref.read(groupSetupRepositoryProvider).saveConfig(config);
    state = AsyncData(saved);
    return saved;
  }
}

final groupSetupNotifierProvider =
    AsyncNotifierProvider<GroupSetupNotifier, GroupSetupConfig>(
  GroupSetupNotifier.new,
);
