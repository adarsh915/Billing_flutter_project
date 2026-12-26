import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/combo_item.dart';
import '../../../data/models/pos_item.dart';
import '../../../data/repositories/combo_repository.dart';
import '../../../data/repositories/item_repository.dart';

final comboRepositoryProvider = Provider<ComboRepository>(
  (ref) => DummyComboRepository(),
);

/// Own ItemRepository provider so `features/combos` never imports `features/items`.
final comboItemCatalogRepositoryProvider = Provider<ItemRepository>(
  (ref) => DummyItemRepository(),
);

final comboItemCatalogProvider = FutureProvider<List<PosItem>>(
  (ref) => ref.watch(comboItemCatalogRepositoryProvider).fetchAll(),
);

class ComboDraftNotifier extends AsyncNotifier<ComboItem> {
  @override
  Future<ComboItem> build() =>
      ref.watch(comboRepositoryProvider).fetchCurrent();

  void setValidTill(DateTime date) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(validTill: date));
  }

  void addItem(PosItem item) {
    final current = state.value;
    if (current == null) return;
    final lines = List<ComboLine>.from(current.lines);
    final existingIndex =
        lines.indexWhere((line) => line.itemCode == item.id);
    if (existingIndex >= 0) {
      final existing = lines[existingIndex];
      lines[existingIndex] = existing.copyWith(qty: existing.qty + 1);
    } else {
      lines.add(
        ComboLine(
          itemCode: item.id,
          itemName: item.name,
          qty: 1,
          ratePaise: item.saleRatePaise,
        ),
      );
    }
    state = AsyncData(current.copyWith(lines: lines));
  }

  void updateQty(String itemCode, int qty) {
    final current = state.value;
    if (current == null) return;
    if (qty <= 0) {
      removeLine(itemCode);
      return;
    }
    final lines = [
      for (final line in current.lines)
        if (line.itemCode == itemCode) line.copyWith(qty: qty) else line,
    ];
    state = AsyncData(current.copyWith(lines: lines));
  }

  void removeLine(String itemCode) {
    final current = state.value;
    if (current == null) return;
    final lines =
        current.lines.where((line) => line.itemCode != itemCode).toList();
    state = AsyncData(current.copyWith(lines: lines));
  }

  Future<ComboItem> saveDraft() async {
    final current = state.value;
    if (current == null) {
      throw StateError('Combo draft is not loaded.');
    }
    final saved = await ref.read(comboRepositoryProvider).save(current);
    state = AsyncData(saved);
    return saved;
  }
}

final comboDraftProvider =
    AsyncNotifierProvider<ComboDraftNotifier, ComboItem>(
  ComboDraftNotifier.new,
);

/// Derived total strictly in integer paise (never computed inside `build()`).
final comboTotalPaiseProvider = Provider<int>((ref) {
  final draft = ref.watch(comboDraftProvider).value;
  return draft?.totalAmountPaise ?? 0;
});
