import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/user_repository.dart';
import 'package:smartserv_pos/features/users/providers/user_provider.dart';
import 'package:smartserv_pos/features/users/user_screen.dart';

Widget _buildUserTestApp({
  required Size size,
  ThemeData? theme,
  UserRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      userRepositoryProvider.overrideWithValue(
        repository ?? DummyUserRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const UserScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads User Master with SUPER and hides password from lookup',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildUserTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('User Master'), findsOneWidget);
    expect(find.text('Manage Users'), findsOneWidget);
    expect(find.text('Cashier Id :'), findsOneWidget);
    expect(find.text('SUPER'), findsWidgets);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('10/02/2002'), findsOneWidget);
    expect(find.text('ALL BRANCHES'), findsOneWidget);
    expect(find.text('super_demo_password'), findsNothing);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add validates Cashier Name and matching passwords',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildUserTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Cashier Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'CASHIER2');
    await tester.enterText(find.byType(TextField).at(2), 'abc123');
    await tester.enterText(find.byType(TextField).at(3), 'xyz456');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(3), 'abc123');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('CASHIER2'), findsWidgets);
    expect(find.text('Passwords do not match'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Rights button and branch lookup work cleanly', (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildUserTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.textContaining('Rights ('));
    await tester.pumpAndSettle();
    expect(find.text('POS Billing'), findsNothing);
    expect(
      find.text(
        'User Rights page is available under Utilities → User Rights.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('?'));
    await tester.pumpAndSettle();
    expect(find.text('BRANCH LOOK-UP'), findsOneWidget);
    expect(find.text('Main Branch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes user record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildUserTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete User'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('MANAGER'), findsWidgets);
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
      _buildUserTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyUserRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load user records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
