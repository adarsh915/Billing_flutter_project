import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../data/models/bill_setup.dart';
import '../../../widgets/utility_popup_box.dart';
import 'bill_setup_controls.dart';

/// Single-stack Column 1 scaling cleanly via `BillSetupMetrics` with zero vertical scroll.
class BillSetupCompanyColumn extends StatelessWidget {
  const BillSetupCompanyColumn({
    super.key,
    required this.metrics,
    required this.setup,
    required this.companies,
    required this.languageFonts,
    required this.headingCtrl,
    required this.titleCtrl,
    required this.addressCtrl,
    required this.stateCtrl,
    required this.gstnCtrl,
    required this.footer1Ctrl,
    required this.footer2Ctrl,
    required this.orderFooterCtrl,
    required this.startBillCtrl,
    required this.startSaleOrderCtrl,
    required this.startItemCtrl,
    required this.bgImageCtrl,
    required this.onCompanyChanged,
    required this.onPickBackgroundPreset,
    required this.onSetupChanged,
  });

  final BillSetupMetrics metrics;
  final BillSetup setup;
  final List<String> companies;
  final List<String> languageFonts;

  final TextEditingController headingCtrl;
  final TextEditingController titleCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController stateCtrl;
  final TextEditingController gstnCtrl;
  final TextEditingController footer1Ctrl;
  final TextEditingController footer2Ctrl;
  final TextEditingController orderFooterCtrl;
  final TextEditingController startBillCtrl;
  final TextEditingController startSaleOrderCtrl;
  final TextEditingController startItemCtrl;
  final TextEditingController bgImageCtrl;

  final ValueChanged<String> onCompanyChanged;
  final VoidCallback onPickBackgroundPreset;
  final ValueChanged<BillSetup> onSetupChanged;

