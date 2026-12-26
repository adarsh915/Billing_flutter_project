import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/swipe_card_repository.dart';
import 'package:smartserv_pos/features/swipe_cards/providers/swipe_card_provider.dart';
import 'package:smartserv_pos/features/swipe_cards/swipe_card_screen.dart';

Widget _buildSwipeCardTestApp({
  required Size size,
  ThemeData? theme,
  SwipeCardRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      swipeCardRepositoryProvider.overrideWithValue(
        repository ?? DummySwipeCardRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const SwipeCardScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Swipe Card Master with 00004 AKASH NAGRATH and lookup',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildSwipeCardTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Swipe Card Master'), findsOneWidget);
    expect(find.text('Manage Your Cards'), findsOneWidget);
    expect(find.text('CARD NO :'), findsOneWidget);
    expect(find.text('AKASH NAGRATH'), findsWidgets);
    expect(find.text('Food Court'), findsOneWidget);
    expect(find.text('New Customer Entry'), findsOneWidget);
    expect(find.text('Generate'), findsOneWidget);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires Card Name and Save persists new swipe card',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildSwipeCardTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Card Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'KIRAN JOSHI');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('KIRAN JOSHI'), findsWidgets);
    expect(find.text('Card Name is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes swipe card record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildSwipeCardTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Swipe Card'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('PRIYA SHARMA'), findsWidgets);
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
      _buildSwipeCardTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummySwipeCardRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load swipe card records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
