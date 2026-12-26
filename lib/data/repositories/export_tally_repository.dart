import 'package:intl/intl.dart';

import '../../core/utils/money.dart';
import '../dummy/export_tally_dummy.dart';
import '../models/export_tally.dart';

/// Contract for fetching customers and generating Tally XML or Bridge exports.
abstract class ExportTallyRepository {
  Future<List<TallyCustomerAccount>> fetchCustomers();
  Future<TallyExportResult> generateExport(TallyExportRequest request);
}

/// Dummy Tally/Bridge exporter with date, paymode, customer, and voucher filters.
class DummyExportTallyRepository implements ExportTallyRepository {
  DummyExportTallyRepository({
    this.latency = const Duration(milliseconds: 130),
    this.shouldFail = false,
  });

  final Duration latency;
  final bool shouldFail;

  static final DateFormat _tallyDateFmt = DateFormat('yyyyMMdd');
  static final DateFormat _displayDateFmt = DateFormat('dd/MM/yyyy');

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Unable to reach Tally export service');
    }
  }

  @override
  Future<List<TallyCustomerAccount>> fetchCustomers() async {
    await _delay();
    return ExportTallyDummy.customers;
  }

  @override
  Future<TallyExportResult> generateExport(TallyExportRequest request) async {
    await _delay();
    if (request.fromDateUtc.isAfter(request.toDateUtc)) {
      throw const FormatException('From Date cannot be after To Date.');
    }

    final start = DateTime.utc(
      request.fromDateUtc.year,
      request.fromDateUtc.month,
      request.fromDateUtc.day,
    );
    final endExclusive = DateTime.utc(
      request.toDateUtc.year,
      request.toDateUtc.month,
      request.toDateUtc.day + 1,
    );
    final codeFilter = request.customerCode.trim().toUpperCase();

    final matches = ExportTallyDummy.vouchers.where((v) {
      if (v.dateUtc.isBefore(start) || !v.dateUtc.isBefore(endExclusive)) {
        return false;
      }
      if (v.category != request.category) return false;
      if (request.paymode != TallyPaymodeFilter.all &&
          v.paymode != request.paymode) {
        return false;
      }
      if (codeFilter.isNotEmpty &&
          v.customerCode.toUpperCase() != codeFilter) {
        return false;
      }
      return true;
    }).toList();

    final totalNet = matches.fold(0, (sum, v) => sum + v.netPaise);
    final payload = request.target == TallyExportTarget.tally
        ? _buildTallyXml(request, matches)
        : _buildBridgeCsv(request, matches);

    return TallyExportResult(
      target: request.target,
      category: request.category,
      vouchers: matches,
      payloadText: payload,
      totalNetPaise: totalNet,
      generatedAtUtc: DateTime.now().toUtc(),
    );
  }

  String _buildTallyXml(
    TallyExportRequest req,
    List<TallyVoucherLine> rows,
  ) {
    final buf = StringBuffer()
      ..writeln('<ENVELOPE>')
      ..writeln('  <HEADER><TALLYREQUEST>Import Data</TALLYREQUEST></HEADER>')
      ..writeln('  <BODY><IMPORTDATA><REQUESTDESC>')
      ..writeln('    <REPORTNAME>Vouchers</REPORTNAME>')
      ..writeln('    <CATEGORY>${req.category.label}</CATEGORY>')
      ..writeln('    <ITEMWISESINGLE>${req.itemWiseSingleEntry}</ITEMWISESINGLE>')
      ..writeln('    <TAXWISE>${req.taxWise}</TAXWISE>')
      ..writeln('  </REQUESTDESC><REQUESTDATA>');

    for (final v in rows) {
      buf
        ..writeln('    <TALLYMESSAGE>')
        ..writeln('      <VOUCHER VCHTYPE="${v.category.label}">')
        ..writeln(
          '        <DATE>${_tallyDateFmt.format(v.dateUtc.toLocal())}</DATE>',
        )
        ..writeln('        <VOUCHERNUMBER>${v.voucherNo}</VOUCHERNUMBER>')
        ..writeln('        <PARTYLEDGERNAME>${v.partyLedger}</PARTYLEDGERNAME>')
        ..writeln('        <TAXABLE>${Money.toInputString(v.taxablePaise)}</TAXABLE>')
        ..writeln('        <TAX>${Money.toInputString(v.taxPaise)}</TAX>')
        ..writeln('        <AMOUNT>${Money.toInputString(v.netPaise)}</AMOUNT>')
        ..writeln('      </VOUCHER>')
        ..writeln('    </TALLYMESSAGE>');
    }
    buf
      ..writeln('  </REQUESTDATA></IMPORTDATA></BODY>')
      ..writeln('</ENVELOPE>');
    return buf.toString();
  }

  String _buildBridgeCsv(
    TallyExportRequest req,
    List<TallyVoucherLine> rows,
  ) {
    final buf = StringBuffer()
      ..writeln(
        '# Bridge Export | Category=${req.category.label} | ItemWiseSingle=${req.itemWiseSingleEntry} | TaxWise=${req.taxWise}',
      )
      ..writeln('DATE,VOUCHER_NO,TYPE,PAYMODE,PARTY_LEDGER,TAXABLE,TAX,NET');
    for (final v in rows) {
      buf.writeln(
        '${_displayDateFmt.format(v.dateUtc.toLocal())},${v.voucherNo},${v.category.label},${v.paymode.label},"${v.partyLedger}",${Money.toInputString(v.taxablePaise)},${Money.toInputString(v.taxPaise)},${Money.toInputString(v.netPaise)}',
      );
    }
    return buf.toString();
  }
}
