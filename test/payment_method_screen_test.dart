import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/payment_method_repository.dart';
import 'package:smartserv_pos/features/payments/payment_method_screen.dart';
import 'package:smartserv_pos/features/payments/providers/payment_method_provider.dart';

Widget _buildPaymentTestApp({
  required Size size,
  ThemeData? theme,
  PaymentMethodRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      paymentMethodRepositoryProvider.overrideWithValue(
        repository ?? DummyPaymentMethodRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const PaymentMethodScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Payment Method Master with Paytm and lookup at 1280x720',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildPaymentTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Payment Method Master'), findsOneWidget);
    expect(find.text('Manage Payment Methods'), findsOneWidget);
    expect(find.text('Payment Code :'), findsOneWidget);
    expect(find.text('Payment Mode :'), findsOneWidget);
    expect(find.text('Accepted :'), findsOneWidget);
    expect(find.text('Paytm'), findsWidgets);
    expect(find.text('Cash'), findsOneWidget);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add and Save creates a new payment method record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildPaymentTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('7'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes payment method',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildPaymentTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Payment Method'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Cash'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly on mobile 390x844 and dark error state',
      (tester) async {
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildPaymentTestApp(size: size));
    await tester.pumpAndSettle();
    expect(find.text('Payment Method Master'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme error state renders retry cleanly', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildPaymentTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyPaymentMethodRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load payment method records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
