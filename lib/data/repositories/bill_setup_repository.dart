import '../dummy/bill_setup_dummy.dart';
import '../models/bill_setup.dart';

/// Abstract repository for Bill Setup configuration (swappable with .NET API later).
abstract class BillSetupRepository {
  Future<List<String>> fetchCompanies();

  Future<List<String>> fetchLanguageFonts();

  Future<List<String>> fetchBackgroundPresets();

  Future<BillSetup> fetchSetup(String companyName);

  Future<BillSetup> saveSetup(BillSetup setup);
}

/// Dummy in-memory repository with configurable latency and failure flags.
class DummyBillSetupRepository implements BillSetupRepository {
  DummyBillSetupRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    Map<String, BillSetup>? seed,
  }) : _store = Map<String, BillSetup>.from(seed ?? initialBillSetupsDummy);

  final Duration latency;
  final bool shouldFail;
  final Map<String, BillSetup> _store;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action bill setup.');
    }
  }

  @override
  Future<List<String>> fetchCompanies() async {
    await _delayAndCheckError('load companies for');
    return List<String>.unmodifiable(_store.keys);
  }

  @override
  Future<List<String>> fetchLanguageFonts() async => billSetupLanguageFontsDummy;

  @override
  Future<List<String>> fetchBackgroundPresets() async =>
      billSetupBackgroundPresetsDummy;

  @override
  Future<BillSetup> fetchSetup(String companyName) async {
    await _delayAndCheckError('load');
    return _store[companyName] ?? _store.values.first;
  }

  @override
  Future<BillSetup> saveSetup(BillSetup setup) async {
    await _delayAndCheckError('save');
    _store[setup.companyName] = setup;
    return setup;
  }
}
