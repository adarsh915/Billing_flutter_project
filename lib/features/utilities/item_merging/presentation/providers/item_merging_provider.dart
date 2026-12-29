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

final itemMergingCandidatesProvider =
    FutureProvider<List<MergeCandidate>>((ref) {
  final filter = ref.watch(itemMergingFilterProvider);
  return ref.watch(itemMergingRepositoryProvider).fetchCandidates(
        mode: filter.mode,
        query: filter.query,
        withStockOnly: filter.withStockOnly,
      );
});
