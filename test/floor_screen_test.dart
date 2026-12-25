import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/floor_repository.dart';
import 'package:smartserv_pos/features/floors/floor_screen.dart';
import 'package:smartserv_pos/features/floors/providers/floor_provider.dart';

Widget _buildFloorTestApp({
  required Size size,
  ThemeData? theme,
  FloorRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      floorRepositoryProvider.overrideWithValue(
        repository ?? DummyFloorRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const FloorScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Floor Master with REST and lookup at 1280x720',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildFloorTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Floor Master'), findsOneWidget);
    expect(find.text('Manage Your Floor & Tables'), findsOneWidget);
    expect(find.text('Floor Code :'), findsOneWidget);
    expect(find.text('Floor Name * :'), findsOneWidget);
    expect(find.text('REST'), findsWidgets);
    expect(find.text('AC HALL'), findsOneWidget);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires Floor Name, picks color, and saves new floor',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildFloorTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Floor Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'BALCONY');
    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();
    expect(find.text('Select Floor Color'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('color_${0xFFE8F5E9}')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('BALCONY'), findsWidgets);
    expect(find.text('Floor Name is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes floor record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildFloorTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Floor'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('REST'), findsNothing);
    expect(find.text('AC HALL'), findsWidgets);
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
      _buildFloorTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyFloorRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load floor records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
