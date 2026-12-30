import 'package:equatable/equatable.dart';

/// Immutable Item Master record.
/// All money values are stored strictly in integer paise; percentages as integer.
class PosItem extends Equatable {
  const PosItem({
    required this.id,
    required this.name,
    required this.department,
    required this.menuName,
    required this.saleUnit,
    required this.saleUnitFactor,
    required this.purchaseUnit,
    required this.purchaseUnitFactor,
    required this.saleRatePaise,
    required this.mrpPaise,
    required this.happyHourRatePaise,
    required this.purchaseRatePaise,
    required this.openingStock,
    this.morningTimeFrom = '',
    this.morningTimeTo = '',
    this.eveningTimeFrom = '',
    this.eveningTimeTo = '',
    required this.closingStock,
    required this.leastQuantity,
    required this.reorderLevel,
    required this.nextReorderLevel,
    required this.gstPercent,
    required this.taxType,
    required this.onlineRatePaise,
    required this.displayOnScreen,
    required this.colorValue,
    required this.isInventoryItem,
    required this.printInCoupon,
    required this.productionBranch,
    required this.hsnCode,
    required this.parentItemCode,
    required this.displayLocation,
    required this.validityDays,
    required this.weight,
    required this.itemType,
    required this.departmentStock,
    required this.expiryApplied,
    required this.inventoryType,
    required this.prepMinutes,
    required this.salesmanSharePercent,
    required this.remark,
    required this.ingredient,
    required this.localName,
    required this.picturePath,
  });

  final String id;
  final String name;
  final String department;
  final String menuName;
  final String saleUnit;
  final String saleUnitFactor;
  final String purchaseUnit;
  final String purchaseUnitFactor;
  final int saleRatePaise;
  final int mrpPaise;
  final int happyHourRatePaise;
  final int purchaseRatePaise;
  final String openingStock;
  final String morningTimeFrom;
  final String morningTimeTo;
  final String eveningTimeFrom;
  final String eveningTimeTo;
  final String closingStock;
  final String leastQuantity;
  final String reorderLevel;
  final String nextReorderLevel;
  final int gstPercent;
  final String taxType;
  final int onlineRatePaise;
  final bool displayOnScreen;
  final int colorValue;
  final bool isInventoryItem;
  final bool printInCoupon;
  final String productionBranch;
  final String hsnCode;
  final String parentItemCode;
  final int displayLocation;
  final int validityDays;
  final String weight;
  final String itemType;
  final bool departmentStock;
  final bool expiryApplied;
  final String inventoryType;
  final String prepMinutes;
  final int salesmanSharePercent;
  final String remark;
  final String ingredient;
  final String localName;
  final String picturePath;

  PosItem copyWith({
    String? id,
    String? name,
    String? department,
    String? menuName,
    String? saleUnit,
    String? saleUnitFactor,
    String? purchaseUnit,
    String? purchaseUnitFactor,
    int? saleRatePaise,
    int? mrpPaise,
    int? happyHourRatePaise,
    int? purchaseRatePaise,
    String? openingStock,
    String? morningTimeFrom,
    String? morningTimeTo,
    String? eveningTimeFrom,
    String? eveningTimeTo,
    String? closingStock,
    String? leastQuantity,
    String? reorderLevel,
    String? nextReorderLevel,
    int? gstPercent,
    String? taxType,
    int? onlineRatePaise,
    bool? displayOnScreen,
    int? colorValue,
    bool? isInventoryItem,
    bool? printInCoupon,
    String? productionBranch,
    String? hsnCode,
    String? parentItemCode,
    int? displayLocation,
    int? validityDays,
    String? weight,
    String? itemType,
    bool? departmentStock,
    bool? expiryApplied,
    String? inventoryType,
    String? prepMinutes,
    int? salesmanSharePercent,
    String? remark,
    String? ingredient,
    String? localName,
    String? picturePath,
  }) {
    return PosItem(
      id: id ?? this.id,
      name: name ?? this.name,
      department: department ?? this.department,
      menuName: menuName ?? this.menuName,
      saleUnit: saleUnit ?? this.saleUnit,
      saleUnitFactor: saleUnitFactor ?? this.saleUnitFactor,
      purchaseUnit: purchaseUnit ?? this.purchaseUnit,
      purchaseUnitFactor: purchaseUnitFactor ?? this.purchaseUnitFactor,
      saleRatePaise: saleRatePaise ?? this.saleRatePaise,
      mrpPaise: mrpPaise ?? this.mrpPaise,
      happyHourRatePaise: happyHourRatePaise ?? this.happyHourRatePaise,
      purchaseRatePaise: purchaseRatePaise ?? this.purchaseRatePaise,
      openingStock: openingStock ?? this.openingStock,
      morningTimeFrom: morningTimeFrom ?? this.morningTimeFrom,
      morningTimeTo: morningTimeTo ?? this.morningTimeTo,
      eveningTimeFrom: eveningTimeFrom ?? this.eveningTimeFrom,
      eveningTimeTo: eveningTimeTo ?? this.eveningTimeTo,
      closingStock: closingStock ?? this.closingStock,
      leastQuantity: leastQuantity ?? this.leastQuantity,
      reorderLevel: reorderLevel ?? this.reorderLevel,
      nextReorderLevel: nextReorderLevel ?? this.nextReorderLevel,
      gstPercent: gstPercent ?? this.gstPercent,
      taxType: taxType ?? this.taxType,
      onlineRatePaise: onlineRatePaise ?? this.onlineRatePaise,
      displayOnScreen: displayOnScreen ?? this.displayOnScreen,
      colorValue: colorValue ?? this.colorValue,
      isInventoryItem: isInventoryItem ?? this.isInventoryItem,
      printInCoupon: printInCoupon ?? this.printInCoupon,
      productionBranch: productionBranch ?? this.productionBranch,
      hsnCode: hsnCode ?? this.hsnCode,
      parentItemCode: parentItemCode ?? this.parentItemCode,
      displayLocation: displayLocation ?? this.displayLocation,
      validityDays: validityDays ?? this.validityDays,
      weight: weight ?? this.weight,
      itemType: itemType ?? this.itemType,
      departmentStock: departmentStock ?? this.departmentStock,
      expiryApplied: expiryApplied ?? this.expiryApplied,
      inventoryType: inventoryType ?? this.inventoryType,
      prepMinutes: prepMinutes ?? this.prepMinutes,
      salesmanSharePercent: salesmanSharePercent ?? this.salesmanSharePercent,
      remark: remark ?? this.remark,
      ingredient: ingredient ?? this.ingredient,
      localName: localName ?? this.localName,
      picturePath: picturePath ?? this.picturePath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        department,
        menuName,
        saleUnit,
        saleUnitFactor,
        purchaseUnit,
        purchaseUnitFactor,
        saleRatePaise,
        mrpPaise,
        happyHourRatePaise,
        purchaseRatePaise,
        openingStock,
        morningTimeFrom,
        morningTimeTo,
        eveningTimeFrom,
        eveningTimeTo,
        closingStock,
        leastQuantity,
        reorderLevel,
        nextReorderLevel,
        gstPercent,
        taxType,
        onlineRatePaise,
        displayOnScreen,
        colorValue,
        isInventoryItem,
        printInCoupon,
        productionBranch,
        hsnCode,
        parentItemCode,
        displayLocation,
        validityDays,
        weight,
        itemType,
        departmentStock,
        expiryApplied,
        inventoryType,
        prepMinutes,
        salesmanSharePercent,
        remark,
        ingredient,
        localName,
        picturePath,
      ];
}
