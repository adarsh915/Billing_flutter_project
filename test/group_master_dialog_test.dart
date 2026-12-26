import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/features/groups/widgets/group_master_dialog.dart';

void main() {
  testWidgets('renders GROUP MASTER dialog with Department and Menu options',
      (tester) async {
    GroupMasterChoice? selected;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                selected = await GroupMasterDialog.show(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('GROUP MASTER'), findsOneWidget);
    expect(find.text('DEPARTMENT'), findsOneWidget);
    expect(find.text('MENU'), findsOneWidget);

    await tester.tap(find.text('DEPARTMENT'));
    await tester.pumpAndSettle();

    expect(selected, GroupMasterChoice.department);
    expect(find.text('GROUP MASTER'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme and narrow viewport close cleanly with X button',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => GroupMasterDialog.show(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.text('GROUP MASTER'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
