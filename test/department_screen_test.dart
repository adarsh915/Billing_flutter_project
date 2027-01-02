import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/department_repository.dart';
import 'package:smartserv_pos/features/groups/department_screen.dart';
import 'package:smartserv_pos/features/groups/providers/department_provider.dart';

Widget _buildDepartmentTestApp({
  required Size size,
  ThemeData? theme,
  DepartmentRepository? repository,
}) {
  return ProviderScope(
    overrides: [
      departmentRepositoryProvider.overrideWithValue(
        repository ?? DummyDepartmentRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const DepartmentScreen(),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('loads Department Master with Ghee and new fields at 1280x720',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildDepartmentTestApp(size: size));
    await tester.pumpAndSettle();

    expect(find.text('Department Master'), findsOneWidget);
    expect(find.text('Manage Departments'), findsOneWidget);
    expect(find.text('Department Code :'), findsOneWidget);
    expect(find.text('DEPARTMENT * :'), findsOneWidget);
    expect(find.text('Kitchen Printer Name :'), findsOneWidget);
    expect(find.text('Print Your Number :'), findsOneWidget);
    expect(find.text('Discount % :'), findsOneWidget);
    expect(find.text('Update discount'), findsOneWidget);
    expect(find.text('Ghee'), findsWidgets);
    expect(find.text('LOOK-UP'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Add requires DEPARTMENT name and saves new department fields',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildDepartmentTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('DEPARTMENT name is required'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'DESSERTS');
    await tester.enterText(find.byType(TextField).at(2), 'SWEETS_PRINTER');
    await tester.enterText(find.byType(TextField).at(3), '12');
    await tester.tap(
      find.byKey(const ValueKey('dept_update_discount_checkbox')),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('DESSERTS'), findsWidgets);
    expect(find.text('SWEETS_PRINTER'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Delete opens ConfirmDialog and removes department record',
      (tester) async {
    const size = Size(1280, 720);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildDepartmentTestApp(size: size));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete Department'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('SNACKS'), findsWidgets);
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
      _buildDepartmentTestApp(
        size: size,
        theme: AppTheme.dark,
        repository: DummyDepartmentRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load department records.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
