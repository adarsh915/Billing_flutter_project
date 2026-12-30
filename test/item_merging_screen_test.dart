import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/core/widgets/error_state.dart';
import 'package:smartserv_pos/data/models/item_merging.dart';
import 'package:smartserv_pos/data/repositories/item_merging_repository.dart';
import 'package:smartserv_pos/features/utilities/item_merging/presentation/providers/item_merging_provider.dart';
import 'package:smartserv_pos/features/utilities/item_merging/presentation/screens/item_merging_screen.dart';

Widget _buildItemMergingTestApp({
  Key? scopeKey,
  required Size size,
  ThemeData? theme,
  ItemMergingRepository? repository,
}) {
  return ProviderScope(
    key: scopeKey,
    overrides: [
      itemMergingRepositoryProvider.overrideWithValue(
        repository ?? DummyItemMergingRepository(latency: Duration.zero),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light,
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(size: size),
          child: const ItemMergingScreen(),
        ),
      ),
    ),
  );
}

void main() {
  test('DummyItemMergingRepository filters, prevents self-merge & merges stock',
      () async {
    final repo = DummyItemMergingRepository(latency: Duration.zero);
    final allItems = await repo.fetchCandidates(
      mode: MergeEntityMode.itemMaster,
    );
    expect(allItems.length, 6);

    final withStock = await repo.fetchCandidates(
      mode: MergeEntityMode.itemMaster,
      withStockOnly: true,
    );
    expect(withStock.every((c) => c.stock > 0), isTrue);

    final keep = allItems[0]; // Stock 42
    final oldDup = allItems[1]; // Stock 8

    await expectLater(
      repo.mergeRecords(
        mode: MergeEntityMode.itemMaster,
        oldRecord: keep,
        newRecord: keep,
      ),
      throwsFormatException,
    );

    final merged = await repo.mergeRecords(
      mode: MergeEntityMode.itemMaster,
      oldRecord: oldDup,
      newRecord: keep,
    );
    expect(merged.mergedStock, 50);

    final after = await repo.fetchCandidates(mode: MergeEntityMode.itemMaster);
    expect(after.any((c) => c.id == oldDup.id), isFalse);

    final failingRepo = DummyItemMergingRepository(
      latency: Duration.zero,
      shouldFail: true,
    );
    await expectLater(
      failingRepo.fetchCandidates(mode: MergeEntityMode.itemMaster),
      throwsStateError,
    );
  });

  testWidgets(
      'ItemMergingScreen renders cleanly at 1280x568 and 1920x1080 without overflow',
      (tester) async {
    for (final size in const [Size(1280, 568), Size(1920, 1080)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        _buildItemMergingTestApp(scopeKey: ValueKey(size), size: size),
      );
      await tester.pumpAndSettle();

      expect(find.text('ITEM / ACCOUNT MERGING'), findsOneWidget);
      expect(find.text('Item Master'), findsOneWidget);
      expect(find.text('Accounts'), findsOneWidget);
      expect(find.text('Old A/c'), findsOneWidget);
      expect(find.text('New A/c'), findsOneWidget);
      expect(find.text('ITEM HELP'), findsOneWidget);
      expect(find.text('Kaju Katli (1 Kg)'), findsOneWidget);
      expect(find.text('Confirm'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'ItemMergingScreen assigns Old/New via ITEM HELP, confirms merge, switches Accounts & handles errors',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildItemMergingTestApp(size: size, theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();

    // Tap old item -> assigns Old A/c, auto-advances to New A/c -> tap new item.
    await tester.tap(find.text('Kaju Katli 1Kg Box'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaju Katli (1 Kg)'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Merged Stock: 50'), findsOneWidget);

    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm Item Master Merge'), findsOneWidget);

    await tester.tap(find.text('Confirm Merge'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Moved 19 record(s).'), findsOneWidget);

    // Switch to Accounts mode shows ACCOUNT HELP.
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();
    expect(find.text('ACCOUNT HELP'), findsOneWidget);
    expect(find.text('Agra Sweets Distributors'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Error state renders cleanly when repository fails.
    await tester.pumpWidget(
      _buildItemMergingTestApp(
        scopeKey: const ValueKey('err'),
        size: size,
        repository: DummyItemMergingRepository(
          latency: Duration.zero,
          shouldFail: true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ErrorState), findsOneWidget);
    expect(
      find.text('Unable to reach Item Merging service'),
      findsOneWidget,
    );
  });

  testWidgets(
      'ItemMergingScreen keeps search focus while typing and picks first match on Enter',
      (tester) async {
    const size = Size(1920, 1080);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      _buildItemMergingTestApp(
        scopeKey: const ValueKey('search-focus'),
        size: size,
        repository: DummyItemMergingRepository(
          latency: const Duration(milliseconds: 120),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final searchField = find.byType(TextField);
    await tester.tap(searchField);
    await tester.pump();

    // Type incrementally across debounce without losing search field focus.
    await tester.enterText(searchField, 'K');
    await tester.pump(const Duration(milliseconds: 250));
    expect(tester.testTextInput.hasAnyClients, isTrue);

    await tester.enterText(searchField, 'Masala');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(find.text('103 — Masala Dosa'), findsOneWidget);
    expect(tester.testTextInput.hasAnyClients, isTrue);
    expect(tester.takeException(), isNull);
  });
}
