import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/hardware/database_file_picker.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/core/widgets/error_state.dart';
import 'package:smartserv_pos/data/models/import_master.dart';
import 'package:smartserv_pos/data/repositories/import_master_repository.dart';
import 'package:smartserv_pos/features/utilities/import_master/presentation/providers/import_master_provider.dart';
import 'package:smartserv_pos/features/utilities/import_master/presentation/screens/import_master_screen.dart';

class _FakeMasterFilePicker implements DatabaseFilePicker {
  _FakeMasterFilePicker(this.pickedPath);

  final String? pickedPath;

  @override
  bool get isNativeSupported => true;

  @override
  Future<String?> pickFile({
    required String dialogTitle,
    required String filterLabel,
    required List<String> extensions,
  }) async =>
      pickedPath;
}

Widget _buildImportMasterTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  ImportMasterRepository? repository,
  DatabaseFilePicker? filePicker,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      importMasterRepositoryProvider.overrideWithValue(
        repository ?? DummyImportMasterRepository(latency: Duration.zero),
      ),
      if (filePicker != null)
        importMasterFilePickerProvider.overrideWithValue(filePicker),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ImportMasterScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyImportMasterRepository loads all modes, validates files & commits',
      () async {
    final repo = DummyImportMasterRepository(latency: Duration.zero);
    for (final mode in ImportMasterMode.values) {
      final files = await repo.fetchSampleFiles(mode);
      final preview = await repo.loadPreview(mode, files.first);
      expect(preview.rows, isNotEmpty);
      expect(preview.columns.length, preview.rows.first.cells.length);
    }

    final itemPreview = await repo.loadPreview(
      ImportMasterMode.item,
      r'C:\SmartServ\Imports\Items_Master_Dec2026.xlsx',
    );
    final res = await repo.importMaster(
      preview: itemPreview,
      updateStock: true,
      deletePreviousMaster: true,
    );
    expect(res.importedCount, 5);
    expect(res.updatedStock, isTrue);
    expect(res.deletedPreviousMaster, isTrue);

    await expectLater(
      repo.loadPreview(ImportMasterMode.item, r'C:\temp\notes.txt'),
      throwsFormatException,
    );

    final failingRepo = DummyImportMasterRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(
      failingRepo.loadPreview(
        ImportMasterMode.item,
        r'C:\SmartServ\Imports\Items_Master_Dec2026.xlsx',
      ),
      throwsStateError,
    );
  });

  testWidgets(
      'ImportMasterScreen picks file & renders preview table cleanly at 1280x568 and 1920x1080',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildImportMasterTestApp(
          scopeKey: ValueKey(size),
          size: size,
          filePicker: _FakeMasterFilePicker(
            r'C:\SmartServ\Imports\Items_Master_Dec2026.xlsx',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('IMPORT MASTER FROM EXCEL'), findsOneWidget);
      for (final mode in ImportMasterMode.values) {
        expect(find.text(mode.label), findsWidgets);
      }

      // Column headers render immediately for Item, Customer, and Combos before file load.
      expect(find.text('ITEMNAME'), findsOneWidget);
      expect(find.text('GROUP8'), findsOneWidget);

      await tester.tap(find.text('Import Customer'));
      await tester.pumpAndSettle();
      expect(find.text('ADDRESS1'), findsOneWidget);
      expect(find.text('TEL.NO'), findsOneWidget);
      expect(find.text('EMAIL'), findsOneWidget);

      await tester.tap(find.text('Import Combos'));
      await tester.pumpAndSettle();
      expect(find.text('COMBO CODE'), findsOneWidget);
      expect(find.text('RATE'), findsOneWidget);

      await tester.tap(find.text('Import Item'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('?'));
      await tester.pumpAndSettle();

      expect(find.text('Kaju Katli (1 Kg)'), findsOneWidget);
      expect(find.text('Import Item [F12]'), findsOneWidget);
      expect(find.text('Update Stock'), findsOneWidget);
      expect(find.text('Delete Previous Master'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'ImportMasterScreen switches modes, warns on Delete Previous Master, dark theme & error state',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildImportMasterTestApp(
        size: size,
        theme: AppTheme.dark,
        filePicker: _FakeMasterFilePicker(
          r'C:\SmartServ\Imports\Customers_Master.xlsx',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('?'));
    await tester.pumpAndSettle();

    // Switch mode to Import Customer -> updates grid & bottom button text.
    await tester.tap(find.text('Import Customer'));
    await tester.pumpAndSettle();
    expect(find.text('Agra Sweets Distributors'), findsOneWidget);
    expect(find.text('Import Customer [F12]'), findsOneWidget);

    await tester.tap(find.text('Update Stock'));
    await tester.tap(find.text('Delete Previous Master'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Import Customer [F12]'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Import Customer'), findsOneWidget);
    expect(
      find.textContaining('Delete Previous Master'),
      findsWidgets,
    );

    await tester.tap(find.text('Import Customer').last);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Import Customer completed: 3 record(s) imported'),
      findsOneWidget,
    );

    // Invalid extension triggers ErrorState cleanly.
    await tester.enterText(find.byType(TextField), r'C:\temp\bad.pdf');
    await tester.tap(find.text('Load [F5]'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.textContaining('Unsupported file type'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
