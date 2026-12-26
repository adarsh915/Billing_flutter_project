import '../dummy/item_dummy.dart';
import '../models/pos_item.dart';

/// Abstract contract for Item Master CRUD operations.
abstract class ItemRepository {
  Future<List<PosItem>> fetchAll();

  Future<PosItem> save(PosItem item, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository backed by 500+ generated items for performance testing.
class DummyItemRepository implements ItemRepository {
  DummyItemRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<PosItem>? seed,
  }) : _records = List<PosItem>.from(seed ?? generateDummyItems());

  final Duration latency;
  final bool shouldFail;
  final List<PosItem> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action item records.');
    }
  }

  @override
  Future<List<PosItem>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<PosItem>.unmodifiable(_records);
  }

  @override
  Future<PosItem> save(PosItem item, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          item.id.trim().isEmpty ? _nextCode() : item.id.trim().toUpperCase();
      final created = item.copyWith(id: assignedId);
      _records.insert(0, created);
      return created;
    }

    final index = _records.indexWhere((e) => e.id == item.id);
    if (index == -1) {
      _records.insert(0, item);
    } else {
      _records[index] = item;
    }
    return item;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((e) => e.id == id);
  }

  String _nextCode() {
    var index = _records.length + 1;
    while (_records.any((e) => e.id == 'ITM${index.toString().padLeft(4, '0')}')) {
      index++;
    }
    return 'ITM${index.toString().padLeft(4, '0')}';
  }
}
