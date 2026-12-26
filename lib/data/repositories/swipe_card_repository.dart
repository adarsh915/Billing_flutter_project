import '../dummy/swipe_card_dummy.dart';
import '../models/swipe_card.dart';

/// Abstract contract for Swipe Card Master CRUD and bulk card generation.
abstract class SwipeCardRepository {
  Future<List<SwipeCard>> fetchAll();

  Future<SwipeCard> save(SwipeCard card, {required bool isNew});

  Future<void> delete(String id);

  Future<int> generateRange({
    required int fromNumber,
    required int toNumber,
    required SwipeCard template,
  });
}

/// Dummy in-memory repository with configurable latency and error simulation.
class DummySwipeCardRepository implements SwipeCardRepository {
  DummySwipeCardRepository({
    this.latency = const Duration(milliseconds: 150),
    this.shouldFail = false,
    List<SwipeCard>? seed,
  }) : _records = List<SwipeCard>.from(seed ?? initialSwipeCardsDummy);

  final Duration latency;
  final bool shouldFail;
  final List<SwipeCard> _records;

  Future<void> _delayAndCheckError(String action) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Failed to $action swipe card records.');
    }
  }

  @override
  Future<List<SwipeCard>> fetchAll() async {
    await _delayAndCheckError('load');
    return List<SwipeCard>.unmodifiable(_records);
  }

  @override
  Future<SwipeCard> save(SwipeCard card, {required bool isNew}) async {
    await _delayAndCheckError('save');
    if (isNew) {
      final assignedId =
          card.id.trim().isEmpty ? _nextPaddedCardNo() : card.id.trim();
      final created = card.copyWith(id: assignedId);
      _records.add(created);
      return created;
    }

    final index = _records.indexWhere((c) => c.id == card.id);
    if (index == -1) {
      _records.add(card);
    } else {
      _records[index] = card;
    }
    return card;
  }

  @override
  Future<void> delete(String id) async {
    await _delayAndCheckError('delete');
    _records.removeWhere((c) => c.id == id);
  }

  @override
  Future<int> generateRange({
    required int fromNumber,
    required int toNumber,
    required SwipeCard template,
  }) async {
    await _delayAndCheckError('generate');
    var addedCount = 0;
    final start = fromNumber <= toNumber ? fromNumber : toNumber;
    final end = fromNumber <= toNumber ? toNumber : fromNumber;
    // Cap bulk dummy generation to prevent accidentally freezing the browser tab.
    final cappedEnd = (end - start) > 200 ? start + 200 : end;

    for (var n = start; n <= cappedEnd; n++) {
      final cardNo = n.toString().padLeft(5, '0');
      if (_records.any((c) => c.id == cardNo)) continue;
      _records.add(
        template.copyWith(
          id: cardNo,
          cardName: 'CARD $cardNo',
          points: 0,
        ),
      );
      addedCount++;
    }
    return addedCount;
  }

  String _nextPaddedCardNo() {
    var maxId = 0;
    for (final record in _records) {
      final parsed = int.tryParse(record.id);
      if (parsed != null && parsed > maxId) {
        maxId = parsed;
      }
    }
    return (maxId + 1).toString().padLeft(5, '0');
  }
}
