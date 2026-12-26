import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/barcode_generate_item.dart';
import '../../../data/models/pos_item.dart';
import '../../../data/repositories/item_repository.dart';

const String kAllGroupOption = 'ALL';

/// Own ItemRepository provider so `features/barcode_generate` never imports `features/items`.
final barcodeGenerateItemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DummyItemRepository(),
);

final barcodeGenerateCatalogProvider = FutureProvider<List<PosItem>>(
  (ref) => ref.watch(barcodeGenerateItemRepositoryProvider).fetchAll(),
);

class BarcodeGroupFilter extends Equatable {
  const BarcodeGroupFilter({
    this.department = kAllGroupOption,
    this.menuName = kAllGroupOption,
  });

  final String department;
  final String menuName;

  BarcodeGroupFilter copyWith({
    String? department,
    String? menuName,
  }) {
    return BarcodeGroupFilter(
      department: department ?? this.department,
      menuName: menuName ?? this.menuName,
    );
  }

  @override
  List<Object?> get props => [department, menuName];
}

class BarcodeGroupFilterNotifier extends Notifier<BarcodeGroupFilter> {
  @override
  BarcodeGroupFilter build() => const BarcodeGroupFilter();

  void setDepartment(String department) {
    state = BarcodeGroupFilter(
      department: department,
      menuName: kAllGroupOption,
    );
  }

  void setMenuName(String menuName) {
    state = state.copyWith(menuName: menuName);
  }
}

final barcodeGroupFilterProvider =
    NotifierProvider<BarcodeGroupFilterNotifier, BarcodeGroupFilter>(
  BarcodeGroupFilterNotifier.new,
);

/// Unique sorted departments derived from the item catalog.
final barcodeDepartmentsProvider = Provider<List<String>>((ref) {
  final items = ref.watch(barcodeGenerateCatalogProvider).value ?? const [];
  final departments = <String>{
    for (final item in items)
      if (item.department.trim().isNotEmpty) item.department.trim(),
  }.toList()
    ..sort();
  return [kAllGroupOption, ...departments];
});

/// Unique sorted menus filtered by the currently selected department.
final barcodeMenusProvider = Provider<List<String>>((ref) {
  final items = ref.watch(barcodeGenerateCatalogProvider).value ?? const [];
  final department = ref.watch(
    barcodeGroupFilterProvider.select((filter) => filter.department),
  );
  final menus = <String>{
    for (final item in items)
      if ((department == kAllGroupOption ||
              item.department.trim() == department) &&
          item.menuName.trim().isNotEmpty)
        item.menuName.trim(),
  }.toList()
    ..sort();
  return [kAllGroupOption, ...menus];
});

class BarcodeGenerateRowsNotifier extends Notifier<List<BarcodeGenerateItem>> {
  @override
  List<BarcodeGenerateItem> build() => const [];

  void showFiltered() {
    final items = ref.read(barcodeGenerateCatalogProvider).value ?? const [];
    final filter = ref.read(barcodeGroupFilterProvider);
    final now = DateTime.now().toUtc();
    final todayUtc = DateTime.utc(now.year, now.month, now.day);

    final filtered = items.where((item) {
      final matchesDept = filter.department == kAllGroupOption ||
          item.department.trim() == filter.department;
      final matchesMenu = filter.menuName == kAllGroupOption ||
          item.menuName.trim() == filter.menuName;
      return matchesDept && matchesMenu;
    });

    state = [
      for (final item in filtered)
        BarcodeGenerateItem.fromPosItem(item, mfgDate: todayUtc),
    ];
  }

  void updateQty(String code, int qty) {
    final safeQty = qty < 0 ? 0 : qty;
    state = [
      for (final row in state)
        if (row.code == code) row.copyWith(barcodeQty: safeQty) else row,
    ];
  }

  void updateMfgDate(String code, DateTime mfgDate) {
    state = [
      for (final row in state)
        if (row.code == code) row.copyWith(mfgDate: mfgDate) else row,
    ];
  }
}

final barcodeGenerateRowsProvider =
    NotifierProvider<BarcodeGenerateRowsNotifier, List<BarcodeGenerateItem>>(
  BarcodeGenerateRowsNotifier.new,
);

/// Derived total label count across all rows with `barcodeQty > 0`.
final barcodeGenerateTotalLabelsProvider = Provider<int>((ref) {
  final rows = ref.watch(barcodeGenerateRowsProvider);
  var total = 0;
  for (final row in rows) {
    total += row.barcodeQty;
  }
  return total;
});

/// Derived count of distinct items selected to print (`barcodeQty > 0`).
final barcodeGenerateSelectedItemsCountProvider = Provider<int>((ref) {
  final rows = ref.watch(barcodeGenerateRowsProvider);
  var count = 0;
  for (final row in rows) {
    if (row.barcodeQty > 0) count++;
  }
  return count;
});
