import 'package:equatable/equatable.dart';

/// Row status during Excel/CSV sale import preview and processing.
enum ImportSaleRowStatus {
  ready('Ready'),
  imported('Imported'),
  duplicate('Duplicate');

  const ImportSaleRowStatus(this.label);
  final String label;
}

/// Single parsed sale line item from an Excel / CSV channel sale sheet.
/// All money amounts are stored as integer paise.
class ImportSaleRow extends Equatable {
  const ImportSaleRow({
    required this.id,
    required this.dateUtc,
    required this.saleOrderNumber,
    required this.invoiceNumber,
    required this.channelPricePaise,
    required this.channelLedger,
    required this.productName,
    required this.productSkuCode,
    required this.qty,
    required this.cgstPaise,
    required this.sgstPaise,
    this.status = ImportSaleRowStatus.ready,
  });

  final String id;
  final DateTime dateUtc;
  final String saleOrderNumber;
  final String invoiceNumber;
  final int channelPricePaise;
  final String channelLedger;
  final String productName;
  final String productSkuCode;
  final int qty;
  final int cgstPaise;
  final int sgstPaise;
  final ImportSaleRowStatus status;

  int get lineTotalPaise => channelPricePaise * qty + cgstPaise + sgstPaise;

  ImportSaleRow copyWith({
    String? id,
    DateTime? dateUtc,
    String? saleOrderNumber,
    String? invoiceNumber,
    int? channelPricePaise,
    String? channelLedger,
    String? productName,
    String? productSkuCode,
    int? qty,
    int? cgstPaise,
    int? sgstPaise,
    ImportSaleRowStatus? status,
  }) {
    return ImportSaleRow(
      id: id ?? this.id,
      dateUtc: dateUtc ?? this.dateUtc,
      saleOrderNumber: saleOrderNumber ?? this.saleOrderNumber,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      channelPricePaise: channelPricePaise ?? this.channelPricePaise,
      channelLedger: channelLedger ?? this.channelLedger,
      productName: productName ?? this.productName,
      productSkuCode: productSkuCode ?? this.productSkuCode,
      qty: qty ?? this.qty,
      cgstPaise: cgstPaise ?? this.cgstPaise,
      sgstPaise: sgstPaise ?? this.sgstPaise,
      status: status ?? this.status,
    );
  }

  @override
  List<Object?> get props => [
        id,
        dateUtc,
        saleOrderNumber,
        invoiceNumber,
        channelPricePaise,
        channelLedger,
        productName,
        productSkuCode,
        qty,
        cgstPaise,
        sgstPaise,
        status,
      ];
}

/// Summary returned after importing parsed sale rows into POS.
class ImportSaleResult extends Equatable {
  const ImportSaleResult({
    required this.filePath,
    required this.importedCount,
    required this.skippedCount,
    required this.totalAmountPaise,
    required this.rows,
    required this.completedAtUtc,
  });

  final String filePath;
  final int importedCount;
  final int skippedCount;
  final int totalAmountPaise;
  final List<ImportSaleRow> rows;
  final DateTime completedAtUtc;

  @override
  List<Object?> get props => [
        filePath,
        importedCount,
        skippedCount,
        totalAmountPaise,
        rows,
        completedAtUtc,
      ];
}
