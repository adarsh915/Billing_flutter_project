import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/models/update_tax.dart';
import '../../../../../data/repositories/update_tax_repository.dart';

final updateTaxRepositoryProvider = Provider<UpdateTaxRepository>(
  (ref) => DummyUpdateTaxRepository(),
);

class UpdateTaxNotifier extends AsyncNotifier<UpdateTaxSummary?> {
  @override
  Future<UpdateTaxSummary?> build() async => null;

  Future<UpdateTaxSummary> proceed(UpdateTaxRequest request) async {
    state = const AsyncLoading();
    final repo = ref.read(updateTaxRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.proceed(request));
    state = result;
    if (result.hasValue && result.value != null) {
      return result.value!;
    }
    throw result.error ?? StateError('Update Tax operation failed');
  }

  void clear() {
    state = const AsyncData(null);
  }
}

final updateTaxNotifierProvider =
    AsyncNotifierProvider<UpdateTaxNotifier, UpdateTaxSummary?>(
  UpdateTaxNotifier.new,
);
