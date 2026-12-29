import '../models/sql_query.dart';

/// Sample Indian retail & restaurant POS tables and quick SQL presets for dummy execution.
abstract final class SqlQueryDummy {
  static const List<SqlQueryPreset> presets = [
    SqlQueryPreset(
      id: 'items_all',
      label: 'All Items',
      sql: 'SELECT * FROM items;',
    ),
    SqlQueryPreset(
      id: 'bills_void',
      label: 'Void Bills',
      sql: "SELECT * FROM bills WHERE status = 'VOID';",
    ),
    SqlQueryPreset(
      id: 'salesmen_all',
      label: 'Salesmen',
      sql: 'SELECT * FROM salesmen;',
    ),
    SqlQueryPreset(
      id: 'audit_logs_top',
      label: 'Audit Logs',
      sql: 'SELECT * FROM audit_logs LIMIT 5;',
    ),
    SqlQueryPreset(
      id: 'show_tables',
      label: 'Show Tables',
      sql: 'SHOW TABLES;',
    ),
  ];

  static const Map<String, ({List<String> columns, List<List<String>> rows})>
      tables = {
    'items': (
      columns: ['ITEM_CODE', 'ITEM_NAME', 'GROUP', 'RATE', 'GST_%', 'STOCK'],
      rows: [
        ['100', 'Kaju Katli (1 Kg)', 'Sweets', 'Rs 1,040.00', '5', '42'],
        ['101', 'Motichoor Laddu', 'Sweets', 'Rs 520.00', '5', '65'],
        ['102', 'Paneer Tikka', 'Tandoor', 'Rs 240.00', '5', '28'],
        ['103', 'Masala Dosa', 'South Indian', 'Rs 160.00', '5', '50'],
        ['104', 'Cold Coffee', 'Beverages', 'Rs 110.00', '18', '80'],
        ['105', 'Gulab Jamun (2 Pcs)', 'Sweets', 'Rs 70.00', '5', '95'],
      ],
    ),
    'bills': (
      columns: ['BILL_NO', 'BILL_DATE', 'COUNTER', 'NET_AMT', 'PAY_MODE', 'STATUS'],
      rows: [
        ['HO-1091', '25/12/2026', 'POS-1', 'Rs 1,280.00', 'UPI', 'PAID'],
        ['HO-1090', '25/12/2026', 'POS-2', 'Rs 460.00', 'CASH', 'PAID'],
        ['HO-1089', '25/12/2026', 'POS-1', 'Rs 1,029.00', 'CASH', 'VOID'],
        ['HO-1088', '25/12/2026', 'POS-1', 'Rs 2,200.00', 'CARD', 'PAID'],
        ['HO-1028', '24/12/2026', 'POS-1', 'Rs 850.00', 'UPI', 'VOID'],
      ],
    ),
    'salesmen': (
      columns: ['CODE', 'NAME', 'MOBILE', 'ACTIVE', 'COMM_%'],
      rows: [
        ['SM01', 'Rajesh Tiwari', '9810011223', 'Y', '2'],
        ['SM02', 'Pooja Verma', '9810044556', 'Y', '1'],
        ['SM03', 'Vikas Yadav', '9810077889', 'Y', '2'],
      ],
    ),
    'audit_logs': (
      columns: ['LOG_ID', 'USER', 'MODULE', 'ACTION', 'REF_NO', 'SUMMARY'],
      rows: [
        ['LOG-1024', 'MGR1', 'POS', 'VOID / CANCEL', 'HO-1089', 'Bill HO-1089 voided after wrong table settlement'],
        ['LOG-1023', 'CASH1', 'POS', 'DISCOUNT', 'HO-1087', 'Manual 12% bill discount applied'],
        ['LOG-1022', 'ADMIN', 'Utilities', 'SECURITY', 'USR_CASH1', 'Updated User Rights for CASH1'],
        ['LOG-1021', 'CASH1', 'POS', 'CASH DRAWER', 'DRW-044', 'Cash Drawer opened manually'],
        ['LOG-1020', 'KOT1', 'KOT', 'VOID / CANCEL', 'KOT-088', 'Cancelled Table T7 KOT item'],
      ],
    ),
    'bill_setup': (
      columns: ['COMPANY_NAME', 'PREFIX', 'BILL_ROUND', 'GST_TYPE', 'START_BILL'],
      rows: [
        ['BRIJ BHOG MISTHAN BHANDAR', 'HO-', 'Y', 'V', '1092'],
        ['SMARTSERV SWEETS & BAKERY', 'BR2-', 'Y', 'A', '401'],
      ],
    ),
  };
}
