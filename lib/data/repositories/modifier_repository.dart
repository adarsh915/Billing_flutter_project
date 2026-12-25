import '../dummy/modifier_dummy.dart';
import '../models/modifier.dart';

/// Abstract contract for Modifier Master CRUD operations.
abstract class ModifierRepository {
  Future<List<Modifier>> fetchAll();

  Future<Modifier> save(Modifier modifier, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyModifierRepository implements ModifierRepository {
  DummyModifierRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<Modifier>? seed,
  }) : _records = List<Modifier>.from(seed ?? initialModifiersDummy);

  final Duration latency;
  final bool shouldFail;
  final List<Modifier> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action modifier records.');
    }
  }

  @override
  Future<List<Modifier>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<Modifier>.unmodifiable(_records);
  }

  @override
  Future<Modifier> save(Modifier modifier, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          modifier.id.trim().isEmpty ? _nextNumericId() : modifier.id.trim();
      final created = modifier.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((m) => m.id == modifier.id);
    if (index == -1) {
      _records.add(modifier);
    } else {
      _records[index] = modifier;
    }
    return modifier;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((m) => m.id == id);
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
