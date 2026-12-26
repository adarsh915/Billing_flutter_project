import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../data/models/bill_setup.dart';
import 'bill_setup_controls.dart';

/// Column 2 of Bill Setup scaling cleanly via `BillSetupMetrics`.
class BillSetupRulesColumn extends StatelessWidget {
  const BillSetupRulesColumn({
    super.key,
    required this.metrics,
    required this.setup,
    required this.pointUnitsCtrl,
    required this.pointAmountCtrl,
    required this.happyStartCtrl,
    required this.happyEndCtrl,
    required this.cessCtrl,
    required this.sChargeCtrl,
    required this.sTaxCtrl,
    required this.onSetupChanged,
  });

  final BillSetupMetrics metrics;
  final BillSetup setup;
  final TextEditingController pointUnitsCtrl;
  final TextEditingController pointAmountCtrl;
  final TextEditingController happyStartCtrl;
  final TextEditingController happyEndCtrl;
  final TextEditingController cessCtrl;
  final TextEditingController sChargeCtrl;
  final TextEditingController sTaxCtrl;
  final ValueChanged<BillSetup> onSetupChanged;

  static const double _boxWidth = 66;
  static final _digitsOnly = [FilteringTextInputFormatter.digitsOnly];
  static final _decimalFilter = [
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.adjust_rounded,
          label: 'Bill Round :',
          value: setup.billRound,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(billRound: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.local_offer_outlined,
          label: 'Discount on bill :',
          value: setup.discountOnBill,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(discountOnBill: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.refresh_rounded,
          label: 'Daily Bill Zero ?',
          value: setup.dailyBillZero,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(dailyBillZero: v)),
        ),
        BillSetupDropdownRow<BillingType>(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.storefront_outlined,
          label: 'Billing Type (Retail/Books/Garm/F.Court/Mob/Mess)',
          value: setup.billingType,
          fieldWidth: _boxWidth,
          items: BillingType.values,
          closedLabelBuilder: (v) => v.code,
          labelBuilder: (v) => v.label,
          onChanged: (v) => onSetupChanged(setup.copyWith(billingType: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.credit_card_outlined,
          label: 'Cash Less Billing',
          value: setup.cashLessBilling,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(cashLessBilling: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.account_balance_outlined,
          label: 'GST Y/N',
          value: setup.gstEnabled,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(gstEnabled: v)),
        ),
        BillSetupDropdownRow<GstCalculationType>(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.percent_rounded,
          label: 'GST Type (A=Add on, V=Value Added)',
          value: setup.gstType,
          fieldWidth: _boxWidth,
          items: GstCalculationType.values,
          closedLabelBuilder: (v) => v.code,
          labelBuilder: (v) => v.label,
          onChanged: (v) => onSetupChanged(setup.copyWith(gstType: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.merge_type_rounded,
          label: 'Merge Item In Bill',
          value: setup.mergeItemInBill,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(mergeItemInBill: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.confirmation_number_outlined,
          label: 'Coupon Numbering',
          value: setup.couponNumbering,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(couponNumbering: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.access_time_rounded,
          label: 'Print Time On Bill',
          value: setup.printTimeOnBill,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(printTimeOnBill: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.receipt_long_outlined,
          label: 'Print GST details?',
          value: setup.printGstDetails,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(printGstDetails: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.qr_code_2_rounded,
          label: 'Print Expiry on Barcode',
          value: setup.printExpiryOnBarcode,
          fieldWidth: _boxWidth,
          onChanged: (v) =>
              onSetupChanged(setup.copyWith(printExpiryOnBarcode: v)),
        ),
        BillSetupPairedRow(
          metrics: metrics,
          icon: Icons.loyalty_outlined,
          label: '1 Point Value',
          middleLabel: 'Of',
          totalWidth: 114,
          leftController: pointUnitsCtrl,
          rightController: pointAmountCtrl,
          leftFormatters: _digitsOnly,
          rightFormatters: _decimalFilter,
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.print_outlined,
          label: 'Print Token Same',
          value: setup.printTokenSame,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(printTokenSame: v)),
        ),
        BillSetupPairedRow(
          metrics: metrics,
          icon: Icons.schedule_rounded,
          label: 'Happy Hour',
          totalWidth: 114,
          leftController: happyStartCtrl,
          rightController: happyEndCtrl,
          leftFormatters: _digitsOnly,
          rightFormatters: _digitsOnly,
        ),
        BillSetupNumberRow(
          metrics: metrics,
          icon: Icons.trending_up_rounded,
          label: 'Cess % :',
          controller: cessCtrl,
          fieldWidth: _boxWidth,
          inputFormatters: _digitsOnly,
        ),
        BillSetupNumberRow(
          metrics: metrics,
          icon: Icons.payments_outlined,
          label: 'S.Charge % :',
          controller: sChargeCtrl,
          fieldWidth: _boxWidth,
          inputFormatters: _digitsOnly,
        ),
        BillSetupNumberRow(
          metrics: metrics,
          icon: Icons.calculate_outlined,
          label: 'S.Tax % :',
          controller: sTaxCtrl,
          fieldWidth: _boxWidth,
          inputFormatters: _digitsOnly,
        ),
      ],
    );
  }
}

/// Column 3 of Bill Setup scaling cleanly via `BillSetupMetrics`.
class BillSetupPrefixColumn extends StatelessWidget {
  const BillSetupPrefixColumn({
    super.key,
    required this.metrics,
    required this.setup,
    required this.billPrefixCtrl,
    required this.defaultQtyCtrl,
    required this.smartCardCostCtrl,
    required this.placeOfSupplyCtrl,
    required this.onSetupChanged,
  });

  final BillSetupMetrics metrics;
  final BillSetup setup;
  final TextEditingController billPrefixCtrl;
  final TextEditingController defaultQtyCtrl;
  final TextEditingController smartCardCostCtrl;
  final TextEditingController placeOfSupplyCtrl;
  final ValueChanged<BillSetup> onSetupChanged;

  static const double _boxWidth = 66;
  static const double _wideBoxWidth = 112;
  static const double _placeBoxWidth = 148;
  static final _digitsOnly = [FilteringTextInputFormatter.digitsOnly];
  static final _decimalFilter = [
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}$')),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        BillSetupNumberRow(
          metrics: metrics,
          icon: Icons.tag_rounded,
          label: 'Bill Prefix :',
          controller: billPrefixCtrl,
          fieldWidth: _wideBoxWidth,
          keyboardType: TextInputType.text,
          textAlign: TextAlign.left,
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.print_disabled_outlined,
          label: 'Printer Back Skip :',
          value: setup.printerBackSkip,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(printerBackSkip: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.touch_app_outlined,
          label: 'Touch Screen Billing :',
          value: setup.touchScreenBilling,
          fieldWidth: _boxWidth,
          onChanged: (v) =>
              onSetupChanged(setup.copyWith(touchScreenBilling: v)),
        ),
        BillSetupNumberRow(
          metrics: metrics,
          icon: Icons.format_list_numbered_rounded,
          label: 'Default Bill Qty',
          controller: defaultQtyCtrl,
          fieldWidth: _boxWidth,
          inputFormatters: _digitsOnly,
        ),
        BillSetupNumberRow(
          metrics: metrics,
          icon: Icons.credit_score_outlined,
          label: 'Smart Card Cost',
          controller: smartCardCostCtrl,
          fieldWidth: _boxWidth,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: _decimalFilter,
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.menu_book_outlined,
          label: 'Electronic Journal',
          value: setup.electronicJournal,
          fieldWidth: _boxWidth,
          onChanged: (v) =>
              onSetupChanged(setup.copyWith(electronicJournal: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.exposure_zero_rounded,
          label: 'Sale Order Zero',
          value: setup.saleOrderZero,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(saleOrderZero: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.history_rounded,
          label: 'Back Date Sale',
          value: setup.backDateSale,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(backDateSale: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          useRulesSpacing: true,
          icon: Icons.edit_note_rounded,
          label: 'Change After Bill',
          value: setup.changeAfterBill,
          fieldWidth: _boxWidth,
          onChanged: (v) => onSetupChanged(setup.copyWith(changeAfterBill: v)),
        ),
        BillSetupNumberRow(
          metrics: metrics,
          icon: Icons.place_outlined,
          label: 'Place of Supply',
          controller: placeOfSupplyCtrl,
          fieldWidth: _placeBoxWidth,
          keyboardType: TextInputType.text,
          textAlign: TextAlign.left,
        ),
      ],
    );
  }
}
