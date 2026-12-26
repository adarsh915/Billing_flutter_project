import '../models/combo_item.dart';

/// Abstract contract for Combo Item persistence.
abstract class ComboRepository {
  Future<ComboItem> fetchCurrent();

  Future<ComboItem> save(ComboItem combo);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyComboRepository implements ComboRepository {
  DummyComboRepository({
    this.latency = const Duration(milliseconds: 120),
    this.shouldFail = false,
    ComboItem? seed,
  }) : _current = seed ??
            ComboItem(
              id: 'COMBO-1',
              validTill: DateTime.utc(2026, 12, 26),
              lines: const [
                ComboLine(
                  itemCode: 'HEENG',
                  itemName: 'HING JEERA PEANUTS',
                  qty: 1,
                  ratePaise: 17000,
                ),
                ComboLine(
                  itemCode: 'ITM0001',
                  itemName: 'KAJU KATLI #1',
                  qty: 2,
                  ratePaise: 5500,
                ),
              ],
            );

  final Duration latency;
  final bool shouldFail;
  ComboItem _current;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action combo item data.');
    }
  }

  @override
  Future<ComboItem> fetchCurrent() async {
    await _delayAndCheckError('load');
    return _current;
  }

  @override
  Future<ComboItem> save(ComboItem combo) async {
    await _delayAndCheckError('save');
    _current = combo;
    return _current;
  }
}
