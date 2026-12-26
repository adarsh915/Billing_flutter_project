import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/combo_repository.dart';
import 'package:smartserv_pos/data/repositories/item_repository.dart';
import 'package:smartserv_pos/features/combos/combo_screen.dart';
import 'package:smartserv_pos/features/combos/providers/combo_provider.dart';

Widget _buildComboTestApp({
  required Size size,
  ThemeData? theme,
  ComboRepository? comboRepository,
  ItemRepository? itemRepository,
}) {
  return ProviderScope(
    overrides: [
      comboRepositoryProvider.overrideWithValue(
        comboRepository ?? DummyComboRepository(latency: Duration.zero),
      ),
      comboItemCatalogRepositoryProvider.overrideWithValue(
        itemRepository ?? DummyItemRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ComboScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Combo Item with derived AMOUNT total in paise',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildComboTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('ITEM CODE'), findsOneWidget);
    expect(find.text('Valid Till'), findsOneWidget);
    expect(find.text('HING JEERA PEANUTS'), findsOneWidget);
    expect(find.text('KAJU KATLI #1'), findsOneWidget);
    // 1 * 170.00 + 2 * 55.00 = Rs 280.00
    expect(find.text('Rs 280.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F2 opens shared ITEM HELP modal and adds selected item to combo',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildComboTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('combo_f2_button')));
    await tester.pumpAndSettle();

    expect(find.text('ITEM HELP'), findsOneWidget);
    await tester.tap(find.text('ALOO BHUJIA #2'));
    await tester.pumpAndSettle();

    expect(find.text('ITEM HELP'), findsNothing);
    // 280.00 + 70.00 = Rs 350.00
    expect(find.text('Rs 350.00'), findsOneWidget);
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

    await tester.pumpWidget(_buildComboTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('AMOUNT'), findsOneWidget);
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
      _buildComboTestApp(
        size: size,
        theme: AppTheme.dark,
        comboRepository: DummyComboRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load combo item data.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
