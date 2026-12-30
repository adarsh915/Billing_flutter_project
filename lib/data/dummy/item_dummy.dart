import '../models/pos_item.dart';

/// Reference dropdown options for Item Master.
const List<String> itemDepartmentsDummy = [
  'SNACKS1',
  'BASKET',
  'SNACKS',
  'BEVERAGES',
  'CHOCOLATES',
  'SWEETS',
];

const List<String> itemMenusDummy = [
  'NAMKEEN',
  'BREAKFAST',
  'LUNCH',
  'DINNER',
  'BEVERAGES',
  'DESSERTS',
];

const List<String> itemUnitsDummy = [
  'KGS',
  'PCS',
  'GM',
  'LTR',
  'ML',
  'BOX',
  'PKT',
];

const List<int> itemGstRatesDummy = [0, 5, 12, 18, 28];

const List<String> itemTaxTypesDummy = [
  'Value Added',
  'Inclusive',
  'Exclusive',
  'Exempt',
];

const List<String> itemBranchesDummy = [
  'BRIJBHOG MOTI KATRA',
  'Main Branch',
  'Connaught Place Outlet',
  'Mall Road Branch',
];

const List<String> itemTypesDummy = [
  'Finished',
  'Raw Material',
  'Semi-Finished',
  'Combo',
  'Service',
];

const List<String> itemInventoryTypesDummy = ['Q', 'A', 'N'];

const List<String> _sampleNames = [
  'MASALA PEANUTS',
  'Kaju Katli',
  'Aloo Bhujia',
  'Moong Dal',
  'Butter Cookies',
  'Dark Chocolate Bar',
  'Mango Drink',
  'Cold Coffee',
  'Paneer Puff',
  'Samosa Classic',
  'Besan Laddu',
  'Roasted Almonds',
];

/// Generates 500+ realistic Indian retail/restaurant items for virtualized lookup testing.
List<PosItem> generateDummyItems({int count = 520}) {
  final items = <PosItem>[
    const PosItem(
      id: 'HEENG',
      name: 'HING JEERA PEANUTS',
      department: 'SNACKS1',
      menuName: 'NAMKEEN',
      saleUnit: 'KGS',
      saleUnitFactor: '1',
      purchaseUnit: 'KGS',
      purchaseUnitFactor: '1',
      saleRatePaise: 17000,
      mrpPaise: 17000,
      happyHourRatePaise: 0,
      purchaseRatePaise: 0,
      openingStock: '0',
      morningTimeFrom: '09:00 AM',
      morningTimeTo: '12:00 PM',
      eveningTimeFrom: '05:00 PM',
      eveningTimeTo: '09:00 PM',
      closingStock: '0',
      leastQuantity: '1',
      reorderLevel: '0',
      nextReorderLevel: '0',
      gstPercent: 5,
      taxType: 'Value Added',
      onlineRatePaise: 0,
      displayOnScreen: true,
      colorValue: 0xFFFFFFFF,
      isInventoryItem: false,
      printInCoupon: true,
      productionBranch: 'BRIJBHOG MOTI KATRA',
      hsnCode: '170490',
      parentItemCode: 'HEENG',
      displayLocation: 0,
      validityDays: 60,
      weight: '500 GM',
      itemType: 'Finished',
      departmentStock: false,
      expiryApplied: true,
      inventoryType: 'Q',
      prepMinutes: '',
      salesmanSharePercent: 0,
      remark: '',
      ingredient: '',
      localName: '',
      picturePath: '',
    ),
  ];

  const gstCycle = [5, 12, 18];
  for (var i = 1; i < count; i++) {
    final baseName = _sampleNames[i % _sampleNames.length].toUpperCase();
    final dept = itemDepartmentsDummy[i % itemDepartmentsDummy.length];
    final menu = itemMenusDummy[i % itemMenusDummy.length];
    final unit = itemUnitsDummy[i % itemUnitsDummy.length];
    final gst = gstCycle[i % gstCycle.length];
    final rateRupees = 40 + (i % 45) * 15;
    final code = 'ITM${i.toString().padLeft(4, '0')}';

    items.add(
      PosItem(
        id: code,
        name: '$baseName #$i',
        department: dept,
        menuName: menu,
        saleUnit: unit,
        saleUnitFactor: '1',
        purchaseUnit: unit,
        purchaseUnitFactor: '1',
        saleRatePaise: rateRupees * 100,
        mrpPaise: (rateRupees + 10) * 100,
        happyHourRatePaise: 0,
        purchaseRatePaise: (rateRupees - 15) * 100,
        openingStock: '${(i % 20) * 2}',
        morningTimeFrom: '',
        morningTimeTo: '',
        eveningTimeFrom: '',
        eveningTimeTo: '',
        closingStock: '${(i % 15) * 2}',
        leastQuantity: '1',
        reorderLevel: '5',
        nextReorderLevel: '10',
        gstPercent: gst,
        taxType: 'Value Added',
        onlineRatePaise: 0,
        displayOnScreen: true,
        colorValue: 0xFFFFFFFF,
        isInventoryItem: i.isEven,
        printInCoupon: true,
        productionBranch: itemBranchesDummy[i % itemBranchesDummy.length],
        hsnCode: '210690',
        parentItemCode: code,
        displayLocation: i % 10,
        validityDays: 30 + (i % 4) * 30,
        weight: i.isEven ? '250 GM' : '500 GM',
        itemType: 'Finished',
        departmentStock: false,
        expiryApplied: true,
        inventoryType: 'Q',
        prepMinutes: '',
        salesmanSharePercent: 0,
        remark: '',
        ingredient: '',
        localName: '',
        picturePath: '',
      ),
    );
  }

  return items;
}
