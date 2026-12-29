import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/hardware/database_file_picker.dart';
import '../../../../../data/models/import_master.dart';
import '../../../../../data/repositories/import_master_repository.dart';

final importMasterFilePickerProvider = Provider<DatabaseFilePicker>(
  (ref) => createPlatformDatabaseFilePicker(),
);

final importMasterRepositoryProvider = Provider<ImportMasterRepository>(
  (ref) => DummyImportMasterRepository(),
);

class ImportMasterNotifier extends AsyncNotifier<ImportMasterPreview?> {
  @override
  Future<ImportMasterPreview?> build() async => null;

  Future<ImportMasterPreview> loadPreview(
    ImportMasterMode mode,
    String filePath,
  ) async {
    state = const AsyncLoading();
    final repo = ref.read(importMasterRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.loadPreview(mode, filePath));
    state = result;
    if (result.hasValue && result.value != null) {
      return result.value!;
    }
    throw result.error ?? StateError('Unable to load master sheet');
  }

  Future<ImportMasterResult> importPreview({
    required ImportMasterPreview preview,
    required bool updateStock,
    required bool deletePreviousMaster,
  }) async {
    state = const AsyncLoading();
    final repo = ref.read(importMasterRepositoryProvider);
    final result = await AsyncValue.guard(
      () => repo.importMaster(
        preview: preview,
        updateStock: updateStock,
        deletePreviousMaster: deletePreviousMaster,
      ),
    );
    if (result.hasValue && result.value != null) {
      state = AsyncData(preview);
      return result.value!;
    }
    state = AsyncError(
      result.error ?? StateError('Unable to import master records'),
      result.stackTrace ?? StackTrace.current,
    );
    throw result.error ?? StateError('Unable to import master records');
  }

  void clear() {
    state = const AsyncData(null);
  }
}

final importMasterNotifierProvider =
    AsyncNotifierProvider<ImportMasterNotifier, ImportMasterPreview?>(
  ImportMasterNotifier.new,
);
