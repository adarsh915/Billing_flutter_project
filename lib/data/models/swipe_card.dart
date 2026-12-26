import 'package:equatable/equatable.dart';

/// Immutable Swipe Card Master record.
/// Points and discount percentages are stored strictly as integers; meal time slots as labels.
class SwipeCard extends Equatable {
  const SwipeCard({
    required this.id,
    required this.cardName,
    required this.cardType,
    required this.points,
    required this.customerMobile,
    required this.customerName,
    required this.address1,
    required this.address2,
    required this.discountPercent,
    required this.bfFrom,
    required this.bfTo,
    required this.lunchFrom,
    required this.lunchTo,
    required this.dinnerFrom,
    required this.dinnerTo,
  });

  final String id;
  final String cardName;
  final String cardType;
  final int points;
  final String customerMobile;
  final String customerName;
  final String address1;
  final String address2;
  final int discountPercent;
  final String bfFrom;
  final String bfTo;
  final String lunchFrom;
  final String lunchTo;
  final String dinnerFrom;
  final String dinnerTo;

  SwipeCard copyWith({
    String? id,
    String? cardName,
    String? cardType,
    int? points,
    String? customerMobile,
    String? customerName,
    String? address1,
    String? address2,
    int? discountPercent,
    String? bfFrom,
    String? bfTo,
    String? lunchFrom,
    String? lunchTo,
    String? dinnerFrom,
    String? dinnerTo,
  }) {
    return SwipeCard(
      id: id ?? this.id,
      cardName: cardName ?? this.cardName,
      cardType: cardType ?? this.cardType,
      points: points ?? this.points,
      customerMobile: customerMobile ?? this.customerMobile,
      customerName: customerName ?? this.customerName,
      address1: address1 ?? this.address1,
      address2: address2 ?? this.address2,
      discountPercent: discountPercent ?? this.discountPercent,
      bfFrom: bfFrom ?? this.bfFrom,
      bfTo: bfTo ?? this.bfTo,
      lunchFrom: lunchFrom ?? this.lunchFrom,
      lunchTo: lunchTo ?? this.lunchTo,
      dinnerFrom: dinnerFrom ?? this.dinnerFrom,
      dinnerTo: dinnerTo ?? this.dinnerTo,
    );
  }

  @override
  List<Object?> get props => [
        id,
        cardName,
        cardType,
        points,
        customerMobile,
        customerName,
        address1,
        address2,
        discountPercent,
        bfFrom,
        bfTo,
        lunchFrom,
        lunchTo,
        dinnerFrom,
        dinnerTo,
      ];
}
