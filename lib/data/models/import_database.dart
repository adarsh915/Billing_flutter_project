import 'package:equatable/equatable.dart';

/// Supported legacy/external source database engines.
enum DatabaseSourceEngine {
  sql('Sql'),
  access('Access');

  const DatabaseSourceEngine(this.label);
  final String label;
}

/// Selective import modules matching legacy Import Database options.
enum ImportScopeOption {
  master('Import Master'),
  shopConfig('Import Shop Configuration'),
  user('Import User'),
  sale('Sale'),
  purchase('Purchase'),
  voucher('Voucher'),
  issueChallan('Issue / Challan'),
  attendance('Attendance');

  const ImportScopeOption(this.label);
  final String label;
}

/// Immutable configuration for importing records from an external POS database.
class DatabaseImportConfig extends Equatable {
  const DatabaseImportConfig({
    required this.fromDateUtc,
    required this.toDateUtc,
    required this.engine,
    required this.selectedScopes,
    required this.accessFilePath,
    required this.serverName,
    required this.databaseName,
    required this.loginId,
    required this.password,
  });

  final DateTime fromDateUtc;
  final DateTime toDateUtc;
  final DatabaseSourceEngine engine;
  final Set<ImportScopeOption> selectedScopes;
  final String accessFilePath;
  final String serverName;
  final String databaseName;
  final String loginId;
  final String password;

  DatabaseImportConfig copyWith({
    DateTime? fromDateUtc,
    DateTime? toDateUtc,
    DatabaseSourceEngine? engine,
    Set<ImportScopeOption>? selectedScopes,
    String? accessFilePath,
    String? serverName,
    String? databaseName,
    String? loginId,
    String? password,
  }) {
    return DatabaseImportConfig(
      fromDateUtc: fromDateUtc ?? this.fromDateUtc,
      toDateUtc: toDateUtc ?? this.toDateUtc,
      engine: engine ?? this.engine,
      selectedScopes: selectedScopes ?? this.selectedScopes,
      accessFilePath: accessFilePath ?? this.accessFilePath,
      serverName: serverName ?? this.serverName,
      databaseName: databaseName ?? this.databaseName,
      loginId: loginId ?? this.loginId,
      password: password ?? this.password,
    );
  }

  @override
  List<Object?> get props => [
    fromDateUtc,
    toDateUtc,
    engine,
    selectedScopes,
    accessFilePath,
    serverName,
    databaseName,
    loginId,
    password,
  ];
}

/// Per-module row summary produced by a database import run.
class ImportModuleResult extends Equatable {
  const ImportModuleResult({
    required this.scope,
    required this.sourceRows,
    required this.importedRows,
    required this.skippedRows,
    required this.statusLabel,
  });

  final ImportScopeOption scope;
  final int sourceRows;
  final int importedRows;
  final int skippedRows;
  final String statusLabel;

  @override
  List<Object?> get props => [
    scope,
    sourceRows,
    importedRows,
    skippedRows,
    statusLabel,
  ];
}

/// Overall result summary returned after running [ImportDatabaseRepository.runImport].
class DatabaseImportSummary extends Equatable {
  const DatabaseImportSummary({
    required this.engine,
    required this.sourceLabel,
    required this.completedAtUtc,
    required this.durationMs,
    required this.moduleResults,
  });

  final DatabaseSourceEngine engine;
  final String sourceLabel;
  final DateTime completedAtUtc;
  final int durationMs;
  final List<ImportModuleResult> moduleResults;

  int get totalImported =>
      moduleResults.fold(0, (sum, item) => sum + item.importedRows);

  int get totalSkipped =>
      moduleResults.fold(0, (sum, item) => sum + item.skippedRows);

  @override
  List<Object?> get props => [
    engine,
    sourceLabel,
    completedAtUtc,
    durationMs,
    moduleResults,
  ];
}
