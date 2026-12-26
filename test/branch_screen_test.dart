import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/branch_repository.dart';
import 'package:smartserv_pos/features/branches/branch_screen.dart';
import 'package:smartserv_pos/features/branches/providers/branch_provider.dart';

Widget _buildBranchTestApp({
  required Size size,
  ThemeData? theme,
  BranchRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      branchRepositoryProvider.overrideWithValue(
        repository ?? DummyBranchRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const BranchScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Branch Master and hides passcode from lookup',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildBranchTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Branch Master'), findsOneWidget);
    expect(find.text('Manage Your Branches'), findsOneWidget);
    expect(find.text('Branch Code :'), findsOneWidget);
    expect(find.text('Branch Name * :'), findsOneWidget);
    expect(find.text('City & Pincode :'), findsOneWidget);
    expect(find.text('Database Name :'), findsOneWidget);
    expect(find.text('Main Branch'), findsWidgets);
    expect(find.text('Connaught Place Outlet'), findsOneWidget);
    expect(find.text('main_demo_code'), findsNothing);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires Branch Name and Save persists new branch',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildBranchTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Branch Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'Airport Branch');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Airport Branch'), findsWidgets);
    expect(find.text('Branch Name is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes branch record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildBranchTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Branch'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Connaught Place Outlet'), findsWidgets);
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
      _buildBranchTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyBranchRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load branch records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
