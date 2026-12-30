import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/core/widgets/error_state.dart';
import 'package:smartserv_pos/data/dummy/export_tally_dummy.dart';
import 'package:smartserv_pos/data/models/export_tally.dart';
import 'package:smartserv_pos/data/repositories/export_tally_repository.dart';
import 'package:smartserv_pos/features/utilities/export_tally/presentation/providers/export_tally_provider.dart';
import 'package:smartserv_pos/features/utilities/export_tally/presentation/screens/export_tally_screen.dart';

Widget _buildExportTallyTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  ExportTallyRepository? repository,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      exportTallyRepositoryProvider.overrideWithValue(
        repository ?? DummyExportTallyRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ExportTallyScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyExportTallyRepository generates Tally XML & Bridge CSV with paise totals',
      () async {
    final repo = DummyExportTallyRepository(latency: Duration.zero);
    final customers = await repo.fetchCustomers();
    expect(customers.length, 4);

    final xmlRes = await repo.generateExport(
      TallyExportRequest(
        fromDateUtc: ExportTallyDummy.defaultFromDateUtc,
        toDateUtc: ExportTallyDummy.defaultToDateUtc,
        paymode: TallyPaymodeFilter.all,
        category: TallyVoucherCategory.sales,
        itemWiseSingleEntry: true,
        taxWise: true,
        customerCode: '',
        target: TallyExportTarget.tally,
      ),
    );
    expect(xmlRes.vouchers.length, 3);
    expect(xmlRes.totalNetPaise, 394000);
    expect(xmlRes.payloadText, contains('<ENVELOPE>'));
    expect(xmlRes.payloadText, contains('<TAXWISE>true</TAXWISE>'));

    final bridgeRes = await repo.generateExport(
      TallyExportRequest(
        fromDateUtc: ExportTallyDummy.defaultFromDateUtc,
        toDateUtc: ExportTallyDummy.defaultToDateUtc,
        paymode: TallyPaymodeFilter.credit,
        category: TallyVoucherCategory.purchase,
        itemWiseSingleEntry: false,
        taxWise: false,
        customerCode: 'C002',
        target: TallyExportTarget.bridge,
      ),
    );
    expect(bridgeRes.vouchers.length, 1);
    expect(bridgeRes.payloadText, contains('# Bridge Export'));

    final failingRepo = DummyExportTallyRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(
      failingRepo.generateExport(
        TallyExportRequest(
          fromDateUtc: ExportTallyDummy.defaultFromDateUtc,
          toDateUtc: ExportTallyDummy.defaultToDateUtc,
          paymode: TallyPaymodeFilter.all,
          category: TallyVoucherCategory.sales,
          itemWiseSingleEntry: false,
          taxWise: false,
          customerCode: '',
          target: TallyExportTarget.tally,
        ),
      ),
      throwsStateError,
    );
  });

  testWidgets(
      'ExportTallyScreen renders cleanly at 1280x568 and 1920x1080 without overflow',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildExportTallyTestApp(scopeKey: ValueKey(size), size: size),
      );
      await tester.pumpAndSettle();

      expect(find.text('EXPORT TO TALLY'), findsOneWidget);
      for (final category in TallyVoucherCategory.values) {
        expect(find.text(category.label), findsOneWidget);
      }
      expect(find.text('Generate for bridge'), findsOneWidget);
      expect(find.text('Generate for Tally'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'ExportTallyScreen supports F2 customer lookup, Bridge & Tally generation, dark theme & error state',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildExportTallyTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    // Open F2 customer lookup, search by name, and pick Agra Sweets Distributors.
    await tester.tap(find.text('F2'));
    await tester.pumpAndSettle();
    expect(find.text('LOOK-UP CUSTOMER'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Agra');
    await tester.pumpAndSettle();
    expect(find.text('Walk-in Cash Customer'), findsNothing);
    await tester.tap(find.text('Agra Sweets Distributors'));
    await tester.pumpAndSettle();

    // Select Purchase + Tax wise -> Generate for Tally.
    await tester.tap(find.text('Purchase'));
    await tester.tap(find.text('Tax wise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate for Tally'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Tally XML • 1 voucher(s)'), findsOneWidget);
    expect(find.text('PUR-304'), findsOneWidget);
    expect(find.textContaining('<ENVELOPE>'), findsOneWidget);

    // Generate for bridge outputs Bridge CSV.
    await tester.tap(find.text('Generate for bridge'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Bridge Format • 1 voucher(s)'), findsOneWidget);
    expect(find.textContaining('# Bridge Export'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Error state renders cleanly when repository fails.
    await tester.pumpWidget(
      _buildExportTallyTestApp(
        scopeKey: const ValueKey('err'),
        size: size,
        repository: DummyExportTallyRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Generate for Tally'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.text('Unable to reach Tally export service'), findsOneWidget);
  });
}
