import '../dummy/import_master_dummy.dart';
import '../models/import_master.dart';

/// Contract for reading Excel/CSV master sheets and importing them into POS.
abstract class ImportMasterRepository {
  Future<List<String>> fetchSampleFiles(ImportMasterMode mode);
  Future<ImportMasterPreview> loadPreview(
    ImportMasterMode mode,
    String filePath,
  );
  Future<ImportMasterResult> importMaster({
    required ImportMasterPreview preview,
    required bool updateStock,
    required bool deletePreviousMaster,
  });
}

/// Dummy implementation validating file types with configurable latency & error state.
class DummyImportMasterRepository implements ImportMasterRepository {
  DummyImportMasterRepository({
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
      throw StateError('Unable to read or import Master Excel sheet');
    }
  }

  void _validateFile(String filePath) {
    final trimmed = filePath.trim();
    if (trimmed.isEmpty) {
      throw const FormatException(
        'Please select an Excel or CSV file (*.xls, *.xlsx, *.csv).',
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
  Future<List<String>> fetchSampleFiles(ImportMasterMode mode) async {
    await _delay();
    return ImportMasterDummy.sampleFilesByMode[mode] ??
        ImportMasterDummy.sampleFilesByMode[ImportMasterMode.item]!;
  }

  @override
  Future<ImportMasterPreview> loadPreview(
    ImportMasterMode mode,
    String filePath,
  ) async {
    await _delay();
    _validateFile(filePath);
    return ImportMasterDummy.previewFor(mode, filePath.trim());
  }

  @override
  Future<ImportMasterResult> importMaster({
    required ImportMasterPreview preview,
    required bool updateStock,
    required bool deletePreviousMaster,
  }) async {
    await _delay();
    _validateFile(preview.filePath);
    if (preview.rows.isEmpty) {
      throw const FormatException('No rows loaded to import.');
    }

    return ImportMasterResult(
      mode: preview.mode,
      filePath: preview.filePath,
      importedCount: preview.rows.length,
      skippedCount: 0,
      updatedStock: updateStock,
      deletedPreviousMaster: deletePreviousMaster,
      completedAtUtc: DateTime.now().toUtc(),
    );
  }
}
