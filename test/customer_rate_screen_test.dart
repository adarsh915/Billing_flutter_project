import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/account_repository.dart';
import 'package:smartserv_pos/data/repositories/customer_rate_repository.dart';
import 'package:smartserv_pos/data/repositories/item_repository.dart';
import 'package:smartserv_pos/features/customer_rates/customer_rate_screen.dart';
import 'package:smartserv_pos/features/customer_rates/providers/customer_rate_provider.dart';

Widget _buildTestApp({
  required Size size,
  ThemeData? theme,
  CustomerRateRepository? rateRepository,
}) {
  return ProviderScope(
    overrides: [
      customerRateRepositoryProvider.overrideWithValue(
        rateRepository ?? DummyCustomerRateRepository(latency: Duration.zero),
      ),
      customerRateAccountRepositoryProvider.overrideWithValue(
        DummyAccountRepository(latency: Duration.zero),
      ),
      customerRateItemRepositoryProvider.overrideWithValue(
        DummyItemRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const CustomerRateScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders Customer Rate Master fields and table headers',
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

    expect(find.text('Customer Rate Master'), findsOneWidget);
    expect(find.text('PARTY CODE :'), findsOneWidget);
    expect(find.text('F2'), findsOneWidget);
    expect(find.text('Purchase'), findsOneWidget);
    expect(find.text('Item Code'), findsOneWidget);
    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Quantity'), findsOneWidget);
    expect(find.text('Rate'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('F2 opens party lookup, loads rates, toggles Purchase, saves',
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

    await tester.tap(find.byKey(const ValueKey('crm_f2_button')));
    await tester.pumpAndSettle();

    expect(find.text('PARTY LOOK-UP'), findsOneWidget);
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();

    expect(find.text('HING JEERA PEANUTS'), findsOneWidget);
    expect(find.text('Rs 165.00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('crm_purchase_checkbox')));
    await tester.pumpAndSettle();
    expect(find.text('Rs 135.00'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('crm_save_btn')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Saved 1 Purchase rate(s)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly on mobile 390x844 and dark theme',
      (tester) async {
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    expect(find.text('Customer Rate Master'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
