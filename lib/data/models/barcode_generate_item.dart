import 'package:equatable/equatable.dart';

import 'pos_item.dart';

/// Immutable row entry for the Barcode Generate screen.
/// All money values are stored strictly in integer paise.
class BarcodeGenerateItem extends Equatable {
  const BarcodeGenerateItem({
    required this.code,
    required this.name,
    required this.department,
    required this.menuName,
    required this.mrpPaise,
    required this.saleRatePaise,
    required this.ingredients,
    required this.weight,
    required this.mfgDate,
    required this.barcodeQty,
  });

  factory BarcodeGenerateItem.fromPosItem(
    PosItem item, {
    required DateTime mfgDate,
    int barcodeQty = 0,
  }) {
    return BarcodeGenerateItem(
      code: item.id,
      name: item.name,
      department: item.department,
      menuName: item.menuName,
      mrpPaise: item.mrpPaise,
      saleRatePaise: item.saleRatePaise,
      ingredients: item.ingredient,
      weight: item.weight,
      mfgDate: mfgDate,
      barcodeQty: barcodeQty,
    );
  }

  final String code;
  final String name;
  final String department;
  final String menuName;
  final int mrpPaise;
  final int saleRatePaise;
  final String ingredients;
  final String weight;
  final DateTime mfgDate;
  final int barcodeQty;

  BarcodeGenerateItem copyWith({
    String? code,
    String? name,
    String? department,
    String? menuName,
    int? mrpPaise,
    int? saleRatePaise,
    String? ingredients,
    String? weight,
    DateTime? mfgDate,
    int? barcodeQty,
  }) {
    return BarcodeGenerateItem(
      code: code ?? this.code,
      name: name ?? this.name,
      department: department ?? this.department,
      menuName: menuName ?? this.menuName,
      mrpPaise: mrpPaise ?? this.mrpPaise,
      saleRatePaise: saleRatePaise ?? this.saleRatePaise,
      ingredients: ingredients ?? this.ingredients,
      weight: weight ?? this.weight,
      mfgDate: mfgDate ?? this.mfgDate,
      barcodeQty: barcodeQty ?? this.barcodeQty,
    );
  }

  @override
  List<Object?> get props => [
        code,
        name,
        department,
        menuName,
        mrpPaise,
        saleRatePaise,
        ingredients,
        weight,
        mfgDate,
        barcodeQty,
      ];
}
