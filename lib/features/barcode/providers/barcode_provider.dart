import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/pos_item.dart';
import '../../../data/repositories/item_repository.dart';

/// Own repository provider so `features/barcode` never imports `features/items`.
final barcodeItemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DummyItemRepository(),
);

final barcodeItemsProvider = FutureProvider<List<PosItem>>(
  (ref) => ref.watch(barcodeItemRepositoryProvider).fetchAll(),
);

class SelectedBarcodeItemIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedBarcodeItemIdProvider =
    NotifierProvider<SelectedBarcodeItemIdNotifier, String?>(
  SelectedBarcodeItemIdNotifier.new,
);

final selectedBarcodeItemProvider = Provider<PosItem?>((ref) {
  final list = ref.watch(barcodeItemsProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedBarcodeItemIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (item) => item.id == selectedId,
    orElse: () => list.first,
  );
});

/// Generates a deterministic 12-digit dummy barcode from an item code and optional weight.
String generateDummyBarcode(
  String itemCode, {
  String weight = '',
  bool includeWeight = false,
}) {
  final codeHash = itemCode.codeUnits.fold<int>(
    100000,
    (acc, ch) => (acc * 31 + ch) % 90000000,
  );
  final base = '890${codeHash.toString().padLeft(8, '0')}';
  if (!includeWeight) return '${base}0';

  final numericWeight = weight.replaceAll(RegExp(r'\D'), '');
  final weightSuffix = numericWeight.isEmpty
      ? '000'
      : numericWeight.padLeft(3, '0').substring(0, 3);
  return '${base.substring(0, 9)}$weightSuffix';
}

/// Parses numeric closing stock safely for the `With Stock` filter.
bool itemHasStock(PosItem item) {
  final parsed = double.tryParse(item.closingStock.trim()) ?? 0;
  return parsed > 0;
}
