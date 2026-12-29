import '../dummy/user_rights_dummy.dart';
import '../models/user_rights.dart';

/// Contract for loading and persisting user access rights.
abstract class UserRightsRepository {
  Future<List<UserAccountSummary>> fetchUsers();
  Future<UserRightsProfile> fetchRights(String userId);
  Future<UserRightsProfile> saveRights(UserRightsProfile profile);
}

/// In-memory dummy implementation with simulated latency and error injection.
class DummyUserRightsRepository implements UserRightsRepository {
  DummyUserRightsRepository({
    this.latency = const Duration(milliseconds: 120),
    this.shouldFail = false,
  }) : _store = UserRightsDummy.initialProfiles();

  final Duration latency;
  final bool shouldFail;
  final Map<String, UserRightsProfile> _store;

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Unable to reach User Rights store');
    }
  }

  @override
  Future<List<UserAccountSummary>> fetchUsers() async {
    await _delay();
    return UserRightsDummy.users;
  }

  @override
  Future<UserRightsProfile> fetchRights(String userId) async {
    await _delay();
    return _store[userId] ?? _store.values.first;
  }

  @override
  Future<UserRightsProfile> saveRights(UserRightsProfile profile) async {
    await _delay();
    final saved = profile.copyWith(updatedAtUtc: DateTime.now().toUtc());
    _store[saved.userId] = saved;
    return saved;
  }
}
