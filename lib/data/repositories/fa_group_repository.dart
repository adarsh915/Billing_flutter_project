import '../dummy/fa_group_dummy.dart';
import '../models/fa_group.dart';

/// Abstract contract for FA Group Master CRUD operations.
abstract class FaGroupRepository {
  Future<List<FaGroup>> fetchAll();

  Future<FaGroup> save(FaGroup group, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyFaGroupRepository implements FaGroupRepository {
  DummyFaGroupRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<FaGroup>? seed,
  }) : _records = List<FaGroup>.from(seed ?? initialFaGroupsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<FaGroup> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action FA group records.');
    }
  }

  @override
  Future<List<FaGroup>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<FaGroup>.unmodifiable(_records);
  }

  @override
  Future<FaGroup> save(FaGroup group, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          group.id.trim().isEmpty ? _nextNumericId() : group.id.trim();
      final created = group.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((g) => g.id == group.id);
    if (index == -1) {
      _records.add(group);
    } else {
      _records[index] = group;
    }
    return group;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((g) => g.id == id);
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
