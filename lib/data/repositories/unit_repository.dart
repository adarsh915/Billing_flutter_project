import '../dummy/unit_dummy.dart';
import '../models/unit_item.dart';

/// Abstract contract for Unit Master CRUD operations.
abstract class UnitRepository {
  Future<List<UnitItem>> fetchAll();

  Future<UnitItem> save(UnitItem unit, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyUnitRepository implements UnitRepository {
  DummyUnitRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<UnitItem>? seed,
  }) : _records = List<UnitItem>.from(seed ?? initialUnitsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<UnitItem> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action unit records.');
    }
  }

  @override
  Future<List<UnitItem>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<UnitItem>.unmodifiable(_records);
  }

  @override
  Future<UnitItem> save(UnitItem unit, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          unit.id.trim().isEmpty ? _nextNumericId() : unit.id.trim();
      final created = unit.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((u) => u.id == unit.id);
    if (index == -1) {
      _records.add(unit);
    } else {
      _records[index] = unit;
    }
    return unit;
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
