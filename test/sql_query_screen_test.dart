import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/sql_query_repository.dart';
import 'package:smartserv_pos/features/utilities/sql_query/presentation/providers/sql_query_provider.dart';
import 'package:smartserv_pos/features/utilities/sql_query/presentation/screens/sql_query_screen.dart';

Widget _buildSqlQueryTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  SqlQueryRepository? repository,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      sqlQueryRepositoryProvider.overrideWithValue(
        repository ?? DummySqlQueryRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const SqlQueryScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummySqlQueryRepository executes SELECT, SHOW TABLES, writes, and errors',
      () async {
    final repo = DummySqlQueryRepository(latency: Duration.zero);
    final presets = await repo.fetchPresets();
    expect(presets.length, 5);

    final items = await repo.execute('SELECT * FROM items;');
    expect(items.columns, contains('ITEM_NAME'));
    expect(items.rows.length, 6);

    final voids =
        await repo.execute("SELECT * FROM bills WHERE status = 'VOID';");
    expect(voids.rows.length, 2);

    final tables = await repo.execute('SHOW TABLES;');
    expect(tables.rows.length, 5);

    expect(isDestructiveSqlQuery('UPDATE items SET rate = 100;'), isTrue);
    expect(isDestructiveSqlQuery('SELECT * FROM items;'), isFalse);

    final update = await repo.execute('UPDATE items SET stock = 10;');
    expect(update.isWriteQuery, isTrue);
    expect(update.affectedRows, 1);

    await expectLater(
      repo.execute('SELECT * FROM missing_table;'),
      throwsFormatException,
    );

    final failingRepo = DummySqlQueryRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(failingRepo.execute('SHOW TABLES;'), throwsStateError);
  });

  testWidgets(
      'SqlQueryScreen runs queries & presets cleanly at 1280x568 and 1920x1080',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildSqlQueryTestApp(scopeKey: ValueKey(size), size: size),
      );
      await tester.pumpAndSettle();

      expect(find.text('SQL QUERY CONSOLE'), findsOneWidget);
      await tester.tap(find.text('Run [F5]'));
      await tester.pumpAndSettle();

      expect(find.text('6 row(s) returned from "items".'), findsOneWidget);
      expect(find.text('Kaju Katli (1 Kg)'), findsOneWidget);
      expect(find.text('Copy CSV'), findsOneWidget);

      await tester.tap(find.text('Void Bills'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Run [F5]'));
      await tester.pumpAndSettle();
      expect(find.text('HO-1089'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'SqlQueryScreen confirms destructive SQL, handles dark theme, errors & Clear',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildSqlQueryTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    // Destructive query triggers ConfirmDialog before execution.
    await tester.enterText(
      find.byType(TextField),
      'UPDATE items SET rate = 1100;',
    );
    await tester.tap(find.text('Run [F5]'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Write / Modify SQL'), findsOneWidget);

    await tester.tap(find.text('Execute Query'));
    await tester.pumpAndSettle();
    expect(find.text('Executed cleanly (Dummy Mode)'), findsOneWidget);

    // Clear resets input & result area.
    await tester.tap(find.text('Clear [F8]'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Enter a SQL query or choose a preset above'),
      findsOneWidget,
    );

    // Syntax/table error displays ErrorState cleanly.
    await tester.enterText(find.byType(TextField), 'SELECT * FROM bad_table;');
    await tester.tap(find.text('Run [F5]'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Table "bad_table" not found'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
