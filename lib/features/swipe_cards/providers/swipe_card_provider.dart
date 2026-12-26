import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/swipe_card.dart';
import '../../../data/repositories/swipe_card_repository.dart';

enum SwipeCardFormMode { view, add, edit }

final swipeCardRepositoryProvider = Provider<SwipeCardRepository>(
  (ref) => DummySwipeCardRepository(),
);

class SwipeCardListNotifier extends AsyncNotifier<List<SwipeCard>> {
  @override
  Future<List<SwipeCard>> build() =>
      ref.watch(swipeCardRepositoryProvider).fetchAll();

  Future<SwipeCard> saveRecord(SwipeCard card, {required bool isNew}) async {
    final saved =
        await ref.read(swipeCardRepositoryProvider).save(card, isNew: isNew);
    final updated = await ref.read(swipeCardRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return saved;
  }

  Future<void> deleteRecord(String id) async {
    await ref.read(swipeCardRepositoryProvider).delete(id);
    final updated = await ref.read(swipeCardRepositoryProvider).fetchAll();
    state = AsyncData(updated);
  }

  Future<int> generateRange({
    required int fromNumber,
    required int toNumber,
    required SwipeCard template,
  }) async {
    final count = await ref.read(swipeCardRepositoryProvider).generateRange(
          fromNumber: fromNumber,
          toNumber: toNumber,
          template: template,
        );
    final updated = await ref.read(swipeCardRepositoryProvider).fetchAll();
    state = AsyncData(updated);
    return count;
  }
}

final swipeCardListProvider =
    AsyncNotifierProvider<SwipeCardListNotifier, List<SwipeCard>>(
  SwipeCardListNotifier.new,
);

class SwipeCardModeNotifier extends Notifier<SwipeCardFormMode> {
  @override
  SwipeCardFormMode build() => SwipeCardFormMode.view;

  void setMode(SwipeCardFormMode mode) => state = mode;
}

final swipeCardModeProvider =
    NotifierProvider<SwipeCardModeNotifier, SwipeCardFormMode>(
  SwipeCardModeNotifier.new,
);

class SelectedSwipeCardIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? id) => state = id;
}

final selectedSwipeCardIdProvider =
    NotifierProvider<SelectedSwipeCardIdNotifier, String?>(
  SelectedSwipeCardIdNotifier.new,
);

class SwipeCardLookupOpenNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setOpen(bool value) => state = value;

  void toggle() => state = !state;
}

final swipeCardLookupOpenProvider =
    NotifierProvider<SwipeCardLookupOpenNotifier, bool>(
  SwipeCardLookupOpenNotifier.new,
);

/// Currently selected swipe card, falling back to the first record when available.
final selectedSwipeCardProvider = Provider<SwipeCard?>((ref) {
  final list = ref.watch(swipeCardListProvider).value;
  if (list == null || list.isEmpty) return null;
  final selectedId = ref.watch(selectedSwipeCardIdProvider);
  if (selectedId == null) return list.first;
  return list.firstWhere(
    (c) => c.id == selectedId,
    orElse: () => list.first,
  );
});
