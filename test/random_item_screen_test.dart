import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/item_repository.dart';
import 'package:smartserv_pos/data/repositories/random_item_repository.dart';
import 'package:smartserv_pos/features/random_items/providers/random_item_provider.dart';
import 'package:smartserv_pos/features/random_items/random_item_screen.dart';

Widget _buildRandomItemTestApp({
  required Size size,
  ThemeData? theme,
  RandomItemRepository? repository,
  ItemRepository? itemRepository,
}) {
  return ProviderScope(
    overrides: [
      randomItemRepositoryProvider.overrideWithValue(
        repository ?? DummyRandomItemRepository(latency: Duration.zero),
      ),
      randomItemCatalogRepositoryProvider.overrideWithValue(
        itemRepository ?? DummyItemRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const RandomItemScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads initial random item 100 SWEETS qty 1', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildRandomItemTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Random Item'), findsOneWidget);
    expect(find.text('Item Code'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);
    expect(find.text('100'), findsOneWidget);
    expect(find.text('SWEETS'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Exit (Esc)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add [F2] opens shared ITEM HELP and adds selected item',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildRandomItemTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('random_add_item_btn')));
    await tester.pumpAndSettle();

    expect(find.text('ITEM HELP'), findsOneWidget);
    await tester.tap(find.text('ALOO BHUJIA #2'));
    await tester.pumpAndSettle();

    expect(find.text('ITEM HELP'), findsNothing);
    expect(find.text('ALOO BHUJIA #2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('increments quantity and saves with SnackBar feedback',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildRandomItemTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('random_qty_inc_100')));
    await tester.pumpAndSettle();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('random_save_print_btn')));
    await tester.pumpAndSettle();

    expect(
      find.text('Saved & sent 1 random item(s) (Qty: 2) to printer.'),
      findsOneWidget,
    );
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

    await tester.pumpWidget(_buildRandomItemTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('SWEETS'), findsOneWidget);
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
      _buildRandomItemTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyRandomItemRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load random item data.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
