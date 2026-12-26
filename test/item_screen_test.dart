import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/item_repository.dart';
import 'package:smartserv_pos/features/items/item_screen.dart';
import 'package:smartserv_pos/features/items/providers/item_provider.dart';

Widget _buildItemTestApp({
  required Size size,
  ThemeData? theme,
  ItemRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      itemRepositoryProvider.overrideWithValue(
        repository ?? DummyItemRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ItemScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Item Master with HEENG and 520 generated items',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildItemTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Item Master'), findsOneWidget);
    expect(find.text('Manage Items'), findsOneWidget);
    expect(find.text('HING JEERA PEANUTS'), findsWidgets);
    expect(find.text('SNACKS1'), findsOneWidget);
    expect(find.text('NAMKEEN'), findsOneWidget);
    expect(find.text('LOOK-UP (520)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires ITEM NAME and Save persists new item',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildItemTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('ITEM NAME is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'KAJU BARFI');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('KAJU BARFI'), findsWidgets);
    expect(find.text('ITEM NAME is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly on mobile 390x844 with zero overflow',
      (tester) async {
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildItemTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Item Master'), findsOneWidget);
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
      _buildItemTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyItemRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load item records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
