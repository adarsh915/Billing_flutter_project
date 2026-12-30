import 'package:equatable/equatable.dart';

/// Master entity type selected via radio options in Import Master from Excel.
enum ImportMasterMode {
  item('Import Item'),
  customer('Import Customer'),
  combos('Import Combos'),
  recipe('Import Recipe');

  const ImportMasterMode(this.label);
  final String label;

  /// Expected Excel column headers shown for this mode before and after file load.
  List<String> get previewColumns => switch (this) {
        ImportMasterMode.item => const [
            'CODE',
            'ITEMNAME',
            'MRP',
            'SALE RATE',
            'GROUP1',
            'GROUP2',
            'GROUP3',
            'GROUP4',
            'GROUP5',
            'GROUP6',
            'GROUP7',
            'GROUP8',
            'GST',
          ],
        ImportMasterMode.customer => const [
            'CODE',
            'NAME',
            'GROUP',
            'ADDRESS1',
            'ADDRESS2',
            'ADDRESS3',
            'TEL.NO',
            'EMAIL',
          ],
        ImportMasterMode.combos => const [
            'COMBO CODE',
            'COMBO NAME',
            'ITEM CODE',
            'ITEM NAME',
            'QTY',
            'RATE',
          ],
        ImportMasterMode.recipe => const [
            'RECIPE CODE',
            'FINISHED ITEM',
            'RAW MATERIAL',
            'QTY',
            'UNIT',
            'COST',
          ],
      };
}

/// Column + row preview loaded from an Excel/CSV master sheet.
class ImportMasterPreview extends Equatable {
  const ImportMasterPreview({
    required this.mode,
    required this.filePath,
    required this.columns,
    required this.rows,
    this.detailsByRowId = const {},
  });

  final ImportMasterMode mode;
  final String filePath;
  final List<String> columns;
  final List<({String id, List<String> cells})> rows;
  final Map<String, String> detailsByRowId;

  ImportMasterPreview copyWith({
    ImportMasterMode? mode,
    String? filePath,
    List<String>? columns,
    List<({String id, List<String> cells})>? rows,
    Map<String, String>? detailsByRowId,
  }) {
    return ImportMasterPreview(
      mode: mode ?? this.mode,
      filePath: filePath ?? this.filePath,
      columns: columns ?? this.columns,
      rows: rows ?? this.rows,
      detailsByRowId: detailsByRowId ?? this.detailsByRowId,
    );
  }

  @override
  List<Object?> get props => [mode, filePath, columns, rows, detailsByRowId];
}

/// Summary returned after committing Excel master rows into POS.
class ImportMasterResult extends Equatable {
  const ImportMasterResult({
    required this.mode,
    required this.filePath,
    required this.importedCount,
    required this.skippedCount,
    required this.updatedStock,
    required this.deletedPreviousMaster,
    required this.completedAtUtc,
  });

  final ImportMasterMode mode;
  final String filePath;
  final int importedCount;
  final int skippedCount;
  final bool updatedStock;
  final bool deletedPreviousMaster;
  final DateTime completedAtUtc;

  @override
  List<Object?> get props => [
        mode,
        filePath,
        importedCount,
        skippedCount,
        updatedStock,
        deletedPreviousMaster,
        completedAtUtc,
      ];
}
