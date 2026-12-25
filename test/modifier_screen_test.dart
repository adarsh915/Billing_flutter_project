import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/modifier_repository.dart';
import 'package:smartserv_pos/features/modifiers/modifier_screen.dart';
import 'package:smartserv_pos/features/modifiers/providers/modifier_provider.dart';

Widget _buildModifierTestApp({
  required Size size,
  ThemeData? theme,
  ModifierRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      modifierRepositoryProvider.overrideWithValue(
        repository ?? DummyModifierRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ModifierScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Modifier Master with lookup at 1280x720', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildModifierTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Modifier Master'), findsOneWidget);
    expect(find.text('Manage Your Modifiers'), findsOneWidget);
    expect(find.text('Modifier Code :'), findsOneWidget);
    expect(find.text('Name * :'), findsOneWidget);
    expect(find.text('EXTRA CHEESE'), findsWidgets);
    expect(find.text('LESS SPICY'), findsOneWidget);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires Name and Save persists new modifier',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildModifierTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'NO SALT');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('NO SALT'), findsWidgets);
    expect(find.text('Name is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes modifier record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildModifierTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Modifier'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('EXTRA CHEESE'), findsNothing);
    expect(find.text('LESS SPICY'), findsWidgets);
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
      _buildModifierTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyModifierRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load modifier records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
