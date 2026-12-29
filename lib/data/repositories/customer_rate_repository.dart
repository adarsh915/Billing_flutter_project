import '../dummy/customer_rate_dummy.dart';
import '../models/customer_rate.dart';

/// Abstract contract so switching to a real API only changes this layer.
abstract class CustomerRateRepository {
  Future<List<CustomerRateLine>> fetchForParty({
    required String partyCode,
    required bool isPurchase,
  });

  Future<List<CustomerRateLine>> saveForParty({
    required String partyCode,
    required bool isPurchase,
    required List<CustomerRateLine> lines,
  });
}

class DummyCustomerRateRepository implements CustomerRateRepository {
  DummyCustomerRateRepository({
    this.latency = const Duration(milliseconds: 160),
    this.shouldFail = false,
  }) : _store = {
          for (final entry in initialCustomerRatesDummy.entries)
            entry.key: List<CustomerRateLine>.from(entry.value),
        };

  final Duration latency;
  final bool shouldFail;
  final Map<String, List<CustomerRateLine>> _store;

  String _key(String partyCode, bool isPurchase) =>
      '${partyCode.trim()}|${isPurchase ? 'purchase' : 'sale'}';

  Future<void> _delay(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action customer rates.');
    }
  }

  @override
  Future<List<CustomerRateLine>> fetchForParty({
    required String partyCode,
    required bool isPurchase,
  }) async {
    await _delay('load');
    if (partyCode.trim().isEmpty) return const [];
    final rows = _store[_key(partyCode, isPurchase)] ?? const [];
    return List<CustomerRateLine>.unmodifiable(rows);
  }

  @override
  Future<List<CustomerRateLine>> saveForParty({
    required String partyCode,
    required bool isPurchase,
    required List<CustomerRateLine> lines,
  }) async {
    await _delay('save');
    final saved = List<CustomerRateLine>.from(lines);
    _store[_key(partyCode, isPurchase)] = saved;
    return List<CustomerRateLine>.unmodifiable(saved);
  }
}
