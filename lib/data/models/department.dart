import 'package:equatable/equatable.dart';

/// Immutable counter option referenced by [Department].
class CounterLookupOption extends Equatable {
  const CounterLookupOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Immutable Department Master / Menu Master record (under Group Master).
class Department extends Equatable {
  const Department({
    required this.id,
    required this.name,
    this.displayOnScreen = true,
    this.displayLocation = 1,
    this.colorValue = 0xFFFFFFFF,
    this.counterId = '0',
    this.kitchenPrinterName = '',
    this.printYourNumber = false,
    this.discountPercent = 0,
    this.updateDiscount = false,
  });

  final String id;
  final String name;
  final bool displayOnScreen;
  final int displayLocation;
  final int colorValue;
  final String counterId;
  final String kitchenPrinterName;
  final bool printYourNumber;
  final int discountPercent;
  final bool updateDiscount;

  Department copyWith({
    String? id,
    String? name,
    bool? displayOnScreen,
    int? displayLocation,
    int? colorValue,
    String? counterId,
    String? kitchenPrinterName,
    bool? printYourNumber,
    int? discountPercent,
    bool? updateDiscount,
  }) {
    return Department(
      id: id ?? this.id,
      name: name ?? this.name,
      displayOnScreen: displayOnScreen ?? this.displayOnScreen,
      displayLocation: displayLocation ?? this.displayLocation,
      colorValue: colorValue ?? this.colorValue,
      counterId: counterId ?? this.counterId,
      kitchenPrinterName: kitchenPrinterName ?? this.kitchenPrinterName,
      printYourNumber: printYourNumber ?? this.printYourNumber,
      discountPercent: discountPercent ?? this.discountPercent,
      updateDiscount: updateDiscount ?? this.updateDiscount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        displayOnScreen,
        displayLocation,
        colorValue,
        counterId,
        kitchenPrinterName,
        printYourNumber,
        discountPercent,
        updateDiscount,
      ];
}
