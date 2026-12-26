import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/item_repository.dart';
import 'package:smartserv_pos/features/barcode_generate/barcode_generate_screen.dart';
import 'package:smartserv_pos/features/barcode_generate/providers/barcode_generate_provider.dart';

Widget _buildTestApp({
  required Size size,
  ThemeData? theme,
  ItemRepository? itemRepository,
}) {
  return ProviderScope(
    overrides: [
      barcodeGenerateItemRepositoryProvider.overrideWithValue(
        itemRepository ?? DummyItemRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const BarcodeGenerateScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders Barcode Generate header, columns, and action buttons',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Barcode Generate'), findsOneWidget);
    expect(find.text('Group'), findsOneWidget);
    expect(find.text('CODE'), findsOneWidget);
    expect(find.text('NAME'), findsOneWidget);
    expect(find.text('MRP'), findsOneWidget);
    expect(find.text('Sale Rate'), findsOneWidget);
    expect(find.text('Ingredients'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Date of MFG'), findsOneWidget);
    expect(find.text('Barcode Qty'), findsOneWidget);
    expect(find.text('Show'), findsOneWidget);
    expect(find.text('Generate\nBarcode'), findsOneWidget);
    expect(find.text('Exit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Show loads items, increments qty, and generates barcodes',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('bcg_show_btn')));
    await tester.pumpAndSettle();

    expect(find.text('HING JEERA PEANUTS'), findsOneWidget);
    expect(find.text('Rs 170.00'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('bcg_qty_inc_HEENG')));
    await tester.tap(find.byKey(const ValueKey('bcg_qty_inc_HEENG')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('bcg_generate_btn')));
    await tester.pumpAndSettle();

    expect(
      find.text('Generated 2 barcode label(s) for 1 item(s).'),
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

    await tester.pumpWidget(_buildTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('bcg_show_btn')));
    await tester.pumpAndSettle();

    expect(find.text('Barcode Generate'), findsOneWidget);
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
      _buildTestApp(
        size: size,
        theme: AppTheme.dark,
        itemRepository: DummyItemRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to load items for barcode generation.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
