import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/hardware/database_file_picker.dart';
import '../../../../../data/models/import_sale.dart';
import '../../../../../data/repositories/import_sale_repository.dart';

final importSaleFilePickerProvider = Provider<DatabaseFilePicker>(
  (ref) => createPlatformDatabaseFilePicker(),
);

final importSaleRepositoryProvider = Provider<ImportSaleRepository>(
  (ref) => DummyImportSaleRepository(),
);

final importSaleSamplesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(importSaleRepositoryProvider).fetchSampleFiles(),
);

class ImportSaleNotifier extends AsyncNotifier<List<ImportSaleRow>> {
  @override
  Future<List<ImportSaleRow>> build() async => const [];

  Future<List<ImportSaleRow>> loadPreview(String filePath) async {
    state = const AsyncLoading();
    final repo = ref.read(importSaleRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.loadPreview(filePath));
    state = result;
    if (result.hasValue && result.value != null) {
      return result.value!;
    }
    throw result.error ?? StateError('Unable to load sale preview');
  }

  Future<ImportSaleResult> importRows(String filePath) async {
    final currentRows = state.value ?? const <ImportSaleRow>[];
    state = const AsyncLoading();
    final repo = ref.read(importSaleRepositoryProvider);
    final result = await AsyncValue.guard(
      () => repo.importSales(filePath, currentRows),
    );
    if (result.hasValue && result.value != null) {
      state = AsyncData(result.value!.rows);
      return result.value!;
    }
    state = AsyncError(
      result.error ?? StateError('Unable to import sale rows'),
      result.stackTrace ?? StackTrace.current,
    );
    throw result.error ?? StateError('Unable to import sale rows');
  }

  void clear() {
    state = const AsyncData([]);
  }
}

final importSaleNotifierProvider =
    AsyncNotifierProvider<ImportSaleNotifier, List<ImportSaleRow>>(
  ImportSaleNotifier.new,
);
