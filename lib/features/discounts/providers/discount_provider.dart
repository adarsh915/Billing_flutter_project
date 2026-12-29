import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/discount.dart';
import '../../../data/models/pos_item.dart';
import '../../../data/repositories/discount_repository.dart';
import '../../../data/repositories/item_repository.dart';

enum DiscountFormMode { view, add, edit }

final discountRepositoryProvider = Provider<DiscountRepository>(
  (ref) => DummyDiscountRepository(),
);

/// Own ItemRepository provider so `features/discounts` never imports `features/items`.
final discountItemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DummyItemRepository(),
);

final discountItemCatalogProvider = FutureProvider<List<PosItem>>(
  (ref) => ref.watch(discountItemRepositoryProvider).fetchAll(),
);

class DiscountListNotifier extends AsyncNotifier<List<DiscountRule>> {
  @override
  Future<List<DiscountRule>> build() =>
      ref.watch(discountRepositoryProvider).fetchAll();

  Future<DiscountRule> saveRecord(
    DiscountRule rule, {
    required bool isNew,
  }) async {
    final saved =
        await ref.read(discountRepositoryProvider).save(rule, isNew: isNew);
    final updated = await ref.read(discountRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(discountRepositoryProvider).delete(id);
    final updated = await ref.read(discountRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final discountListProvider =
    AsyncNotifierProvider<DiscountListNotifier, List<DiscountRule>>(
  DiscountListNotifier.new,
);

class DiscountModeNotifier extends Notifier<DiscountFormMode> {
  @override
  DiscountFormMode build() => DiscountFormMode.view;

  void setMode(DiscountFormMode mode) => state = mode;
}

final discountModeProvider =
    NotifierProvider<DiscountModeNotifier, DiscountFormMode>(
  DiscountModeNotifier.new,
);

class SelectedDiscountIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedDiscountIdProvider =
    NotifierProvider<SelectedDiscountIdNotifier, String?>(
  SelectedDiscountIdNotifier.new,
);

class DiscountLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void open() => state = true;
  void close() => state = false;
  void toggle() => state = !state;
}

final discountLookupOpenProvider =
    NotifierProvider<DiscountLookupOpenNotifier, bool>(
  DiscountLookupOpenNotifier.new,
);

final selectedDiscountProvider = Provider<DiscountRule?>((ref) {
  final list = ref.watch(discountListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedDiscountIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (d) => d.id == selectedId,
    orElse: () => list.first,
  );
});
