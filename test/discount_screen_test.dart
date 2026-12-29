import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/discount_repository.dart';
import 'package:smartserv_pos/data/repositories/item_repository.dart';
import 'package:smartserv_pos/features/discounts/discount_screen.dart';
import 'package:smartserv_pos/features/discounts/providers/discount_provider.dart';

Widget _buildTestApp({
  required Size size,
  ThemeData? theme,
  DiscountRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      discountRepositoryProvider.overrideWithValue(
        repository ?? DummyDiscountRepository(latency: Duration.zero),
      ),
      discountItemRepositoryProvider.overrideWithValue(
        DummyItemRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const DiscountScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Discount Master fields and lookup panel at 1280x720',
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

    expect(find.text('Discount Master'), findsOneWidget);
    expect(find.text('Discount Code :'), findsOneWidget);
    expect(find.text('Discount Name * :'), findsOneWidget);
    expect(find.text('Bill Amount :'), findsOneWidget);
    expect(find.text('Bill Discount'), findsOneWidget);
    expect(find.text('Item :'), findsOneWidget);
    expect(find.text('Buy Qty :'), findsOneWidget);
    expect(find.text('Discounted Item :'), findsOneWidget);
    expect(find.text('Get Qty :'), findsOneWidget);
    expect(find.text('Active :'), findsOneWidget);
    expect(find.text('Active date from :'), findsOneWidget);
    expect(find.text('Active date to :'), findsOneWidget);
    expect(find.text('FESTIVE BILL OFFER'), findsWidgets);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add validates Discount Name and saves new rule', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Discount Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'SUMMER SPECIAL');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('SUMMER SPECIAL'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes discount record',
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

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Discount'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('SNACKS COMBO 5%'), findsWidgets);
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
        repository: DummyDiscountRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load discount records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
