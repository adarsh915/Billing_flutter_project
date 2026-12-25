import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/fa_group_repository.dart';
import 'package:smartserv_pos/features/fa_groups/fa_group_screen.dart';
import 'package:smartserv_pos/features/fa_groups/providers/fa_group_provider.dart';

Widget _buildFaGroupTestApp({
  required Size size,
  ThemeData? theme,
  FaGroupRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      faGroupRepositoryProvider.overrideWithValue(
        repository ?? DummyFaGroupRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const FaGroupScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads FA Group Master with Bank Accounts (116) and lookup',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildFaGroupTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('FA Group Master'), findsOneWidget);
    expect(find.text('Manage Your Groups'), findsOneWidget);
    expect(find.text('Group Code :'), findsOneWidget);
    expect(find.text('Group Name * :'), findsOneWidget);
    expect(find.text('Balance Sheet Type :'), findsOneWidget);
    expect(find.text('Bank Accounts'), findsWidgets);
    expect(find.text('Assets'), findsOneWidget);
    expect(find.text('116'), findsWidgets);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires Group Name and Save persists new FA group',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildFaGroupTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Group Name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'Loans & Advances');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Loans & Advances'), findsWidgets);
    expect(find.text('Group Name is required'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes FA group record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildFaGroupTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete FA Group'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Cash-in-Hand'), findsWidgets);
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
      _buildFaGroupTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyFaGroupRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load FA group records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
