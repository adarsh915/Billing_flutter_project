import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/hardware/database_file_picker.dart';
import '../../../../../data/models/import_database.dart';
import '../../../../../data/repositories/import_database_repository.dart';

final databaseFilePickerProvider = Provider<DatabaseFilePicker>(
  (ref) => createPlatformDatabaseFilePicker(),
);

final importDatabaseRepositoryProvider = Provider<ImportDatabaseRepository>(
  (ref) => DummyImportDatabaseRepository(),
);

final importMdbPresetsProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(importDatabaseRepositoryProvider).fetchAvailableMdbFiles(),
);

class ImportDatabaseExecutionNotifier
    extends AsyncNotifier<DatabaseImportSummary?> {
  @override
  Future<DatabaseImportSummary?> build() async => null;

  Future<DatabaseImportSummary> runImport(DatabaseImportConfig config) async {
    state = const AsyncLoading();
    final repo = ref.read(importDatabaseRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.runImport(config));
    state = result;
    if (result.hasValue && result.value != null) {
      return result.value!;
    }
    throw result.error ?? StateError('Database import failed');
  }

  void clear() {
    state = const AsyncData(null);
  }
}

final importDatabaseExecutionProvider =
    AsyncNotifierProvider<
      ImportDatabaseExecutionNotifier,
      DatabaseImportSummary?
    >(ImportDatabaseExecutionNotifier.new);
