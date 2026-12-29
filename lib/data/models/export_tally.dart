import 'package:equatable/equatable.dart';

/// Legacy Tally export voucher categories matching the radio options.
enum TallyVoucherCategory {
  sales('Sales'),
  salesReturn('Sales Return'),
  purchase('Purchase'),
  purchaseReturn('Purchase Return'),
  voucher('Voucher'),
  saleAsPurchase('Sale As Purchase');

  const TallyVoucherCategory(this.label);
  final String label;
}

/// Output generation target (`Generate for bridge` vs `Generate for Tally`).
enum TallyExportTarget {
  bridge('Bridge Format'),
  tally('Tally XML');

  const TallyExportTarget(this.label);
  final String label;
}

/// Paymode dropdown filter (`All`, `Cash`, `Card`, `UPI`, `Credit`).
enum TallyPaymodeFilter {
  all('All'),
  cash('Cash'),
  card('Card'),
  upi('UPI'),
  credit('Credit');

  const TallyPaymodeFilter(this.label);
  final String label;
}

/// Customer/party ledger selectable via `F2` Look-Up.
class TallyCustomerAccount extends Equatable {
  const TallyCustomerAccount({
    required this.id,
    required this.code,
    required this.name,
    required this.gstin,
  });

  final String id;
  final String code;
  final String name;
  final String gstin;

  @override
  List<Object?> get props => [id, code, name, gstin];
}

/// Immutable request parameters for generating Tally/Bridge export output.
class TallyExportRequest extends Equatable {
  const TallyExportRequest({
    required this.fromDateUtc,
    required this.toDateUtc,
    required this.paymode,
    required this.category,
    required this.itemWiseSingleEntry,
    required this.taxWise,
    required this.customerCode,
    required this.target,
  });

  final DateTime fromDateUtc;
  final DateTime toDateUtc;
  final TallyPaymodeFilter paymode;
  final TallyVoucherCategory category;
  final bool itemWiseSingleEntry;
  final bool taxWise;
  final String customerCode;
  final TallyExportTarget target;

  @override
  List<Object?> get props => [
        fromDateUtc,
        toDateUtc,
        paymode,
        category,
        itemWiseSingleEntry,
        taxWise,
        customerCode,
        target,
      ];
}

/// Single accounting voucher line generated for Tally/Bridge preview.
/// All money amounts are integer paise.
class TallyVoucherLine extends Equatable {
  const TallyVoucherLine({
    required this.id,
    required this.dateUtc,
    required this.voucherNo,
    required this.category,
    required this.paymode,
    required this.customerCode,
    required this.partyLedger,
    required this.taxablePaise,
    required this.taxPaise,
    required this.netPaise,
  });

  final String id;
  final DateTime dateUtc;
  final String voucherNo;
  final TallyVoucherCategory category;
  final TallyPaymodeFilter paymode;
  final String customerCode;
  final String partyLedger;
  final int taxablePaise;
  final int taxPaise;
  final int netPaise;

  @override
  List<Object?> get props => [
        id,
        dateUtc,
        voucherNo,
        category,
        paymode,
        customerCode,
        partyLedger,
        taxablePaise,
        taxPaise,
        netPaise,
      ];
}

/// Generated Tally/Bridge export payload + summary totals in integer paise.
class TallyExportResult extends Equatable {
  const TallyExportResult({
    required this.target,
    required this.category,
    required this.vouchers,
    required this.payloadText,
    required this.totalNetPaise,
    required this.generatedAtUtc,
  });

  final TallyExportTarget target;
  final TallyVoucherCategory category;
  final List<TallyVoucherLine> vouchers;
  final String payloadText;
  final int totalNetPaise;
  final DateTime generatedAtUtc;

  @override
  List<Object?> get props => [
        target,
        category,
        vouchers,
        payloadText,
        totalNetPaise,
        generatedAtUtc,
      ];
}
