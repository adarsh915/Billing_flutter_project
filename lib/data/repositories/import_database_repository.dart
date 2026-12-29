import '../dummy/import_database_dummy.dart';
import '../models/import_database.dart';

/// Contract for importing data from an external SQL Server or Access `.mdb` database.
abstract class ImportDatabaseRepository {
  Future<List<String>> fetchAvailableMdbFiles();
  Future<String> testConnection(DatabaseImportConfig config);
  Future<DatabaseImportSummary> runImport(DatabaseImportConfig config);
}

/// Validates input fields and simulates database import in dummy mode.
class DummyImportDatabaseRepository implements ImportDatabaseRepository {
  DummyImportDatabaseRepository({
    this.latency = const Duration(milliseconds: 140),
    this.shouldFail = false,
  });

  final Duration latency;
  final bool shouldFail;

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Unable to reach external database service');
    }
  }

  void _validate(DatabaseImportConfig config) {
    if (config.fromDateUtc.isAfter(config.toDateUtc)) {
      throw const FormatException('From Date cannot be after To Date.');
    }
    if (config.selectedScopes.isEmpty) {
      throw const FormatException(
        'Select at least one module to import (Master, User, Sale, etc.).',
      );
    }
    if (config.engine == DatabaseSourceEngine.access) {
      final path = config.accessFilePath.trim();
      if (path.isEmpty || path == '*.mdb') {
        throw const FormatException(
          'Please select or enter an Access database (.mdb) file.',
        );
      }
    } else {
      if (config.serverName.trim().isEmpty ||
          config.databaseName.trim().isEmpty ||
          config.loginId.trim().isEmpty) {
        throw const FormatException(
          'Database Server, Database Name, and Login Id are required for SQL Server.',
        );
      }
    }
  }

  @override
  Future<List<String>> fetchAvailableMdbFiles() async {
    await _delay();
    return ImportDatabaseDummy.sampleMdbFiles;
  }

  @override
  Future<String> testConnection(DatabaseImportConfig config) async {
    await _delay();
    if (config.engine == DatabaseSourceEngine.access) {
      final path = config.accessFilePath.trim();
      if (path.isEmpty || path == '*.mdb') {
        throw const FormatException(
          'Please select an Access (.mdb) database file first.',
        );
      }
      return 'Access source ready: $path';
    }
    if (config.serverName.trim().isEmpty ||
        config.databaseName.trim().isEmpty ||
        config.loginId.trim().isEmpty) {
      throw const FormatException(
        'Enter Database Server, Database Name, and Login Id to test.',
      );
    }
    return 'Connected to ${config.serverName.trim()} / ${config.databaseName.trim()}';
  }

  @override
  Future<DatabaseImportSummary> runImport(DatabaseImportConfig config) async {
    final watch = Stopwatch()..start();
    await _delay();
    _validate(config);

    final orderedScopes = [
      for (final scope in ImportScopeOption.values)
        if (config.selectedScopes.contains(scope)) scope,
    ];

    final results = <ImportModuleResult>[
      for (final scope in orderedScopes)
        () {
          final counts =
              ImportDatabaseDummy.moduleCounts[scope] ??
              (source: 25, skipped: 0);
          return ImportModuleResult(
            scope: scope,
            sourceRows: counts.source,
            importedRows: counts.source - counts.skipped,
            skippedRows: counts.skipped,
            statusLabel: counts.skipped > 0
                ? 'Imported (Duplicates Skipped)'
                : 'Imported',
          );
        }(),
    ];

    final sourceLabel = config.engine == DatabaseSourceEngine.access
        ? config.accessFilePath.trim()
        : '${config.serverName.trim()} • ${config.databaseName.trim()}';

    return DatabaseImportSummary(
      engine: config.engine,
      sourceLabel: sourceLabel,
      completedAtUtc: DateTime.now().toUtc(),
      durationMs: watch.elapsedMilliseconds + 18,
      moduleResults: results,
    );
  }
}
