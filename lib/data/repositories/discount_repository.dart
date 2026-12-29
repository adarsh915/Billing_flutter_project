import '../dummy/discount_dummy.dart';
import '../models/discount.dart';

/// Abstract contract for Discount Master CRUD operations.
abstract class DiscountRepository {
  Future<List<DiscountRule>> fetchAll();

  Future<DiscountRule> save(DiscountRule rule, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyDiscountRepository implements DiscountRepository {
  DummyDiscountRepository({
    this.latency = const Duration(milliseconds: 160),
    this.shouldFail = false,
    List<DiscountRule>? seed,
  }) : _records = List<DiscountRule>.from(seed ?? initialDiscountsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<DiscountRule> _records;

  Future<void> _delay(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action discount records.');
    }
  }

  @override
  Future<List<DiscountRule>> fetchAll() async {
    await _delay('load');
    return List<DiscountRule>.unmodifiable(_records);
  }

  @override
  Future<DiscountRule> save(DiscountRule rule, {required bool isNew}) async {
    await _delay('save');
    if (isNew) {
      final assignedId =
          rule.id.trim().isEmpty ? _nextNumericId() : rule.id.trim();
      final created = rule.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((r) => r.id == rule.id);
    if (index == -1) {
      _records.add(rule);
    } else {
      _records[index] = rule;
    }
    return rule;
  }

  @override
  Future<void> delete(String id) async {
    await _delay('delete');
    _records.removeWhere((r) => r.id == id);
  }

  String _nextNumericId() {
    var maxId = 0;
    for (final record in _records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return '${maxId + 1}';
  }
}
