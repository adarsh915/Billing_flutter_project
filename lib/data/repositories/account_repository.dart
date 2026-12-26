import '../dummy/account_dummy.dart';
import '../models/account.dart';

/// Abstract contract for Account Master CRUD operations.
abstract class AccountRepository {
  Future<List<Account>> fetchAll();

  Future<Account> save(Account account, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyAccountRepository implements AccountRepository {
  DummyAccountRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<Account>? seed,
  }) : _records = List<Account>.from(seed ?? initialAccountsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<Account> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action account records.');
    }
  }

  @override
  Future<List<Account>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<Account>.unmodifiable(_records);
  }

  @override
  Future<Account> save(Account account, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          account.id.trim().isEmpty ? _nextNumericId() : account.id.trim();
      final created = account.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((a) => a.id == account.id);
    if (index == -1) {
      _records.add(account);
    } else {
      _records[index] = account;
    }
    return account;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((a) => a.id == id);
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
