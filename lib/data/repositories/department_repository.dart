import '../dummy/department_dummy.dart';
import '../models/department.dart';

/// Abstract contract for Department Master CRUD and counter lookup operations.
abstract class DepartmentRepository {
  Future<List<Department>> fetchAll();

  Future<List<CounterLookupOption>> fetchCounterOptions();

  Future<Department> save(Department department, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyDepartmentRepository implements DepartmentRepository {
  DummyDepartmentRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<Department>? seed,
  }) : _records = List<Department>.from(seed ?? initialDepartmentsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<Department> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action department records.');
    }
  }

  @override
  Future<List<Department>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<Department>.unmodifiable(_records);
  }

  @override
  Future<List<CounterLookupOption>> fetchCounterOptions() async {
    await _delayAndCheckError('load counters for');
    return departmentCountersDummy;
  }

  @override
  Future<Department> save(Department department, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId = department.id.trim().isEmpty
          ? _nextNumericId()
          : department.id.trim();
      final created = department.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((d) => d.id == department.id);
    if (index == -1) {
      _records.add(department);
    } else {
      _records[index] = department;
    }
    return department;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((d) => d.id == id);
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
