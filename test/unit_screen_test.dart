import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/unit_repository.dart';
import 'package:smartserv_pos/features/units/providers/unit_provider.dart';
import 'package:smartserv_pos/features/units/unit_screen.dart';

Widget _buildUnitTestApp({
  required Size size,
  ThemeData? theme,
  UnitRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      unitRepositoryProvider.overrideWithValue(
        repository ?? DummyUnitRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const UnitScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Unit Master with PCS and lookup at 1280x720',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildUnitTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Unit'), findsOneWidget);
    expect(find.text('Manage Your Unit'), findsOneWidget);
    expect(find.text('Lookup [F2]'), findsOneWidget);
    expect(find.text('Unit * :'), findsOneWidget);
    expect(find.text('PCS'), findsWidgets);
    expect(find.text('KG'), findsOneWidget);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires Unit and Save persists new unit', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildUnitTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Unit is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'BAG');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('BAG'), findsWidgets);
    expect(find.text('Unit is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes unit record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildUnitTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Unit'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('PCS'), findsNothing);
    expect(find.text('KG'), findsWidgets);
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
      _buildUnitTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyUnitRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load unit records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
