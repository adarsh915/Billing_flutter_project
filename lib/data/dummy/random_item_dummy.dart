import '../models/random_item.dart';

/// Static dummy seed matching the Random Item reference screen.
abstract final class RandomItemDummy {
  static const List<RandomItemLine> initialLines = [
    RandomItemLine(
      itemCode: '100',
      name: 'SWEETS',
      quantity: 1,
    ),
  ];
}