  static final _digitsOnly = [FilteringTextInputFormatter.digitsOnly];
  static const double _labelWidth = 138;
  static const double _numberBoxWidth = 114;
  static const double _yesNoWidth = 66;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    final companyItems = companies.contains(setup.companyName)
        ? companies
        : [setup.companyName, ...companies];
    final fontItems = languageFonts.contains(setup.languageFont)
        ? languageFonts
        : [setup.languageFont, ...languageFonts];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: metrics.companyBannerHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
          decoration: BoxDecoration(
            color: posColors.headerBackground,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          ),
          child: Row(
            children: [
              Icon(
                Icons.apartment_rounded,
                size: 18,
                color: posColors.onHeader,
              ),
              const SizedBox(width: AppSizes.spaceSm),
              Text(
                'Company',
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  color: posColors.onHeader,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: AppSizes.spaceMd),
              Expanded(
                child: UtilityPopupBox<String>(
                  value: setup.companyName,
                  items: companyItems,
                  closedLabel: setup.companyName,
                  itemLabelBuilder: (v) => v,
                  height: metrics.companyBoxHeight,
                  fontSize: metrics.fontSize,
                  onSelected: onCompanyChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 1),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Heading 1 :',
          labelWidth: _labelWidth,
          controller: headingCtrl,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Title :',
          labelWidth: _labelWidth,
          controller: titleCtrl,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Address :',
          labelWidth: _labelWidth,
          controller: addressCtrl,
          maxLines: metrics.addressHeight >= 48 ? 3 : 2,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'State :',
          labelWidth: _labelWidth,
          controller: stateCtrl,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'GSTN & PAN No. :',
          labelWidth: _labelWidth,
          controller: gstnCtrl,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Footer 1 :',
          labelWidth: _labelWidth,
          controller: footer1Ctrl,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Footer 2 :',
          labelWidth: _labelWidth,
          controller: footer2Ctrl,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Order Footer :',
          labelWidth: _labelWidth,
          controller: orderFooterCtrl,
        ),
        BillSetupDropdownRow<AmtQtyFlag>(
          metrics: metrics,
          label: 'Amt/Qty Flag :',
          labelWidth: _labelWidth,
          alignLeftWithLabelWidth: true,
          fieldWidth: _yesNoWidth,
          value: setup.amtQtyFlag,
          items: AmtQtyFlag.values,
          closedLabelBuilder: (v) => v.code,
          labelBuilder: (v) => v.label,
          onChanged: (v) => onSetupChanged(setup.copyWith(amtQtyFlag: v)),
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Start Bill No :',
          labelWidth: _labelWidth,
          fieldWidth: _numberBoxWidth,
          controller: startBillCtrl,
          textAlign: TextAlign.right,
          keyboardType: TextInputType.number,
          inputFormatters: _digitsOnly,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Start Sale Order No :',
          labelWidth: _labelWidth,
          fieldWidth: _numberBoxWidth,
          controller: startSaleOrderCtrl,
          textAlign: TextAlign.right,
          keyboardType: TextInputType.number,
          inputFormatters: _digitsOnly,
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Start Item No :',
          labelWidth: _labelWidth,
          fieldWidth: _numberBoxWidth,
          controller: startItemCtrl,
          textAlign: TextAlign.right,
          keyboardType: TextInputType.number,
          inputFormatters: _digitsOnly,
          textColor: posColors.cancelIcon,
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          label: 'Cash Drawer Y/N :',
          labelWidth: _labelWidth,
          alignLeftWithLabelWidth: true,
          fieldWidth: _yesNoWidth,
          value: setup.cashDrawerEnabled,
          onChanged: (v) =>
              onSetupChanged(setup.copyWith(cashDrawerEnabled: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          label: 'Auto Day Open :',
          labelWidth: _labelWidth,
          alignLeftWithLabelWidth: true,
          fieldWidth: _yesNoWidth,
          value: setup.autoDayOpen,
          onChanged: (v) => onSetupChanged(setup.copyWith(autoDayOpen: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          label: 'Print Rate in Coupon :',
          labelWidth: _labelWidth,
          alignLeftWithLabelWidth: true,
          fieldWidth: _yesNoWidth,
          value: setup.printRateInCoupon,
          onChanged: (v) =>
              onSetupChanged(setup.copyWith(printRateInCoupon: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          label: 'Print Estimate :',
          labelWidth: _labelWidth,
          alignLeftWithLabelWidth: true,
          fieldWidth: _yesNoWidth,
          value: setup.printEstimate,
          onChanged: (v) => onSetupChanged(setup.copyWith(printEstimate: v)),
        ),
        BillSetupYesNoRow(
          metrics: metrics,
          label: 'Bill with Stock :',
          labelWidth: _labelWidth,
          alignLeftWithLabelWidth: true,
          fieldWidth: _yesNoWidth,
          value: setup.billWithStock,
          onChanged: (v) => onSetupChanged(setup.copyWith(billWithStock: v)),
        ),
        BillSetupDropdownRow<String>(
          metrics: metrics,
          label: 'Language Font :',
          labelWidth: _labelWidth,
          alignLeftWithLabelWidth: true,
          fieldWidth: 0,
          value: setup.languageFont,
          items: fontItems,
          labelBuilder: (v) => v,
          onChanged: (v) => onSetupChanged(setup.copyWith(languageFont: v)),
        ),
        BillSetupTextRow(
          metrics: metrics,
          label: 'Background Image :',
          labelWidth: _labelWidth,
          controller: bgImageCtrl,
          trailing: SizedBox(
            width: 28,
            height: metrics.inputHeight,
            child: FilledButton(
              onPressed: onPickBackgroundPreset,
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: posColors.cancelBg,
                foregroundColor: posColors.cancelIcon,
                side: BorderSide(color: posColors.cancelIcon),
                shape: RoundedRectangleBorder(
                  borderRadius:
                      BorderRadius.circular(AppSizes.masterFieldRadius),
                ),
              ),
              child: Text(
                '?',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: posColors.cancelIcon,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
