import 'package:equatable/equatable.dart';

/// Immutable item rate row for a specific party (customer/supplier).
/// All money values are stored strictly in integer paise.
class CustomerRateLine extends Equatable {
  const CustomerRateLine({
    required this.itemCode,
    required this.name,
    required this.quantity,
    required this.ratePaise,
  });

  final String itemCode;
  final String name;
  final int quantity;
  final int ratePaise;

  CustomerRateLine copyWith({
    String? itemCode,
    String? name,
    int? quantity,
    int? ratePaise,
  }) {
    return CustomerRateLine(
      itemCode: itemCode ?? this.itemCode,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      ratePaise: ratePaise ?? this.ratePaise,
    );
  }

  @override
  List<Object?> get props => [itemCode, name, quantity, ratePaise];
}

/// Immutable Customer Rate Master sheet tied to one party and sale/purchase mode.
class CustomerRateSheet extends Equatable {
  const CustomerRateSheet({
    required this.partyCode,
    required this.partyName,
    required this.isPurchase,
    required this.lines,
  });

  final String partyCode;
  final String partyName;
  final bool isPurchase;
  final List<CustomerRateLine> lines;

  static const CustomerRateSheet empty = CustomerRateSheet(
    partyCode: '',
    partyName: '',
    isPurchase: false,
    lines: [],
  );

  CustomerRateSheet copyWith({
    String? partyCode,
    String? partyName,
    bool? isPurchase,
    List<CustomerRateLine>? lines,
  }) {
    return CustomerRateSheet(
      partyCode: partyCode ?? this.partyCode,
      partyName: partyName ?? this.partyName,
      isPurchase: isPurchase ?? this.isPurchase,
      lines: lines ?? this.lines,
    );
  }

  @override
  List<Object?> get props => [partyCode, partyName, isPurchase, lines];
}
