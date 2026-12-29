import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/dummy/log_report_dummy.dart';
import 'package:smartserv_pos/data/models/audit_log.dart';
import 'package:smartserv_pos/data/repositories/log_report_repository.dart';
import 'package:smartserv_pos/features/utilities/log_report/presentation/providers/log_report_provider.dart';
import 'package:smartserv_pos/features/utilities/log_report/presentation/screens/log_report_screen.dart';

Widget _buildLogReportTestApp({
  required Size size,
  ThemeData? theme,
  LogReportRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      logReportRepositoryProvider.overrideWithValue(
        repository ?? DummyLogReportRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const LogReportScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyLogReportRepository filters by date, user, module, action & query',
      () async {
    final repo = DummyLogReportRepository(latency: Duration.zero);
    final base = LogReportFilter(
      fromDateUtc: LogReportDummy.defaultFromDateUtc,
      toDateUtc: LogReportDummy.defaultToDateUtc,
    );

    final all = await repo.fetchLogs(base);
    expect(all.length, LogReportDummy.entries.length);
    expect(
      all.first.timestampUtc.isAfter(all.last.timestampUtc),
      isTrue,
    );

    final voids = await repo.fetchLogs(
      base.copyWith(actionFilter: AuditActionFilter.refundOrVoid),
    );
    expect(
      voids.every(
        (e) =>
            e.action == AuditActionType.refund ||
            e.action == AuditActionType.billVoid,
      ),
      isTrue,
    );

    final billSearch = await repo.fetchLogs(base.copyWith(searchQuery: 'HO-1089'));
    expect(billSearch.length, 1);
    expect(billSearch.first.id, 'LOG-1024');

    final emptyRange = await repo.fetchLogs(
      LogReportFilter(
        fromDateUtc: DateTime.utc(2025, 1, 1),
        toDateUtc: DateTime.utc(2025, 1, 2),
      ),
    );
    expect(emptyRange, isEmpty);

    final failingRepo = DummyLogReportRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    expect(() => failingRepo.fetchLogs(base), throwsStateError);
  });

  testWidgets(
      'LogReportScreen renders cleanly at 1280x568 and 1920x1080 without overflow',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildLogReportTestApp(size: size));
      await tester.pumpAndSettle();

      expect(find.text('LOG REPORT'), findsOneWidget);
      expect(find.text('Show [F5]'), findsOneWidget);
      expect(find.text('Print to Excel'), findsOneWidget);
      expect(find.text('Exit [ESC]'), findsOneWidget);
      expect(find.text('HO-1089'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'LogReportScreen filters, opens CSV export, renders dark theme and error state',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildLogReportTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('15 Logs'), findsOneWidget);

    // Filter using the Action dropdown (All Actions -> Refund / Void).
    await tester.tap(find.text('All Actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refund / Void').last);
    await tester.pumpAndSettle();
    expect(find.text('3 Logs'), findsOneWidget);

    // Open Print to Excel dialog and close.
    await tester.tap(find.text('Print to Excel'));
    await tester.pumpAndSettle();
    expect(find.text('Export Audit Log (3 records)'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Reset filters returns full count.
    await tester.tap(find.text('Reset [F8]'));
    await tester.pumpAndSettle();
    expect(find.text('15 Logs'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Error state renders cleanly when repository fails.
    await tester.pumpWidget(
      _buildLogReportTestApp(
        size: size,
        repository: DummyLogReportRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Unable to load Log Report entries.'), findsOneWidget);
  });
}
