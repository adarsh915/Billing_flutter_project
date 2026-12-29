import 'package:flutter_test/flutter_test.dart';
import 'package:smartserv_pos/data/repositories/home_menu_repository.dart';

void main() {
  group('DummyHomeMenuRepository', () {
    test('returns all 7 top menu items in exact order', () async {
      const repo = DummyHomeMenuRepository(latency: Duration.zero);

      final items = await repo.fetchTopMenuItems();

      expect(
        items.map((item) => item.label).toList(),
        const [
          'POS',
          'Inventory',
          'Financial Accounting',
          'Master',
          'Payroll',
          'Utilities',
          'Help',
        ],
      );
      expect(
        items.map((item) => item.totalItemCount).toList(),
        const [25, 8, 8, 19, 4, 24, 4],
      );

      final utilLabels = items
          .firstWhere((item) => item.id == 'utilities')
          .sections
          .expand((s) => s.items)
          .map((sub) => sub.label)
          .toList();
      expect(
        utilLabels,
        containsAll(const ['WhatsApp Integration', 'Email Integration']),
      );

      final posItems =
          items.firstWhere((item) => item.id == 'pos').sections.expand((s) => s.items);
      final gstReports =
          posItems.firstWhere((sub) => sub.id == 'pos_gst_reports');
      final miscReport =
          posItems.firstWhere((sub) => sub.id == 'pos_misc_report');
      expect(gstReports.children.length, 7);
      expect(miscReport.children.length, 16);

      final invItems = items
          .firstWhere((item) => item.id == 'inventory')
          .sections
          .expand((s) => s.items);
      final stockReports =
          invItems.firstWhere((sub) => sub.id == 'inv_stock_reports');
      expect(stockReports.children.length, 13);
    });

    test('returns all 16 action cards in exact order', () async {
      const repo = DummyHomeMenuRepository(latency: Duration.zero);

      final actions = await repo.fetchMenuActions();

      expect(
        actions.map((action) => action.label).toList(),
        const [
          'Sale Bill',
          'KOT',
          'Item Purchase',
          'Challan',
          'Item Waste',
          'Day Open',
          'Cash In/Out',
          'Database Repair',
          'Stock Correction',
          'Stock Summary',
          'Ledger',
          'Requisition',
          'Day Close',
          'Print Label',
          'Quotation',
          'Salesman Record',
        ],
      );
    });

    test('throws StateError when shouldFail is true', () async {
      const repo = DummyHomeMenuRepository(
        latency: Duration.zero,
        shouldFail: true,
      );

      expect(repo.fetchTopMenuItems(), throwsStateError);
      expect(repo.fetchMenuActions(), throwsStateError);
    });
  });
}
