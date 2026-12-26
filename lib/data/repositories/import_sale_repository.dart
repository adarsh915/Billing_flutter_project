import '../dummy/import_sale_dummy.dart';
import '../models/import_sale.dart';

/// Contract for loading Excel/CSV sale sheets and importing them into POS.
abstract class ImportSaleRepository {
  Future<List<String>> fetchSampleFiles();
  Future<List<ImportSaleRow>> loadPreview(String filePath);
  Future<ImportSaleResult> importSales(
    String filePath,
    List<ImportSaleRow> rows,
  );
}

/// In-memory dummy implementation with extension validation, latency, and error toggle.
class DummyImportSaleRepository implements ImportSaleRepository {
  DummyImportSaleRepository({
    this.latency = const Duration(milliseconds: 120),
    this.shouldFail = false,
  });

  final Duration latency;
  final bool shouldFail;

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Unable to read or import sale file');
    }
  }

  void _validateFilePath(String filePath) {
    final trimmed = filePath.trim();
    if (trimmed.isEmpty || trimmed == '*.XLS') {
      throw const FormatException(
        'Please select an Excel or CSV sale file (*.xls, *.xlsx, *.csv).',
      );
    }
    final lower = trimmed.toLowerCase();
    if (!lower.endsWith('.xls') &&
        !lower.endsWith('.xlsx') &&
        !lower.endsWith('.csv')) {
      throw const FormatException(
        'Unsupported file type. Select a .xls, .xlsx, or .csv file.',
      );
    }
  }

  @override
  Future<List<String>> fetchSampleFiles() async {
    await _delay();
    return ImportSaleDummy.sampleFiles;
  }

  @override
  Future<List<ImportSaleRow>> loadPreview(String filePath) async {
    await _delay();
    _validateFilePath(filePath);
    final lower = filePath.toLowerCase();
    if (lower.contains('ondc') || lower.contains('web')) {
      return ImportSaleDummy.alternateChannelRows;
    }
    return ImportSaleDummy.zomatoSwiggyRows;
  }

  @override
  Future<ImportSaleResult> importSales(
    String filePath,
    List<ImportSaleRow> rows,
  ) async {
    await _delay();
    _validateFilePath(filePath);
    if (rows.isEmpty) {
      throw const FormatException('No sale rows loaded to import.');
    }

    int imported = 0;
    int skipped = 0;
    int totalPaise = 0;
    final processed = <ImportSaleRow>[];

    for (final row in rows) {
      if (row.status == ImportSaleRowStatus.duplicate) {
        skipped++;
        processed.add(row);
      } else {
        imported++;
        totalPaise += row.lineTotalPaise;
        processed.add(row.copyWith(status: ImportSaleRowStatus.imported));
      }
    }

    return ImportSaleResult(
      filePath: filePath.trim(),
      importedCount: imported,
      skippedCount: skipped,
      totalAmountPaise: totalPaise,
      rows: processed,
      completedAtUtc: DateTime.now().toUtc(),
    );
  }
}
