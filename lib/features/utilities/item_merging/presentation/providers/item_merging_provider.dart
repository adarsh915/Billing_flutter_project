import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/models/item_merging.dart';
import '../../../../../data/repositories/item_merging_repository.dart';

final itemMergingRepositoryProvider = Provider<ItemMergingRepository>(
  (ref) => DummyItemMergingRepository(),
);

class ItemMergingFilterState {
  const ItemMergingFilterState({
    this.mode = MergeEntityMode.itemMaster,
    this.query = '',
    this.withStockOnly = false,
  });

  final MergeEntityMode mode;
  final String query;
  final bool withStockOnly;

  ItemMergingFilterState copyWith({
    MergeEntityMode? mode,
    String? query,
    bool? withStockOnly,
  }) {
    return ItemMergingFilterState(
      mode: mode ?? this.mode,
      query: query ?? this.query,
      withStockOnly: withStockOnly ?? this.withStockOnly,
    );
  }
}

class ItemMergingFilterNotifier extends Notifier<ItemMergingFilterState> {
  @override
  ItemMergingFilterState build() => const ItemMergingFilterState();

  void setMode(MergeEntityMode mode) =>
      state = ItemMergingFilterState(mode: mode);

  void setQuery(String query) => state = state.copyWith(query: query);

  void setWithStockOnly(bool v) =>
      state = state.copyWith(withStockOnly: v);
}

final itemMergingFilterProvider =
    NotifierProvider<ItemMergingFilterNotifier, ItemMergingFilterState>(
  ItemMergingFilterNotifier.new,
);

final itemMergingAllCandidatesProvider =
    FutureProvider<List<MergeCandidate>>((ref) {
  final mode = ref.watch(itemMergingFilterProvider.select((s) => s.mode));
  return ref.watch(itemMergingRepositoryProvider).fetchCandidates(mode: mode);
});

final itemMergingCandidatesProvider =
    Provider<AsyncValue<List<MergeCandidate>>>((ref) {
  final allAsync = ref.watch(itemMergingAllCandidatesProvider);
  final filter = ref.watch(itemMergingFilterProvider);
  final q = filter.query.trim().toLowerCase();

  return allAsync.whenData((list) {
    if (!filter.withStockOnly && q.isEmpty) return list;
    return list.where((c) {
      if (filter.withStockOnly && c.stock <= 0) return false;
      if (q.isNotEmpty) {
        final hay = '${c.code} ${c.name} ${c.groupLabel}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
  });
});
