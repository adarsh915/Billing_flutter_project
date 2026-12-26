import 'package:equatable/equatable.dart';

/// Immutable row entry for the Random Item screen.
class RandomItemLine extends Equatable {
  const RandomItemLine({
    required this.itemCode,
    required this.name,
    required this.quantity,
  });

  final String itemCode;
  final String name;
  final int quantity;

  RandomItemLine copyWith({
    String? itemCode,
    String? name,
    int? quantity,
  }) {
    return RandomItemLine(
      itemCode: itemCode ?? this.itemCode,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [itemCode, name, quantity];
}
