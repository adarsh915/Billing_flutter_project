import '../dummy/item_merging_dummy.dart';
import '../models/item_merging.dart';

/// Contract for querying mergeable items/accounts and executing merges.
abstract class ItemMergingRepository {
  Future<List<MergeCandidate>> fetchCandidates({
    required MergeEntityMode mode,
    String query = '',
    bool withStockOnly = false,
  });

  Future<MergeExecutionResult> mergeRecords({
    required MergeEntityMode mode,
    required MergeCandidate oldRecord,
    required MergeCandidate newRecord,
  });
}

/// In-memory dummy merge repository transferring stock/balances and removing duplicates.
class DummyItemMergingRepository implements ItemMergingRepository {
  DummyItemMergingRepository({
    this.latency = const Duration(milliseconds: 120),
    this.shouldFail = false,
  })  : _items = List.of(ItemMergingDummy.initialItems()),
        _accounts = List.of(ItemMergingDummy.initialAccounts());

  final Duration latency;
  final bool shouldFail;
  final List<MergeCandidate> _items;
  final List<MergeCandidate> _accounts;

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Unable to reach Item Merging service');
    }
  }

  List<MergeCandidate> _listFor(MergeEntityMode mode) =>
      mode == MergeEntityMode.itemMaster ? _items : _accounts;

  @override
  Future<List<MergeCandidate>> fetchCandidates({
    required MergeEntityMode mode,
    String query = '',
    bool withStockOnly = false,
  }) async {
    await _delay();
    final q = query.trim().toLowerCase();
    return _listFor(mode).where((c) {
      if (withStockOnly && c.stock <= 0) return false;
      if (q.isNotEmpty) {
        final hay = '${c.code} ${c.name} ${c.groupLabel}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<MergeExecutionResult> mergeRecords({
    required MergeEntityMode mode,
    required MergeCandidate oldRecord,
    required MergeCandidate newRecord,
  }) async {
    await _delay();
    if (oldRecord.id == newRecord.id) {
      throw const FormatException(
        'Old and New selections must be different records.',
      );
    }

    final list = _listFor(mode);
    final newIdx = list.indexWhere((c) => c.id == newRecord.id);
    if (newIdx == -1) {
      throw const FormatException('Selected New record no longer exists.');
    }

    final mergedStock = newRecord.stock + oldRecord.stock;
    final updatedNew = newRecord.copyWith(
      stock: mergedStock,
      balancePaise: newRecord.balancePaise + oldRecord.balancePaise,
      linkedTransactions:
          newRecord.linkedTransactions + oldRecord.linkedTransactions,
    );

    list[newIdx] = updatedNew;
    list.removeWhere((c) => c.id == oldRecord.id);

    return MergeExecutionResult(
      mode: mode,
      oldRecord: oldRecord,
      newRecord: updatedNew,
      movedTransactions: oldRecord.linkedTransactions,
      mergedStock: mergedStock,
      completedAtUtc: DateTime.now().toUtc(),
    );
  }
}
