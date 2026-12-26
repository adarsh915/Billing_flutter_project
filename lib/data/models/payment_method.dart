import 'package:equatable/equatable.dart';

/// Immutable Payment Method Master record.
class PaymentMethod extends Equatable {
  const PaymentMethod({
    required this.id,
    required this.modeName,
    required this.isAccepted,
  });

  final String id;
  final String modeName;
  final bool isAccepted;

  PaymentMethod copyWith({
    String? id,
    String? modeName,
    bool? isAccepted,
  }) {
    return PaymentMethod(
      id: id ?? this.id,
      modeName: modeName ?? this.modeName,
      isAccepted: isAccepted ?? this.isAccepted,
    );
  }

  @override
  List<Object?> get props => [id, modeName, isAccepted];
}
