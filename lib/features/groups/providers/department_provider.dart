import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/department.dart';
import '../../../data/repositories/department_repository.dart';

enum DepartmentFormMode { view, add, edit }

enum DepartmentLookupMode { departments, counters }

final departmentRepositoryProvider = Provider<DepartmentRepository>(
  (ref) => DummyDepartmentRepository(),
);

class DepartmentListNotifier extends AsyncNotifier<List<Department>> {
  @override
  Future<List<Department>> build() =>
      ref.watch(departmentRepositoryProvider).fetchAll();

  Future<Department> saveRecord(
    Department department, {
    required bool isNew,
  }) async {
    final saved = await ref
        .read(departmentRepositoryProvider)
        .save(department, isNew: isNew);
    final updated = await ref.read(departmentRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(departmentRepositoryProvider).delete(id);
    final updated = await ref.read(departmentRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final departmentListProvider =
    AsyncNotifierProvider<DepartmentListNotifier, List<Department>>(
  DepartmentListNotifier.new,
);

final departmentCounterOptionsProvider =
    FutureProvider<List<CounterLookupOption>>(
  (ref) => ref.watch(departmentRepositoryProvider).fetchCounterOptions(),
);

class DepartmentModeNotifier extends Notifier<DepartmentFormMode> {
  @override
  DepartmentFormMode build() => DepartmentFormMode.view;

  void setMode(DepartmentFormMode mode) => state = mode;
}

final departmentModeProvider =
    NotifierProvider<DepartmentModeNotifier, DepartmentFormMode>(
  DepartmentModeNotifier.new,
);

class SelectedDepartmentIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedDepartmentIdProvider =
    NotifierProvider<SelectedDepartmentIdNotifier, String?>(
  SelectedDepartmentIdNotifier.new,
);

class DepartmentLookupModeNotifier extends Notifier<DepartmentLookupMode?> {
  @override
  DepartmentLookupMode? build() => null;

  void open(DepartmentLookupMode mode) => state = mode;

  void toggleDepartments() {
    state = state == DepartmentLookupMode.departments
        ? null
        : DepartmentLookupMode.departments;
  }

  void close() => state = null;
}

final departmentLookupModeProvider =
    NotifierProvider<DepartmentLookupModeNotifier, DepartmentLookupMode?>(
  DepartmentLookupModeNotifier.new,
);

final selectedDepartmentProvider = Provider<Department?>((ref) {
  final list = ref.watch(departmentListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedDepartmentIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (d) => d.id == selectedId,
    orElse: () => list.first,
  );
});

String resolveCounterName(
  List<CounterLookupOption> counters,
  String counterId,
) {
  final trimmed = counterId.trim();
  for (final counter in counters) {
    if (counter.id == trimmed) return counter.name;
  }
  return '';
}
