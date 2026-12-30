import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/user_rights_repository.dart';
import 'package:smartserv_pos/features/utilities/user_rights/presentation/providers/user_rights_provider.dart';
import 'package:smartserv_pos/features/utilities/user_rights/presentation/screens/user_rights_screen.dart';

Widget _buildUserRightsTestApp({
  required Size size,
  ThemeData? theme,
  UserRightsRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      userRightsRepositoryProvider.overrideWithValue(
        repository ?? DummyUserRightsRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const UserRightsScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyUserRightsRepository loads and saves user rights cleanly',
      () async {
    final repo = DummyUserRightsRepository(latency: Duration.zero);
    final users = await repo.fetchUsers();
    expect(users.length, 4);
    expect(users.map((u) => u.code), containsAll(['ADMIN', 'CASH1']));

    final cashier = await repo.fetchRights('USR_CASH1');
    expect(cashier.userCode, 'CASH1');
    expect(cashier.modules.length, 7);

    final updated = cashier.copyWith(
      modules: [
        for (final module in cashier.modules)
          if (module.id == 'utility') module.setAll(true) else module,
      ],
    );
    await repo.saveRights(updated);

    final reloaded = await repo.fetchRights('USR_CASH1');
    final utility =
        reloaded.modules.firstWhere((module) => module.id == 'utility');
    expect(utility.moduleEnabled, isTrue);
    expect(utility.enabledCount, utility.permissions.length);

    final failingRepo = DummyUserRightsRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    expect(() => failingRepo.fetchRights('USR_ADMIN'), throwsStateError);
  });

  testWidgets(
      'UserRightsScreen renders all 7 modules without vertical scroll at 1280x568 and 1920x1080',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(_buildUserRightsTestApp(size: size));
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.text('USER RIGHTS'), findsOneWidget);
      for (final title in const [
        'POS',
        'PRODUCTION',
        'INVENTORY',
        'FA',
        'PAYROLL',
        'MASTER',
        'UTILITY',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'UserRightsScreen supports lookup, permission toggle, save, dark theme, and error state',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildUserRightsTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);

    // Tapping a permission row label must NOT toggle rights directly.
    await tester.tap(find.text('Order'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Unsaved Changes'), findsNothing);

    // Open Lookup dialog via '?' button, search & filter, and switch to CASH1.
    await tester.tap(find.text('?'));
    await tester.pumpAndSettle();
    expect(find.text('LOOK-UP USER'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Pooja');
    await tester.pumpAndSettle();
    expect(find.text('Ramesh Sharma'), findsNothing);
    await tester.tap(find.text('Pooja Verma'));
    await tester.pumpAndSettle();

    expect(find.text('Pooja Verma (Cashier Counter 1)'), findsOneWidget);

    // Open a Yes/No dropdown and select Yes (Y) -> marks Unsaved Changes.
    await tester.tap(find.text('N').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes (Y)').last);
    await tester.pumpAndSettle();
    expect(find.text('Unsaved Changes'), findsOneWidget);

    // Toggle 'Clear All' -> Save returns to Saved.
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    expect(find.text('Unsaved Changes'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Error state renders cleanly when repository fails.
    await tester.pumpWidget(
      _buildUserRightsTestApp(
        size: size,
        repository: DummyUserRightsRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to load User Rights configuration.'),
      findsOneWidget,
    );
  });
}
