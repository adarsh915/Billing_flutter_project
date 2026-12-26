import 'package:equatable/equatable.dart';

/// A single component line inside a Combo Item.
/// Money is stored strictly as integer paise (`ratePaise`).
class ComboLine extends Equatable {
  const ComboLine({
    required this.itemCode,
    required this.itemName,
    required this.qty,
    required this.ratePaise,
  });

  final String itemCode;
  final String itemName;
  final int qty;
  final int ratePaise;

  /// Derived line total in integer paise.
  int get amountPaise => qty * ratePaise;

  ComboLine copyWith({
    String? itemCode,
    String? itemName,
    int? qty,
    int? ratePaise,
  }) {
    return ComboLine(
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      qty: qty ?? this.qty,
      ratePaise: ratePaise ?? this.ratePaise,
    );
  }

  @override
  List<Object?> get props => [itemCode, itemName, qty, ratePaise];
}

/// Immutable Combo Item draft/record.
class ComboItem extends Equatable {
  const ComboItem({
    required this.id,
    required this.validTill,
    required this.lines,
  });

  final String id;
  final DateTime validTill;
  final List<ComboLine> lines;

  /// Derived grand total in integer paise.
  int get totalAmountPaise =>
      lines.fold(0, (sum, line) => sum + line.amountPaise);

  ComboItem copyWith({
    String? id,
    DateTime? validTill,
    List<ComboLine>? lines,
  }) {
    return ComboItem(
      id: id ?? this.id,
      validTill: validTill ?? this.validTill,
      lines: lines ?? this.lines,
    );
  }

  @override
  List<Object?> get props => [id, validTill, lines];
}
