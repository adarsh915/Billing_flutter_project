import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/account.dart';
import '../../../data/models/customer_rate.dart';
import '../../../data/models/pos_item.dart';
import '../../../data/repositories/account_repository.dart';
import '../../../data/repositories/customer_rate_repository.dart';
import '../../../data/repositories/item_repository.dart';

final customerRateRepositoryProvider = Provider<CustomerRateRepository>(
  (ref) => DummyCustomerRateRepository(),
);

/// Own AccountRepository provider so `features/customer_rates` never imports `features/accounts`.
final customerRateAccountRepositoryProvider = Provider<AccountRepository>(
  (ref) => DummyAccountRepository(),
);

/// Own ItemRepository provider so `features/customer_rates` never imports `features/items`.
final customerRateItemRepositoryProvider = Provider<ItemRepository>(
  (ref) => DummyItemRepository(),
);

final customerRatePartiesProvider = FutureProvider<List<Account>>(
  (ref) => ref.watch(customerRateAccountRepositoryProvider).fetchAll(),
);

final customerRateItemsProvider = FutureProvider<List<PosItem>>(
  (ref) => ref.watch(customerRateItemRepositoryProvider).fetchAll(),
);

class CustomerRateNotifier extends AsyncNotifier<CustomerRateSheet> {
  @override
  Future<CustomerRateSheet> build() async => CustomerRateSheet.empty;

  Future<void> selectParty(Account party) async {
    final isPurchase = state.value?.isPurchase ?? false;
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final lines = await ref
          .read(customerRateRepositoryProvider)
          .fetchForParty(partyCode: party.id, isPurchase: isPurchase);
      return CustomerRateSheet(
        partyCode: party.id,
        partyName: party.name,
        isPurchase: isPurchase,
        lines: lines,
      );
    });
  }

  Future<void> setPurchase(bool isPurchase) async {
    final current = state.value ?? CustomerRateSheet.empty;
    if (current.partyCode.isEmpty) {
      state = AsyncData(current.copyWith(isPurchase: isPurchase));
      return;
    }

    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final lines = await ref
          .read(customerRateRepositoryProvider)
          .fetchForParty(partyCode: current.partyCode, isPurchase: isPurchase);
      return current.copyWith(isPurchase: isPurchase, lines: lines);
    });
  }

  void addItem(PosItem item) {
    final current = state.value;
    if (current == null) return;
    final lines = List<CustomerRateLine>.from(current.lines);
    final existingIndex = lines.indexWhere((line) => line.itemCode == item.id);
    if (existingIndex >= 0) {
      final existing = lines[existingIndex];
      lines[existingIndex] = existing.copyWith(quantity: existing.quantity + 1);
    } else {
      lines.add(
        CustomerRateLine(
          itemCode: item.id,
          name: item.name,
          quantity: 1,
          ratePaise: current.isPurchase
              ? item.purchaseRatePaise
              : item.saleRatePaise,
        ),
      );
    }
    state = AsyncData(current.copyWith(lines: lines));
  }

  void updateQuantity(String itemCode, int quantity) {
    final current = state.value;
    if (current == null) return;
    if (quantity <= 0) {
      removeLine(itemCode);
      return;
    }
    final lines = [
      for (final line in current.lines)
        if (line.itemCode == itemCode) line.copyWith(quantity: quantity) else line,
    ];
    state = AsyncData(current.copyWith(lines: lines));
  }

  void updateRatePaise(String itemCode, int ratePaise) {
    final current = state.value;
    if (current == null) return;
    final safeRate = ratePaise < 0 ? 0 : ratePaise;
    final lines = [
      for (final line in current.lines)
        if (line.itemCode == itemCode) line.copyWith(ratePaise: safeRate) else line,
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

  Future<CustomerRateSheet> save() async {
    final current = state.value;
    if (current == null) {
      throw StateError('Customer rate sheet is not loaded.');
    }
    final savedLines = await ref.read(customerRateRepositoryProvider).saveForParty(
          partyCode: current.partyCode,
          isPurchase: current.isPurchase,
          lines: current.lines,
        );
    final updated = current.copyWith(lines: savedLines);
    state = AsyncData(updated);
    return updated;
  }
}

final customerRateProvider =
    AsyncNotifierProvider<CustomerRateNotifier, CustomerRateSheet>(
  CustomerRateNotifier.new,
);
