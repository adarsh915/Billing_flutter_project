import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/item_repository.dart';
import 'package:smartserv_pos/features/barcode/barcode_screen.dart';
import 'package:smartserv_pos/features/barcode/providers/barcode_provider.dart';

Widget _buildBarcodeTestApp({
  required Size size,
  ThemeData? theme,
  ItemRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      barcodeItemRepositoryProvider.overrideWithValue(
        repository ?? DummyItemRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const BarcodeScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Barcode Printing and generates barcode', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildBarcodeTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Barcode Printing'), findsOneWidget);
    expect(find.text('Print Barcodes'), findsOneWidget);
    expect(find.text('HING JEERA PEANUTS'), findsOneWidget);
    expect(find.text('Add weight to barcode'), findsOneWidget);

    await tester.tap(find.text('Generate Barcode on\nBarcode Printer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Generated barcode: 890'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('? opens ITEM HELP modal with With Stock filter and selection',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildBarcodeTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('barcode_item_help_button')));
    await tester.pumpAndSettle();

    expect(find.text('ITEM HELP'), findsOneWidget);
    expect(find.text('With Stock'), findsOneWidget);
    expect(find.text('EXPIRY'), findsOneWidget);
    expect(find.text('RATE'), findsOneWidget);
    expect(find.text('STOCK'), findsOneWidget);
    expect(find.text('MRP'), findsOneWidget);

    await tester.tap(find.text('With Stock'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enter'));
    await tester.pumpAndSettle();
    expect(find.text('ITEM HELP'), findsNothing);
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

    await tester.pumpWidget(_buildBarcodeTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Barcode Printing'), findsOneWidget);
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
      _buildBarcodeTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyItemRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Unable to load items for barcode printing.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
