import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/account.dart';
import '../../../data/repositories/account_repository.dart';

enum AccountFormMode { view, add, edit }

final accountRepositoryProvider = Provider<AccountRepository>(
  (ref) => DummyAccountRepository(),
);

class AccountListNotifier extends AsyncNotifier<List<Account>> {
  @override
  Future<List<Account>> build() =>
      ref.watch(accountRepositoryProvider).fetchAll();

  Future<Account> saveRecord(Account account, {required bool isNew}) async {
    final saved =
        await ref.read(accountRepositoryProvider).save(account, isNew: isNew);
    final updated = await ref.read(accountRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(accountRepositoryProvider).delete(id);
    final updated = await ref.read(accountRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }
}

final accountListProvider =
    AsyncNotifierProvider<AccountListNotifier, List<Account>>(
  AccountListNotifier.new,
);

class AccountModeNotifier extends Notifier<AccountFormMode> {
  @override
  AccountFormMode build() => AccountFormMode.view;

  void setMode(AccountFormMode mode) => state = mode;
}

final accountModeProvider =
    NotifierProvider<AccountModeNotifier, AccountFormMode>(
  AccountModeNotifier.new,
);

class SelectedAccountIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedAccountIdProvider =
    NotifierProvider<SelectedAccountIdNotifier, String?>(
  SelectedAccountIdNotifier.new,
);

class AccountLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final accountLookupOpenProvider =
    NotifierProvider<AccountLookupOpenNotifier, bool>(
  AccountLookupOpenNotifier.new,
);

/// Currently selected account, falling back to the first record when available.
final selectedAccountProvider = Provider<Account?>((ref) {
  final list = ref.watch(accountListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedAccountIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (a) => a.id == selectedId,
    orElse: () => list.first,
  );
});
