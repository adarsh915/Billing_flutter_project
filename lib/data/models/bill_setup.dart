import 'package:equatable/equatable.dart';

enum AmtQtyFlag {
  q('Q', 'Quantity First (Q)'),
  a('A', 'Amount First (A)');

  const AmtQtyFlag(this.code, this.label);
  final String code;
  final String label;
}

enum BillingType {
  r('R', 'Retail (R)'),
  b('B', 'Books (B)'),
  g('G', 'Garment (G)'),
  f('F', 'Food Court (F)'),
  m('M', 'Mobile (M)'),
  s('S', 'Mess (S)');

  const BillingType(this.code, this.label);
  final String code;
  final String label;
}

enum GstCalculationType {
  v('V', 'Value Added / Inclusive (V)'),
  a('A', 'Add On / Exclusive (A)');

  const GstCalculationType(this.code, this.label);
  final String code;
  final String label;
}

/// Immutable Bill Setup configuration. Money fields are stored strictly in integer paise.
class BillSetup extends Equatable {
  const BillSetup({
    required this.companyName,
    required this.heading1,
    required this.title,
    required this.address,
    required this.state,
    required this.gstnAndPan,
    required this.footer1,
    required this.footer2,
    required this.orderFooter,
    required this.amtQtyFlag,
    required this.startBillNo,
    required this.startSaleOrderNo,
    required this.startItemNo,
    required this.cashDrawerEnabled,
    required this.autoDayOpen,
    required this.printRateInCoupon,
    required this.printEstimate,
    required this.billWithStock,
    required this.languageFont,
    required this.backgroundImagePath,
    required this.billRound,
    required this.discountOnBill,
    required this.dailyBillZero,
    required this.billingType,
    required this.cashLessBilling,
    required this.gstEnabled,
    required this.gstType,
    required this.mergeItemInBill,
    required this.couponNumbering,
    required this.printTimeOnBill,
    required this.printGstDetails,
    required this.printExpiryOnBarcode,
    required this.pointValueUnits,
    required this.pointValueAmountPaise,
    required this.printTokenSame,
    required this.happyHourStart,
    required this.happyHourEnd,
    required this.cessPercent,
    required this.serviceChargePercent,
    required this.serviceTaxPercent,
    required this.billPrefix,
    required this.printerBackSkip,
    required this.touchScreenBilling,
    required this.defaultBillQty,
    required this.smartCardCostPaise,
    required this.electronicJournal,
    required this.saleOrderZero,
    required this.backDateSale,
    required this.changeAfterBill,
    required this.placeOfSupply,
    required this.pluActivate,
    required this.startStockIssueNo,
    required this.numberOfBills,
    required this.numberOfKots,
    required this.billPrintEnabled,
    required this.printItemInCoupon,
    required this.printExcel,
  });

  final String companyName;
  final String heading1;
  final String title;
  final String address;
  final String state;
  final String gstnAndPan;
  final String footer1;
  final String footer2;
  final String orderFooter;
  final AmtQtyFlag amtQtyFlag;
  final int startBillNo;
  final int startSaleOrderNo;
  final int startItemNo;
  final bool cashDrawerEnabled;
  final bool autoDayOpen;
  final bool printRateInCoupon;
  final bool printEstimate;
  final bool billWithStock;
  final String languageFont;
  final String backgroundImagePath;

  final bool billRound;
  final bool discountOnBill;
  final bool dailyBillZero;
  final BillingType billingType;
  final bool cashLessBilling;
  final bool gstEnabled;
  final GstCalculationType gstType;
  final bool mergeItemInBill;
  final bool couponNumbering;
  final bool printTimeOnBill;
  final bool printGstDetails;
  final bool printExpiryOnBarcode;
  final int pointValueUnits;
  final int pointValueAmountPaise;
  final bool printTokenSame;
  final int happyHourStart;
  final int happyHourEnd;
  final int cessPercent;
  final int serviceChargePercent;
  final int serviceTaxPercent;

  final String billPrefix;
  final bool printerBackSkip;
  final bool touchScreenBilling;
  final int defaultBillQty;
  final int smartCardCostPaise;
  final bool electronicJournal;
  final bool saleOrderZero;
  final bool backDateSale;
  final bool changeAfterBill;
  final String placeOfSupply;

  // Additional legacy print/numbering flags accessible via More Options
  final bool pluActivate;
  final int startStockIssueNo;
  final int numberOfBills;
  final int numberOfKots;
  final bool billPrintEnabled;
  final bool printItemInCoupon;
  final bool printExcel;

