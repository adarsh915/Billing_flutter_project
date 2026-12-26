import '../dummy/random_item_dummy.dart';
import '../models/random_item.dart';

/// Abstract contract so switching to a real backend only touches this layer.
abstract class RandomItemRepository {
  Future<List<RandomItemLine>> fetchAll();
  Future<List<RandomItemLine>> saveAll(List<RandomItemLine> lines);
}

class DummyRandomItemRepository implements RandomItemRepository {
  DummyRandomItemRepository({
    this.latency = const Duration(milliseconds: 180),
    this.shouldFail = false,
  });

  final Duration latency;
  final bool shouldFail;

  List<RandomItemLine> _lines = List<RandomItemLine>.from(
    RandomItemDummy.initialLines,
  );

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw Exception('Failed to load random items.');
    }
  }

  @override
  Future<List<RandomItemLine>> fetchAll() async {
    await _delay();
    return List<RandomItemLine>.unmodifiable(_lines);
  }

  @override
  Future<List<RandomItemLine>> saveAll(List<RandomItemLine> lines) async {
    await _delay();
    _lines = List<RandomItemLine>.from(lines);
    return List<RandomItemLine>.unmodifiable(_lines);
  }
}
