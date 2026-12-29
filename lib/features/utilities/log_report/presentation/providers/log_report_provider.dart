import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/dummy/log_report_dummy.dart';
import '../../../../../data/models/audit_log.dart';
import '../../../../../data/repositories/log_report_repository.dart';

final logReportRepositoryProvider = Provider<LogReportRepository>(
  (ref) => DummyLogReportRepository(),
);

final logReportUsersProvider = FutureProvider<List<String>>(
  (ref) => ref.watch(logReportRepositoryProvider).fetchUserCodes(),
);

class LogReportFilterNotifier extends Notifier<LogReportFilter> {
  @override
  LogReportFilter build() => LogReportFilter(
        fromDateUtc: LogReportDummy.defaultFromDateUtc,
        toDateUtc: LogReportDummy.defaultToDateUtc,
      );

  void apply(LogReportFilter next) => state = next;

  void reset() => state = build();
}

final logReportFilterProvider =
    NotifierProvider<LogReportFilterNotifier, LogReportFilter>(
  LogReportFilterNotifier.new,
);

final logReportEntriesProvider = FutureProvider<List<AuditLogEntry>>((ref) {
  final filter = ref.watch(logReportFilterProvider);
  return ref.watch(logReportRepositoryProvider).fetchLogs(filter);
});
