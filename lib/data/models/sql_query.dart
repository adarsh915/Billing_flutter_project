import 'package:equatable/equatable.dart';

/// Quick preset template shown above the SQL editor for faster admin lookups.
class SqlQueryPreset extends Equatable {
  const SqlQueryPreset({
    required this.id,
    required this.label,
    required this.sql,
  });

  final String id;
  final String label;
  final String sql;

  @override
  List<Object?> get props => [id, label, sql];
}

/// Execution output returned by [SqlQueryRepository.execute].
class SqlQueryResult extends Equatable {
  const SqlQueryResult({
    required this.sql,
    required this.columns,
    required this.rows,
    required this.affectedRows,
    required this.executionMs,
    required this.statusMessage,
    required this.executedAtUtc,
    this.isWriteQuery = false,
  });

  final String sql;
  final List<String> columns;
  final List<List<String>> rows;
  final int affectedRows;
  final int executionMs;
  final String statusMessage;
  final DateTime executedAtUtc;
  final bool isWriteQuery;

  @override
  List<Object?> get props => [
        sql,
        columns,
        rows,
        affectedRows,
        executionMs,
        statusMessage,
        executedAtUtc,
        isWriteQuery,
      ];
}
