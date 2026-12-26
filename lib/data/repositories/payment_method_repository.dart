import '../dummy/payment_method_dummy.dart';
import '../models/payment_method.dart';

/// Abstract contract for Payment Method Master CRUD operations.
abstract class PaymentMethodRepository {
  Future<List<PaymentMethod>> fetchAll();

  Future<PaymentMethod> save(PaymentMethod method, {required bool isNew});

  Future<void> delete(String id);
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummyPaymentMethodRepository implements PaymentMethodRepository {
  DummyPaymentMethodRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<PaymentMethod>? seed,
  }) : _records = List<PaymentMethod>.from(seed ?? initialPaymentMethodsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<PaymentMethod> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action payment method records.');
    }
  }

  @override
  Future<List<PaymentMethod>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<PaymentMethod>.unmodifiable(_records);
  }

  @override
  Future<PaymentMethod> save(
    PaymentMethod method, {
    required bool isNew,
  }) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          method.id.trim().isEmpty ? _nextNumericId() : method.id.trim();
      final created = method.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((m) => m.id == method.id);
    if (index == -1) {
      _records.add(method);
    } else {
      _records[index] = method;
    }
    return method;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((m) => m.id == id);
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
