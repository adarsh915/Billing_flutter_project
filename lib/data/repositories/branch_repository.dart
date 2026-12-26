import '../dummy/branch_dummy.dart';
import '../models/branch.dart';

/// Abstract contract for Branch Master CRUD operations.
abstract class BranchRepository {
  Future<List<Branch>> fetchAll();

  Future<Branch> save(Branch branch, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyBranchRepository implements BranchRepository {
  DummyBranchRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<Branch>? seed,
  }) : _records = List<Branch>.from(seed ?? initialBranchesDummy);

  final Duration latency;
  final bool shouldFail;
  final List<Branch> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action branch records.');
    }
  }

  @override
  Future<List<Branch>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<Branch>.unmodifiable(_records);
  }

  @override
  Future<Branch> save(Branch branch, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          branch.id.trim().isEmpty ? _nextNumericId() : branch.id.trim();
      final created = branch.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((b) => b.id == branch.id);
    if (index == -1) {
      _records.add(branch);
    } else {
      _records[index] = branch;
    }
    return branch;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((b) => b.id == id);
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
