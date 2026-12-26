import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/core/utils/money.dart';
import 'package:smartserv_pos/data/repositories/bill_setup_repository.dart';
import 'package:smartserv_pos/features/utilities/bill_setup/presentation/providers/bill_setup_provider.dart';
import 'package:smartserv_pos/features/utilities/bill_setup/presentation/screens/bill_setup_screen.dart';

Widget _buildBillSetupTestApp({
  required Size size,
  ThemeData? theme,
  BillSetupRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      billSetupRepositoryProvider.overrideWithValue(
        repository ?? DummyBillSetupRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const BillSetupScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyBillSetupRepository loads and persists paise-based setup',
      () async {
    final repo = DummyBillSetupRepository(latency: Duration.zero);
    final companies = await repo.fetchCompanies();
    expect(companies, contains('BRIJ BHOG MISTHAN BHANDAR'));

    final initial = await repo.fetchSetup('BRIJ BHOG MISTHAN BHANDAR');
    expect(initial.billPrefix, 'HO-');
    expect(initial.smartCardCostPaise, 0);

    final updated = initial.copyWith(
      billPrefix: 'HO2-',
      smartCardCostPaise: Money.parseRupeesToPaise('75.50'),
    );
    await repo.saveSetup(updated);

    final reloaded = await repo.fetchSetup('BRIJ BHOG MISTHAN BHANDAR');
    expect(reloaded.billPrefix, 'HO2-');
    expect(reloaded.smartCardCostPaise, 7550);

    final failingRepo = DummyBillSetupRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    expect(
      () => failingRepo.fetchSetup('BRIJ BHOG MISTHAN BHANDAR'),
      throwsStateError,
    );
  });

  testWidgets(
      'BillSetupScreen renders without vertical scroll at 1280x568 (shell body) and 1920x1080',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildBillSetupTestApp(size: size));
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.text('Company'), findsOneWidget);
      expect(find.text('BRIJ BHOG MISTHAN BHANDAR'), findsWidgets);
      expect(find.text('Bill Round :'), findsOneWidget);
      expect(find.text('Bill Prefix :'), findsOneWidget);
      expect(find.text('Place of Supply'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'BillSetupScreen handles dark theme, dropdowns, extra dialog, save, and error',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildBillSetupTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);

    // Changing a Y/N popup dropdown marks Unsaved Changes.
    await tester.tap(find.text('Y').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('No (N)').last);
    await tester.pumpAndSettle();
    expect(find.text('Unsaved Changes'), findsOneWidget);

    // More Print & Numbering dialog opens and applies cleanly.
    await tester.tap(find.text('More Print & Numbering (7)'));
    await tester.pumpAndSettle();
    expect(find.text('Number Of KOT :'), findsOneWidget);
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    // Save persists changes and returns status to Saved.
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Error state renders cleanly when repository fails.
    await tester.pumpWidget(
      _buildBillSetupTestApp(
        size: size,
        repository: DummyBillSetupRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to load Bill Setup configuration.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });
}
