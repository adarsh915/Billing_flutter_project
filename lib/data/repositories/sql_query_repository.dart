import '../dummy/sql_query_dummy.dart';
import '../models/sql_query.dart';

/// Contract for running administrative SQL queries against the POS database.
abstract class SqlQueryRepository {
  Future<List<SqlQueryPreset>> fetchPresets();
  Future<SqlQueryResult> execute(String sql);
}

/// Checks whether a SQL query modifies or removes schema/data so UI can confirm first.
bool isDestructiveSqlQuery(String sql) {
  final normalized = sql.trim().toUpperCase();
  return RegExp(r'^(UPDATE|DELETE|DROP|ALTER|TRUNCATE|INSERT)\b')
      .hasMatch(normalized);
}

/// In-memory SQL query executor against dummy POS tables with latency and error simulation.
class DummySqlQueryRepository implements SqlQueryRepository {
  DummySqlQueryRepository({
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
      throw StateError('Unable to reach database engine');
    }
  }

  @override
  Future<List<SqlQueryPreset>> fetchPresets() async {
    await _delay();
    return SqlQueryDummy.presets;
  }

  @override
  Future<SqlQueryResult> execute(String sql) async {
    final watch = Stopwatch()..start();
    await _delay();
    final trimmed = sql.trim().replaceAll(RegExp(r';+$'), '').trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Please enter a SQL query to run.');
    }

    final upper = trimmed.toUpperCase();
    if (upper == 'SHOW TABLES') {
      final rows = [
        for (final entry in SqlQueryDummy.tables.entries)
          [entry.key, '${entry.value.rows.length}', entry.value.columns.join(', ')],
      ];
      return SqlQueryResult(
        sql: sql,
        columns: const ['TABLE_NAME', 'ROW_COUNT', 'COLUMNS'],
        rows: rows,
        affectedRows: rows.length,
        executionMs: watch.elapsedMilliseconds + 4,
        statusMessage: 'Returned ${rows.length} tables.',
        executedAtUtc: DateTime.now().toUtc(),
      );
    }

    if (upper.startsWith('SELECT')) {
      return _executeSelect(sql, trimmed, watch);
    }

    if (isDestructiveSqlQuery(trimmed)) {
      final verb = upper.split(RegExp(r'\s+')).first;
      return SqlQueryResult(
        sql: sql,
        columns: const ['COMMAND', 'STATUS', 'AFFECTED_ROWS'],
        rows: [
          [verb, 'Executed cleanly (Dummy Mode)', '1'],
        ],
        affectedRows: 1,
        executionMs: watch.elapsedMilliseconds + 6,
        statusMessage: '$verb completed: 1 row affected (Dummy Mode).',
        executedAtUtc: DateTime.now().toUtc(),
        isWriteQuery: true,
      );
    }

    throw const FormatException(
      'Unsupported command. Use SELECT ... FROM <table>, SHOW TABLES, or UPDATE/DELETE.',
    );
  }

  SqlQueryResult _executeSelect(
    String rawSql,
    String trimmed,
    Stopwatch watch,
  ) {
    final match = RegExp(
      r'^SELECT\s+(.+?)\s+FROM\s+([A-Za-z_][A-Za-z0-9_]*)'
      r'(?:\s+WHERE\s+([A-Za-z_][A-Za-z0-9_]*)\s*=\s*([^\s]+))?'
      r'(?:\s+LIMIT\s+(\d+))?$',
      caseSensitive: false,
    ).firstMatch(trimmed);

    if (match == null) {
      throw const FormatException(
        'Syntax error. Example: SELECT * FROM items WHERE group = \'Sweets\';',
      );
    }

    final projectionRaw = match.group(1)!.trim();
    final tableName = match.group(2)!.toLowerCase();
    final whereCol = match.group(3);
    final whereValRaw = match.group(4);
    final limitRaw = match.group(5);

    final table = SqlQueryDummy.tables[tableName];
    if (table == null) {
      final available = SqlQueryDummy.tables.keys.join(', ');
      throw FormatException(
        'Table "$tableName" not found. Available: $available',
      );
    }

    var filteredRows = table.rows;
    if (whereCol != null && whereValRaw != null) {
      final colIndex = table.columns.indexWhere(
        (c) => c.toUpperCase() == whereCol.toUpperCase(),
      );
      if (colIndex == -1) {
        throw FormatException(
          'Column "$whereCol" not found on table "$tableName".',
        );
      }
      final target = whereValRaw.replaceAll("'", '').replaceAll('"', '');
      filteredRows = [
        for (final row in table.rows)
          if (row[colIndex].toUpperCase() == target.toUpperCase()) row,
      ];
    }

    if (limitRaw != null) {
      final limit = int.tryParse(limitRaw);
      if (limit != null && limit >= 0 && filteredRows.length > limit) {
        filteredRows = filteredRows.sublist(0, limit);
      }
    }

    late final List<String> outColumns;
    late final List<List<String>> outRows;

    if (projectionRaw == '*') {
      outColumns = table.columns;
      outRows = filteredRows;
    } else {
      final requestedCols =
          projectionRaw.split(',').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
      final indices = <int>[];
      outColumns = <String>[];
      for (final colName in requestedCols) {
        final idx = table.columns.indexWhere(
          (c) => c.toUpperCase() == colName.toUpperCase(),
        );
        if (idx == -1) {
          throw FormatException(
            'Column "$colName" not found on table "$tableName".',
          );
        }
        indices.add(idx);
        outColumns.add(table.columns[idx]);
      }
      outRows = [
        for (final row in filteredRows) [for (final i in indices) row[i]],
      ];
    }

    return SqlQueryResult(
      sql: rawSql,
      columns: outColumns,
      rows: outRows,
      affectedRows: outRows.length,
      executionMs: watch.elapsedMilliseconds + 5,
      statusMessage: '${outRows.length} row(s) returned from "$tableName".',
      executedAtUtc: DateTime.now().toUtc(),
    );
  }
}
