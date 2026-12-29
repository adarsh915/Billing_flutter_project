import 'package:equatable/equatable.dart';

/// Immutable Discount Master record.
/// All money values are stored strictly in integer paise; percentages as integer.
class DiscountRule extends Equatable {
  const DiscountRule({
    required this.id,
    required this.name,
    required this.billAmountPaise,
    required this.billDiscountPercent,
    required this.itemCode,
    required this.itemName,
    required this.buyQty,
    required this.onRatePaise,
    required this.buyDiscPercent,
    required this.discAmountPaise,
    required this.discountedItemCode,
    required this.discountedItemName,
    required this.getQty,
    required this.getDiscountPercent,
    required this.isActive,
    required this.activeFrom,
    required this.activeTo,
  });

  final String id;
  final String name;
  final int billAmountPaise;
  final int billDiscountPercent;
  final String itemCode;
  final String itemName;
  final int buyQty;
  final int onRatePaise;
  final int buyDiscPercent;
  final int discAmountPaise;
  final String discountedItemCode;
  final String discountedItemName;
  final int getQty;
  final int getDiscountPercent;
  final bool isActive;
  final DateTime activeFrom;
  final DateTime activeTo;

  DiscountRule copyWith({
    String? id,
    String? name,
    int? billAmountPaise,
    int? billDiscountPercent,
    String? itemCode,
    String? itemName,
    int? buyQty,
    int? onRatePaise,
    int? buyDiscPercent,
    int? discAmountPaise,
    String? discountedItemCode,
    String? discountedItemName,
    int? getQty,
    int? getDiscountPercent,
    bool? isActive,
    DateTime? activeFrom,
    DateTime? activeTo,
  }) {
    return DiscountRule(
      id: id ?? this.id,
      name: name ?? this.name,
      billAmountPaise: billAmountPaise ?? this.billAmountPaise,
      billDiscountPercent: billDiscountPercent ?? this.billDiscountPercent,
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      buyQty: buyQty ?? this.buyQty,
      onRatePaise: onRatePaise ?? this.onRatePaise,
      buyDiscPercent: buyDiscPercent ?? this.buyDiscPercent,
      discAmountPaise: discAmountPaise ?? this.discAmountPaise,
      discountedItemCode: discountedItemCode ?? this.discountedItemCode,
      discountedItemName: discountedItemName ?? this.discountedItemName,
      getQty: getQty ?? this.getQty,
      getDiscountPercent: getDiscountPercent ?? this.getDiscountPercent,
      isActive: isActive ?? this.isActive,
      activeFrom: activeFrom ?? this.activeFrom,
      activeTo: activeTo ?? this.activeTo,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        billAmountPaise,
        billDiscountPercent,
        itemCode,
        itemName,
        buyQty,
        onRatePaise,
        buyDiscPercent,
        discAmountPaise,
        discountedItemCode,
        discountedItemName,
        getQty,
        getDiscountPercent,
        isActive,
        activeFrom,
        activeTo,
      ];
}
