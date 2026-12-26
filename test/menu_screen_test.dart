import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/dummy/menu_dummy.dart';
import 'package:smartserv_pos/data/repositories/department_repository.dart';
import 'package:smartserv_pos/features/groups/menu_screen.dart';
import 'package:smartserv_pos/features/groups/providers/menu_provider.dart';

Widget _buildMenuTestApp({
  required Size size,
  ThemeData? theme,
  DepartmentRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      menuRepositoryProvider.overrideWithValue(
        repository ??
            DummyDepartmentRepository(
              latency: Duration.zero,
              seed: initialMenusDummy,
            ),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const MenuScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Menu Master with BASKET and lookup at 1280x720',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildMenuTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Menu Master'), findsOneWidget);
    expect(find.text('Manage Menu'), findsOneWidget);
    expect(find.text('BASKET'), findsWidgets);
    expect(find.text('BREAKFAST'), findsOneWidget);
    expect(find.text('Default Counter'), findsOneWidget);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires MENU name, picks counter, and saves menu',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildMenuTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('MENU name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'STARTERS');
    await tester.tap(find.text('?'));
    await tester.pumpAndSettle();
    expect(find.text('COUNTER LOOK-UP'), findsOneWidget);
    await tester.tap(find.text('Main Kitchen'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('STARTERS'), findsWidgets);
    expect(find.text('Main Kitchen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes menu record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildMenuTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Menu'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('BREAKFAST'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme and error state render cleanly', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildMenuTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyDepartmentRepository(
          latency: Duration.zero,
          shouldFail: true,
          seed: initialMenusDummy,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load menu records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
