import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/pos_item.dart';
import '../../../data/models/random_item.dart';
import '../../../data/repositories/item_repository.dart';
import '../../../data/repositories/random_item_repository.dart';

final randomItemRepositoryProvider = Provider<RandomItemRepository>(
  (ref) => DummyRandomItemRepository(),
);

/// Own ItemRepository provider so `features/random_items` never imports `features/items`.
final randomItemCatalogRepositoryProvider = Provider<ItemRepository>(
  (ref) => DummyItemRepository(),
);

final randomItemCatalogProvider = FutureProvider<List<PosItem>>(
  (ref) => ref.watch(randomItemCatalogRepositoryProvider).fetchAll(),
);

class RandomItemListNotifier extends AsyncNotifier<List<RandomItemLine>> {
  @override
  Future<List<RandomItemLine>> build() =>
      ref.watch(randomItemRepositoryProvider).fetchAll();

  void addItem(PosItem item) {
    final current = state.value;
    if (current == null) return;
    final lines = List<RandomItemLine>.from(current);
    final existingIndex =
        lines.indexWhere((line) => line.itemCode == item.id);
    if (existingIndex >= 0) {
      final existing = lines[existingIndex];
      lines[existingIndex] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      lines.add(
        RandomItemLine(
          itemCode: item.id,
          name: item.name,
          quantity: 1,
        ),
      );
    }
    state = AsyncData(lines);
  }

  void updateQuantity(String itemCode, int quantity) {
    final current = state.value;
    if (current == null) return;
    if (quantity <= 0) {
      removeLine(itemCode);
      return;
    }
    final lines = [
      for (final line in current)
        if (line.itemCode == itemCode) line.copyWith(quantity: quantity) else line,
    ];
    state = AsyncData(lines);
  }

  void removeLine(String itemCode) {
    final current = state.value;
    if (current == null) return;
    final lines =
        current.where((line) => line.itemCode != itemCode).toList();
    state = AsyncData(lines);
  }

  Future<List<RandomItemLine>> saveAll() async {
    final current = state.value;
    if (current == null) {
      throw StateError('Random item list is not loaded.');
    }
    final saved = await ref.read(randomItemRepositoryProvider).saveAll(current);
    state = AsyncData(saved);
    return saved;
  }
}

final randomItemListProvider =
    AsyncNotifierProvider<RandomItemListNotifier, List<RandomItemLine>>(
  RandomItemListNotifier.new,
);

/// Derived total unit count across all random item rows.
final randomItemTotalQuantityProvider = Provider<int>((ref) {
  final lines = ref.watch(randomItemListProvider).value ?? const [];
  var total = 0;
  for (final line in lines) {
    total += line.quantity;
  }
  return total;
});
