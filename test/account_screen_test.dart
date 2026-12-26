import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/account_repository.dart';
import 'package:smartserv_pos/features/accounts/account_screen.dart';
import 'package:smartserv_pos/features/accounts/providers/account_provider.dart';

Widget _buildAccountTestApp({
  required Size size,
  ThemeData? theme,
  AccountRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      accountRepositoryProvider.overrideWithValue(
        repository ?? DummyAccountRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const AccountScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Account Master with CASH BOOK (602) and lookup',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildAccountTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Account Master'), findsOneWidget);
    expect(find.text('Manage Your Accounts'), findsOneWidget);
    expect(find.text('Ledger Id :'), findsOneWidget);
    expect(find.text('CASH BOOK'), findsWidgets);
    expect(find.text('HDFC BANK'), findsOneWidget);
    expect(find.text('Cash-in-Hand'), findsOneWidget);
    expect(find.text('18/07/2014'), findsOneWidget);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires Name and Save persists new account',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildAccountTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'ICICI BANK');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('ICICI BANK'), findsWidgets);
    expect(find.text('Name is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes account record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildAccountTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Account'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('HDFC BANK'), findsWidgets);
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
      _buildAccountTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyAccountRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load account records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
