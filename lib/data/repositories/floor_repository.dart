import '../dummy/floor_dummy.dart';
import '../models/floor.dart';

/// Abstract contract for Floor Master CRUD operations.
abstract class FloorRepository {
  Future<List<Floor>> fetchAll();

  Future<Floor> save(Floor floor, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyFloorRepository implements FloorRepository {
  DummyFloorRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<Floor>? seed,
  }) : _records = List<Floor>.from(seed ?? initialFloorsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<Floor> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action floor records.');
    }
  }

  @override
  Future<List<Floor>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<Floor>.unmodifiable(_records);
  }

  @override
  Future<Floor> save(Floor floor, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          floor.id.trim().isEmpty ? _nextNumericId() : floor.id.trim();
      final created = floor.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((f) => f.id == floor.id);
    if (index == -1) {
      _records.add(floor);
    } else {
      _records[index] = floor;
    }
    return floor;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((f) => f.id == id);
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
