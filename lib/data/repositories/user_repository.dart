import '../dummy/user_dummy.dart';
import '../models/pos_user.dart';

/// Abstract contract for User Master CRUD and branch lookup operations.
abstract class UserRepository {
  Future<List<PosUser>> fetchAll();

  Future<List<BranchLookupOption>> fetchBranchOptions();

  Future<PosUser> save(PosUser user, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyUserRepository implements UserRepository {
  DummyUserRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<PosUser>? seed,
  }) : _records = List<PosUser>.from(seed ?? initialUsersDummy);

  final Duration latency;
  final bool shouldFail;
  final List<PosUser> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action user records.');
    }
  }

  @override
  Future<List<PosUser>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<PosUser>.unmodifiable(_records);
  }

  @override
  Future<List<BranchLookupOption>> fetchBranchOptions() async {
    await _delayAndCheckError('load branches for');
    return userBranchOptionsDummy;
  }

  @override
  Future<PosUser> save(PosUser user, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          user.id.trim().isEmpty ? _nextNumericId() : user.id.trim();
      final created = user.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((u) => u.id == user.id);
    if (index == -1) {
      _records.add(user);
    } else {
      _records[index] = user;
    }
    return user;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((u) => u.id == id);
  }

  String _nextNumericId() {
    var maxId = 0;
    for (final record in _records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }
}