  BillSetup copyWith({
    String? companyName,
    String? heading1,
    String? title,
    String? address,
    String? state,
    String? gstnAndPan,
    String? footer1,
    String? footer2,
    String? orderFooter,
    AmtQtyFlag? amtQtyFlag,
    int? startBillNo,
    int? startSaleOrderNo,
    int? startItemNo,
    bool? cashDrawerEnabled,
    bool? autoDayOpen,
    bool? printRateInCoupon,
    bool? printEstimate,
    bool? billWithStock,
    String? languageFont,
    String? backgroundImagePath,
    bool? billRound,
    bool? discountOnBill,
    bool? dailyBillZero,
    BillingType? billingType,
    bool? cashLessBilling,
    bool? gstEnabled,
    GstCalculationType? gstType,
    bool? mergeItemInBill,
    bool? couponNumbering,
    bool? printTimeOnBill,
    bool? printGstDetails,
    bool? printExpiryOnBarcode,
    int? pointValueUnits,
    int? pointValueAmountPaise,
    bool? printTokenSame,
    int? happyHourStart,
    int? happyHourEnd,
    int? cessPercent,
    int? serviceChargePercent,
    int? serviceTaxPercent,
    String? billPrefix,
    bool? printerBackSkip,
    bool? touchScreenBilling,
    int? defaultBillQty,
    int? smartCardCostPaise,
    bool? electronicJournal,
    bool? saleOrderZero,
    bool? backDateSale,
    bool? changeAfterBill,
    String? placeOfSupply,
    bool? pluActivate,
    int? startStockIssueNo,
    int? numberOfBills,
    int? numberOfKots,
    bool? billPrintEnabled,
    bool? printItemInCoupon,
    bool? printExcel,
  }) {
    return BillSetup(
      companyName: companyName ?? this.companyName,
      heading1: heading1 ?? this.heading1,
      title: title ?? this.title,
      address: address ?? this.address,
      state: state ?? this.state,
      gstnAndPan: gstnAndPan ?? this.gstnAndPan,
      footer1: footer1 ?? this.footer1,
      footer2: footer2 ?? this.footer2,
      orderFooter: orderFooter ?? this.orderFooter,
      amtQtyFlag: amtQtyFlag ?? this.amtQtyFlag,
      startBillNo: startBillNo ?? this.startBillNo,
      startSaleOrderNo: startSaleOrderNo ?? this.startSaleOrderNo,
      startItemNo: startItemNo ?? this.startItemNo,
      cashDrawerEnabled: cashDrawerEnabled ?? this.cashDrawerEnabled,
      autoDayOpen: autoDayOpen ?? this.autoDayOpen,
      printRateInCoupon: printRateInCoupon ?? this.printRateInCoupon,
      printEstimate: printEstimate ?? this.printEstimate,
      billWithStock: billWithStock ?? this.billWithStock,
      languageFont: languageFont ?? this.languageFont,
      backgroundImagePath: backgroundImagePath ?? this.backgroundImagePath,
      billRound: billRound ?? this.billRound,
      discountOnBill: discountOnBill ?? this.discountOnBill,
      dailyBillZero: dailyBillZero ?? this.dailyBillZero,
      billingType: billingType ?? this.billingType,
      cashLessBilling: cashLessBilling ?? this.cashLessBilling,
      gstEnabled: gstEnabled ?? this.gstEnabled,
      gstType: gstType ?? this.gstType,
      mergeItemInBill: mergeItemInBill ?? this.mergeItemInBill,
      couponNumbering: couponNumbering ?? this.couponNumbering,
      printTimeOnBill: printTimeOnBill ?? this.printTimeOnBill,
      printGstDetails: printGstDetails ?? this.printGstDetails,
      printExpiryOnBarcode: printExpiryOnBarcode ?? this.printExpiryOnBarcode,
      pointValueUnits: pointValueUnits ?? this.pointValueUnits,
      pointValueAmountPaise:
          pointValueAmountPaise ?? this.pointValueAmountPaise,
      printTokenSame: printTokenSame ?? this.printTokenSame,
      happyHourStart: happyHourStart ?? this.happyHourStart,
      happyHourEnd: happyHourEnd ?? this.happyHourEnd,
      cessPercent: cessPercent ?? this.cessPercent,
      serviceChargePercent: serviceChargePercent ?? this.serviceChargePercent,
      serviceTaxPercent: serviceTaxPercent ?? this.serviceTaxPercent,
      billPrefix: billPrefix ?? this.billPrefix,
      printerBackSkip: printerBackSkip ?? this.printerBackSkip,
      touchScreenBilling: touchScreenBilling ?? this.touchScreenBilling,
      defaultBillQty: defaultBillQty ?? this.defaultBillQty,
      smartCardCostPaise: smartCardCostPaise ?? this.smartCardCostPaise,
      electronicJournal: electronicJournal ?? this.electronicJournal,
      saleOrderZero: saleOrderZero ?? this.saleOrderZero,
      backDateSale: backDateSale ?? this.backDateSale,
      changeAfterBill: changeAfterBill ?? this.changeAfterBill,
      placeOfSupply: placeOfSupply ?? this.placeOfSupply,
      pluActivate: pluActivate ?? this.pluActivate,
      startStockIssueNo: startStockIssueNo ?? this.startStockIssueNo,
      numberOfBills: numberOfBills ?? this.numberOfBills,
      numberOfKots: numberOfKots ?? this.numberOfKots,
      billPrintEnabled: billPrintEnabled ?? this.billPrintEnabled,
      printItemInCoupon: printItemInCoupon ?? this.printItemInCoupon,
      printExcel: printExcel ?? this.printExcel,
    );
  }

  @override
  List<Object?> get props => [
        companyName,
        heading1,
        title,
        address,
        state,
        gstnAndPan,
        footer1,
        footer2,
        orderFooter,
        amtQtyFlag,
        startBillNo,
        startSaleOrderNo,
        startItemNo,
        cashDrawerEnabled,
        autoDayOpen,
        printRateInCoupon,
        printEstimate,
        billWithStock,
        languageFont,
        backgroundImagePath,
        billRound,
        discountOnBill,
        dailyBillZero,
        billingType,
        cashLessBilling,
        gstEnabled,
        gstType,
        mergeItemInBill,
        couponNumbering,
        printTimeOnBill,
        printGstDetails,
        printExpiryOnBarcode,
        pointValueUnits,
        pointValueAmountPaise,
        printTokenSame,
        happyHourStart,
        happyHourEnd,
        cessPercent,
        serviceChargePercent,
        serviceTaxPercent,
        billPrefix,
        printerBackSkip,
        touchScreenBilling,
        defaultBillQty,
        smartCardCostPaise,
        electronicJournal,
        saleOrderZero,
        backDateSale,
        changeAfterBill,
        placeOfSupply,
        pluActivate,
        startStockIssueNo,
        numberOfBills,
        numberOfKots,
        billPrintEnabled,
        printItemInCoupon,
        printExcel,
      ];
}
