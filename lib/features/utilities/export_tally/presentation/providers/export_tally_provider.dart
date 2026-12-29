import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/models/export_tally.dart';
import '../../../../../data/repositories/export_tally_repository.dart';

final exportTallyRepositoryProvider = Provider<ExportTallyRepository>(
  (ref) => DummyExportTallyRepository(),
);

final exportTallyCustomersProvider = FutureProvider<List<TallyCustomerAccount>>(
  (ref) => ref.watch(exportTallyRepositoryProvider).fetchCustomers(),
);

class ExportTallyNotifier extends AsyncNotifier<TallyExportResult?> {
  @override
  Future<TallyExportResult?> build() async => null;

  Future<TallyExportResult> generate(TallyExportRequest request) async {
    state = const AsyncLoading();
    final repo = ref.read(exportTallyRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.generateExport(request));
    state = result;
    if (result.hasValue && result.value != null) {
      return result.value!;
    }
    throw result.error ?? StateError('Export to Tally failed');
  }

  void clear() {
    state = const AsyncData(null);
  }
}

final exportTallyNotifierProvider =
    AsyncNotifierProvider<ExportTallyNotifier, TallyExportResult?>(
  ExportTallyNotifier.new,
);
