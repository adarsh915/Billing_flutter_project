import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/core/widgets/error_state.dart';
import 'package:smartserv_pos/data/dummy/update_tax_dummy.dart';
import 'package:smartserv_pos/data/models/update_tax.dart';
import 'package:smartserv_pos/data/repositories/update_tax_repository.dart';
import 'package:smartserv_pos/features/utilities/update_tax/presentation/providers/update_tax_provider.dart';
import 'package:smartserv_pos/features/utilities/update_tax/presentation/screens/update_tax_screen.dart';

Widget _buildUpdateTaxTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  UpdateTaxRepository? repository,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      updateTaxRepositoryProvider.overrideWithValue(
        repository ?? DummyUpdateTaxRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const UpdateTaxScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyUpdateTaxRepository validates requests & aggregates counts',
      () async {
    final repo = DummyUpdateTaxRepository(latency: Duration.zero);
    final summary = await repo.proceed(
      UpdateTaxRequest(
        fromDateUtc: UpdateTaxDummy.defaultFromDateUtc,
        toDateUtc: UpdateTaxDummy.defaultToDateUtc,
        selectedOptions: const {
          UpdateTaxOption.updateTax,
          UpdateTaxOption.updateHsn,
        },
      ),
    );
    expect(summary.taskResults.length, 2);
    expect(summary.processedCount, 64 + 115);

    await expectLater(
      repo.proceed(
        UpdateTaxRequest(
          fromDateUtc: UpdateTaxDummy.defaultFromDateUtc,
          toDateUtc: UpdateTaxDummy.defaultToDateUtc,
          selectedOptions: const {},
        ),
      ),
      throwsFormatException,
    );

    final failingRepo = DummyUpdateTaxRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(
      failingRepo.proceed(
        UpdateTaxRequest(
          fromDateUtc: UpdateTaxDummy.defaultFromDateUtc,
          toDateUtc: UpdateTaxDummy.defaultToDateUtc,
          selectedOptions: const {UpdateTaxOption.updateTax},
        ),
      ),
      throwsStateError,
    );
  });

  testWidgets(
      'UpdateTaxScreen renders all 8 options cleanly at 1280x568 and 1920x1080',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildUpdateTaxTestApp(scopeKey: ValueKey(size), size: size),
      );
      await tester.pumpAndSettle();

      expect(find.text('UPDATE TAX & BILL RECALCULATION'), findsOneWidget);
      for (final opt in UpdateTaxOption.values) {
        expect(find.text(opt.label), findsWidgets);
      }
      expect(find.text('PROCEED'), findsOneWidget);
      expect(find.text('EXIT'), findsOneWidget);
      expect(find.text('TASK QUEUE'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'UpdateTaxScreen confirms batch execution, updates counter, dark theme & error state',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildUpdateTaxTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);

    await tester.tap(find.text('Update HSN'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('PROCEED'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Batch Update'), findsOneWidget);

    await tester.tap(find.text('Proceed'));
    await tester.pumpAndSettle();
    expect(find.text('BATCH RESULT'), findsOneWidget);
    expect(find.text('179'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Error state renders cleanly when repository fails.
    await tester.pumpWidget(
      _buildUpdateTaxTestApp(
        scopeKey: const ValueKey('err'),
        size: size,
        repository: DummyUpdateTaxRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('PROCEED'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proceed'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(
      find.text('Unable to run Update Tax batch service'),
      findsWidgets,
    );
  });
}
