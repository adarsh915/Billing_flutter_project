import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/models/bill_setup.dart';
import '../../../../../data/repositories/bill_setup_repository.dart';

final billSetupRepositoryProvider = Provider<BillSetupRepository>(
  (ref) => DummyBillSetupRepository(),
);

final billSetupCompaniesProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(billSetupRepositoryProvider).fetchCompanies(),
);

final billSetupLanguageFontsProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(billSetupRepositoryProvider).fetchLanguageFonts(),
);

final billSetupBackgroundPresetsProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(billSetupRepositoryProvider).fetchBackgroundPresets(),
);

class SelectedBillSetupCompanyNotifier extends Notifier<String> {
  @override
  String build() => 'BRIJ BHOG MISTHAN BHANDAR';

  void select(String companyName) => state = companyName;
}

final selectedBillSetupCompanyProvider =
    NotifierProvider<SelectedBillSetupCompanyNotifier, String>(
  SelectedBillSetupCompanyNotifier.new,
);

class BillSetupNotifier extends AsyncNotifier<BillSetup> {
  @override
  Future<BillSetup> build() {
    final company = ref.watch(selectedBillSetupCompanyProvider);
    return ref.watch(billSetupRepositoryProvider).fetchSetup(company);
  }

  Future<BillSetup> save(BillSetup setup) async {
    final saved =
        await ref.read(billSetupRepositoryProvider).saveSetup(setup);
    state = AsyncData(saved);
    return saved;
  }
}

final billSetupProvider =
    AsyncNotifierProvider<BillSetupNotifier, BillSetup>(
  BillSetupNotifier.new,
);
