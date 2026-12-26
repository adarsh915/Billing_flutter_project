import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/group_setup_repository.dart';
import 'package:smartserv_pos/features/utilities/group_setup/presentation/providers/group_setup_provider.dart';
import 'package:smartserv_pos/features/utilities/group_setup/presentation/screens/group_setup_screen.dart';

Widget _buildGroupSetupTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  GroupSetupRepository? repository,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      groupSetupRepositoryProvider.overrideWithValue(
        repository ?? DummyGroupSetupRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const GroupSetupScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyGroupSetupRepository loads and saves 8 group captions', () async {
    final repo = DummyGroupSetupRepository(latency: Duration.zero);
    final initial = await repo.fetchConfig();
    expect(initial.labels.length, 8);
    expect(initial.labels[0], 'DEPARTMENT');
    expect(initial.labels[1], 'MENU');

    final updated = initial.copyWith(
      labels: [
        'DEPARTMENT',
        'MENU',
        'SUB MENU',
        '',
        '',
        '',
        '',
        '',
      ],
    );
    await repo.saveConfig(updated);

    final reloaded = await repo.fetchConfig();
    expect(reloaded.labels[2], 'SUB MENU');

    final failingRepo = DummyGroupSetupRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(failingRepo.fetchConfig(), throwsStateError);
  });

  testWidgets(
      'GroupSetupScreen renders all 8 groups without vertical scroll at 1280x568 and 1920x1080',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildGroupSetupTestApp(scopeKey: ValueKey(size), size: size),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SingleChildScrollView), findsNothing);
      expect(find.text('GROUP SETUP'), findsOneWidget);
      expect(find.text('Group Specifications :'), findsOneWidget);
      for (int i = 1; i <= 8; i++) {
        expect(find.text('Group $i :'), findsOneWidget);
      }
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'GroupSetupScreen tracks dirty state, saves edits, dark theme & error state',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildGroupSetupTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), 'CATEGORY');
    await tester.pumpAndSettle();
    expect(find.text('Unsaved Changes'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Error state renders cleanly when repository fails.
    await tester.pumpWidget(
      _buildGroupSetupTestApp(
        scopeKey: const ValueKey('err'),
        size: size,
        repository: DummyGroupSetupRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Unable to load Group Setup configuration.'),
      findsOneWidget,
    );
  });
}
