import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/pos_item.dart';
import '../../../data/repositories/item_repository.dart';

enum ItemFormMode { view, add, edit }

final itemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DummyItemRepository(),
);

class ItemListNotifier extends AsyncNotifier<List<PosItem>> {
  @override
  Future<List<PosItem>> build() =>
      ref.watch(itemRepositoryProvider).fetchAll();

  Future<PosItem> saveRecord(PosItem item, {required bool isNew}) async {
    final saved =
        await ref.read(itemRepositoryProvider).save(item, isNew: isNew);
    final updated = await ref.read(itemRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(itemRepositoryProvider).delete(id);
    final updated = await ref.read(itemRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final itemListProvider =
    AsyncNotifierProvider<ItemListNotifier, List<PosItem>>(
  ItemListNotifier.new,
);

class ItemModeNotifier extends Notifier<ItemFormMode> {
  @override
  ItemFormMode build() => ItemFormMode.view;

  void setMode(ItemFormMode mode) => state = mode;
}

final itemModeProvider = NotifierProvider<ItemModeNotifier, ItemFormMode>(
  ItemModeNotifier.new,
);

class SelectedItemIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedItemIdProvider =
    NotifierProvider<SelectedItemIdNotifier, String?>(
  SelectedItemIdNotifier.new,
);

class ItemLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final itemLookupOpenProvider = NotifierProvider<ItemLookupOpenNotifier, bool>(
  ItemLookupOpenNotifier.new,
);

class ItemSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void update(String query) => state = query;

  void clear() => state = '';
}

final itemSearchQueryProvider =
    NotifierProvider<ItemSearchQueryNotifier, String>(
  ItemSearchQueryNotifier.new,
);

/// Derived filtered list for fast lookup over 500+ items.
final filteredItemListProvider = Provider<List<PosItem>>((ref) {
  final list = ref.watch(itemListProvider).value ?? const [];
  final query = ref.watch(itemSearchQueryProvider).trim().toLowerCase();
  if (query.isEmpty) return list;
  return list
      .where(
        (item) =>
            item.name.toLowerCase().contains(query) ||
            item.id.toLowerCase().contains(query) ||
            item.hsnCode.toLowerCase().contains(query),
      )
      .toList();
});

final selectedItemProvider = Provider<PosItem?>((ref) {
  final list = ref.watch(itemListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedItemIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (item) => item.id == selectedId,
    orElse: () => list.first,
  );
});
