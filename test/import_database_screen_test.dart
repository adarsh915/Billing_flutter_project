import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/hardware/database_file_picker.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/core/widgets/error_state.dart';
import 'package:smartserv_pos/data/dummy/import_database_dummy.dart';
import 'package:smartserv_pos/data/models/import_database.dart';
import 'package:smartserv_pos/data/repositories/import_database_repository.dart';
import 'package:smartserv_pos/features/utilities/import_database/presentation/providers/import_database_provider.dart';
import 'package:smartserv_pos/features/utilities/import_database/presentation/screens/import_database_screen.dart';
import 'package:smartserv_pos/features/utilities/import_database/presentation/widgets/import_database_widgets.dart';

class _FakeFilePicker implements DatabaseFilePicker {
  _FakeFilePicker(this.pickedByExtension);

  final Map<String, String> pickedByExtension;
  final List<List<String>> requestedExtensions = [];

  @override
  bool get isNativeSupported => true;

  @override
  Future<String?> pickFile({
    required String dialogTitle,
    required String filterLabel,
    required List<String> extensions,
  }) async {
    requestedExtensions.add(extensions);
    for (final ext in extensions) {
      final path = pickedByExtension[ext];
      if (path != null) return path;
    }
    return null;
  }
}

Widget _buildImportDbTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  ImportDatabaseRepository? repository,
  DatabaseFilePicker? filePicker,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      importDatabaseRepositoryProvider.overrideWithValue(
        repository ?? DummyImportDatabaseRepository(latency: Duration.zero),
      ),
      if (filePicker != null)
        databaseFilePickerProvider.overrideWithValue(filePicker),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ImportDatabaseScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyImportDatabaseRepository validates and executes Access & SQL imports',
      () async {
    final repo = DummyImportDatabaseRepository(latency: Duration.zero);
    final files = await repo.fetchAvailableMdbFiles();
    expect(files.length, 3);

    final accessCfg = DatabaseImportConfig(
      fromDateUtc: ImportDatabaseDummy.defaultFromDateUtc,
      toDateUtc: ImportDatabaseDummy.defaultToDateUtc,
      engine: DatabaseSourceEngine.access,
      selectedScopes: const {ImportScopeOption.user, ImportScopeOption.sale},
      accessFilePath: files.first,
      serverName: '',
      databaseName: '',
      loginId: '',
      password: '',
    );
    final accessSummary = await repo.runImport(accessCfg);
    expect(accessSummary.moduleResults.length, 2);
    expect(accessSummary.totalImported, greaterThan(0));

    final invalidSql = accessCfg.copyWith(
      engine: DatabaseSourceEngine.sql,
      serverName: '',
    );
    await expectLater(repo.runImport(invalidSql), throwsFormatException);

    final failingRepo = DummyImportDatabaseRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(failingRepo.runImport(accessCfg), throwsStateError);
  });

  testWidgets(
      'ImportDatabaseScreen renders cleanly at 1280x568 and 1920x1080 without overflow',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildImportDbTestApp(scopeKey: ValueKey(size), size: size),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('IMPORT DATABASE FROM OTHER DATABASE'),
        findsOneWidget,
      );
      expect(find.text('Source Type :'), findsOneWidget);
      expect(find.text('Proceed'), findsOneWidget);
      expect(find.text('Exit'), findsOneWidget);
      expect(find.text('IMPORT QUEUE'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'ImportDatabaseScreen picks Access & SQL files, disables right-panel hover/selection, confirms import & handles errors',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final fakePicker = _FakeFilePicker({
      'mdb': r'E:\biling-existing\SmartServ\pos22.mdb',
      'sql': r'E:\biling-existing\SmartServ\SmartServ_HO.sql',
    });

    await tester.pumpWidget(
      _buildImportDbTestApp(
        size: size,
        theme: AppTheme.dark,
        filePicker: fakePicker,
      ),
    );
    await tester.pumpAndSettle();

    // Right-side panel rows are display-only: no InkWell hover/tap and no selectedRow tint.
    final resultPanelFinder = find.byType(ImportResultPanel);
    expect(
      find.descendant(of: resultPanelFinder, matching: find.byType(InkWell)),
      findsNothing,
    );
    await tester.tap(find.descendant(
      of: resultPanelFinder,
      matching: find.text('Sale'),
    ));
    await tester.pumpAndSettle();
    final saleRowContainer = tester.widget<Container>(
      find.byKey(const ValueKey('sale')),
    );
    expect(
      (saleRowContainer.decoration! as BoxDecoration).color,
      Colors.transparent,
    );

    // Clicking Select on Access Database opens file picker and populates chosen .mdb file.
    await tester.tap(find.descendant(
      of: find.widgetWithText(ImportFieldRow, 'Access Database'),
      matching: find.text('Select'),
    ));
    await tester.pumpAndSettle();
    expect(fakePicker.requestedExtensions.last, const ['mdb', 'accdb']);
    expect(find.text(r'E:\biling-existing\SmartServ\pos22.mdb'), findsWidgets);

    // Switch to Sql engine, pick SQL file via Database Name Select, and test connection.
    await tester.tap(find.text('Sql'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.widgetWithText(ImportFieldRow, 'Database Name'),
      matching: find.text('Select'),
    ));
    await tester.pumpAndSettle();
    expect(fakePicker.requestedExtensions.last, const ['sql', 'mdf', 'bak']);
    expect(
      find.text(r'E:\biling-existing\SmartServ\SmartServ_HO.sql'),
      findsWidgets,
    );

    await tester.tap(find.text('Test Link'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Connected to'), findsOneWidget);

    // Proceed opens ConfirmDialog -> Execute updates IMPORT SUMMARY table.
    await tester.tap(find.text('Proceed'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Database Import'), findsOneWidget);

    await tester.tap(find.text('Proceed Import'));
    await tester.pumpAndSettle();
    expect(find.text('IMPORT SUMMARY'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Repository failure shows ErrorState cleanly.
    await tester.pumpWidget(
      _buildImportDbTestApp(
        scopeKey: const ValueKey('err'),
        size: size,
        repository: DummyImportDatabaseRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proceed'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Proceed Import'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(
      find.text('Unable to reach external database service'),
      findsWidgets,
    );
  });
}
