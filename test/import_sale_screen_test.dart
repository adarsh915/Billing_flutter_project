import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/hardware/database_file_picker.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/core/widgets/error_state.dart';
import 'package:smartserv_pos/data/models/import_sale.dart';
import 'package:smartserv_pos/data/repositories/import_sale_repository.dart';
import 'package:smartserv_pos/features/utilities/import_sale/presentation/providers/import_sale_provider.dart';
import 'package:smartserv_pos/features/utilities/import_sale/presentation/screens/import_sale_screen.dart';

class _FakeSaleFilePicker implements DatabaseFilePicker {
  _FakeSaleFilePicker(this.pickedPath);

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

Widget _buildImportSaleTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  ImportSaleRepository? repository,
  DatabaseFilePicker? filePicker,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      importSaleRepositoryProvider.overrideWithValue(
        repository ?? DummyImportSaleRepository(latency: Duration.zero),
      ),
      if (filePicker != null)
        importSaleFilePickerProvider.overrideWithValue(filePicker),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ImportSaleScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyImportSaleRepository validates file extension & computes paise totals',
      () async {
    final repo = DummyImportSaleRepository(latency: Duration.zero);
    final samples = await repo.fetchSampleFiles();
    expect(samples.length, 3);

    final preview = await repo.loadPreview(samples.first);
    expect(preview.length, 5);
    expect(preview.first.channelPricePaise, 52000);

    final result = await repo.importSales(samples.first, preview);
    expect(result.importedCount, 4);
    expect(result.skippedCount, 1);
    expect(result.totalAmountPaise, greaterThan(0));
    expect(result.rows.first.status, ImportSaleRowStatus.imported);

    await expectLater(
      repo.loadPreview('C:\\temp\\invalid.pdf'),
      throwsFormatException,
    );

    final failingRepo = DummyImportSaleRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(
      failingRepo.loadPreview(samples.first),
      throwsStateError,
    );
  });

  testWidgets(
      'ImportSaleScreen picks file & renders preview table cleanly at 1280x568 and 1920x1080',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildImportSaleTestApp(
          scopeKey: ValueKey(size),
          size: size,
          filePicker: _FakeSaleFilePicker(
            r'C:\SmartServ\Imports\Zomato_Swiggy_Sales_26Dec2026.xlsx',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('IMPORT SALE'), findsOneWidget);
      await tester.tap(find.text('?'));
      await tester.pumpAndSettle();

      expect(find.text('ZOM-88412'), findsOneWidget);
      expect(find.text('Kaju Katli (500g)'), findsOneWidget);
      expect(find.text('Rs 520.00'), findsWidgets);
      expect(find.text('Import Sale [F12]'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'ImportSaleScreen confirms import, supports dark theme, Clear & error state',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildImportSaleTestApp(
        size: size,
        theme: AppTheme.dark,
        filePicker: _FakeSaleFilePicker(
          r'C:\SmartServ\Imports\Zomato_Swiggy_Sales_26Dec2026.xlsx',
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('?'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Import Sale [F12]'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Import Sale'), findsOneWidget);

    await tester.tap(find.text('Import Sale'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Imported 4 sale row(s), Skipped 1 duplicate(s)'),
      findsOneWidget,
    );

    // Clear resets table to empty hint.
    await tester.tap(find.text('Clear [F8]'));
    await tester.pumpAndSettle();
    expect(find.text('No file loaded'), findsOneWidget);

    // Invalid extension displays ErrorState cleanly.
    await tester.enterText(find.byType(TextField), r'C:\temp\notes.txt');
    await tester.tap(find.text('Load File [F5]'));
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(
      find.textContaining('Unsupported file type'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
