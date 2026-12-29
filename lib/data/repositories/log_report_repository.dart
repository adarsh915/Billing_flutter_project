import '../dummy/log_report_dummy.dart';
import '../models/audit_log.dart';

/// Contract for querying POS audit logs by date range, user, module, and action.
abstract class LogReportRepository {
  Future<List<AuditLogEntry>> fetchLogs(LogReportFilter filter);
  Future<List<String>> fetchUserCodes();
}

/// Dummy repository with simulated latency, filtering, and error toggle.
class DummyLogReportRepository implements LogReportRepository {
  DummyLogReportRepository({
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
      throw StateError('Unable to load audit logs');
    }
  }

  @override
  Future<List<String>> fetchUserCodes() async {
    await _delay();
    return LogReportDummy.userCodes;
  }

  @override
  Future<List<AuditLogEntry>> fetchLogs(LogReportFilter filter) async {
    await _delay();
    final start = DateTime.utc(
      filter.fromDateUtc.year,
      filter.fromDateUtc.month,
      filter.fromDateUtc.day,
    );
    final endExclusive = DateTime.utc(
      filter.toDateUtc.year,
      filter.toDateUtc.month,
      filter.toDateUtc.day + 1,
    );
    final query = filter.searchQuery.trim().toLowerCase();

    final matches = LogReportDummy.entries.where((entry) {
      if (entry.timestampUtc.isBefore(start) ||
          !entry.timestampUtc.isBefore(endExclusive)) {
        return false;
      }
      if (filter.userCode != 'ALL' && entry.userCode != filter.userCode) {
        return false;
      }
      if (filter.module != null && entry.module != filter.module) {
        return false;
      }
      if (!filter.actionFilter.matches(entry.action)) {
        return false;
      }
      if (query.isNotEmpty) {
        final hay = [
          entry.referenceNo,
          entry.userCode,
          entry.userName,
          entry.summary,
          entry.oldValue,
          entry.newValue,
          entry.terminalName,
        ].join(' ').toLowerCase();
        if (!hay.contains(query)) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => b.timestampUtc.compareTo(a.timestampUtc));

    return matches;
  }
}
