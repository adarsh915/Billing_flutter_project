import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/payment_method.dart';
import '../../../data/repositories/payment_method_repository.dart';

enum PaymentMethodFormMode { view, add, edit }

final paymentMethodRepositoryProvider = Provider<PaymentMethodRepository>(
  (ref) => DummyPaymentMethodRepository(),
);

class PaymentMethodListNotifier extends AsyncNotifier<List<PaymentMethod>> {
  @override
  Future<List<PaymentMethod>> build() =>
      ref.watch(paymentMethodRepositoryProvider).fetchAll();

  Future<PaymentMethod> saveRecord(
    PaymentMethod method, {
    required bool isNew,
  }) async {
    final saved = await ref
        .read(paymentMethodRepositoryProvider)
        .save(method, isNew: isNew);
    final updated = await ref.read(paymentMethodRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(paymentMethodRepositoryProvider).delete(id);
    final updated = await ref.read(paymentMethodRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final paymentMethodListProvider =
    AsyncNotifierProvider<PaymentMethodListNotifier, List<PaymentMethod>>(
  PaymentMethodListNotifier.new,
);

class PaymentMethodModeNotifier extends Notifier<PaymentMethodFormMode> {
  @override
  PaymentMethodFormMode build() => PaymentMethodFormMode.view;

  void setMode(PaymentMethodFormMode mode) => state = mode;
}

final paymentMethodModeProvider =
    NotifierProvider<PaymentMethodModeNotifier, PaymentMethodFormMode>(
  PaymentMethodModeNotifier.new,
);

class SelectedPaymentMethodIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedPaymentMethodIdProvider =
    NotifierProvider<SelectedPaymentMethodIdNotifier, String?>(
  SelectedPaymentMethodIdNotifier.new,
);

class PaymentMethodLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final paymentMethodLookupOpenProvider =
    NotifierProvider<PaymentMethodLookupOpenNotifier, bool>(
  PaymentMethodLookupOpenNotifier.new,
);

/// Currently selected payment method, falling back to the first record when available.
final selectedPaymentMethodProvider = Provider<PaymentMethod?>((ref) {
  final list = ref.watch(paymentMethodListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedPaymentMethodIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (m) => m.id == selectedId,
    orElse: () => list.first,
  );
});
