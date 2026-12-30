import '../models/import_database.dart';

/// Realistic dummy `.mdb` sources, SQL defaults, and per-module row counts.
abstract final class ImportDatabaseDummy {
  static final DateTime defaultFromDateUtc = DateTime.utc(2026, 12, 25);
  static final DateTime defaultToDateUtc = DateTime.utc(2026, 12, 25);

  static const List<String> sampleMdbFiles = [
    r'C:\SmartServ\Backup\BrijBhog_HO_2026.mdb',
    r'C:\SmartServ\Data\Branch2_POS.mdb',
    r'D:\POS_Archive\SmartServ_Dec2026.mdb',
  ];

  static const List<String> sampleSqlFiles = [
    r'C:\SmartServ\Backup\SmartServ_HO_2026.sql',
    r'C:\SmartServ\Data\SmartServ_HO.mdf',
    r'D:\POS_Archive\SmartServ_HO.bak',
  ];

  static const String defaultServer = r'.\SQLEXPRESS';
  static const String defaultDatabase = 'SmartServ_HO';
  static const String defaultLoginId = 'sa';

  static const Map<ImportScopeOption, ({int source, int skipped})>
      moduleCounts = {
    ImportScopeOption.master: (source: 540, skipped: 12),
    ImportScopeOption.shopConfig: (source: 18, skipped: 0),
    ImportScopeOption.user: (source: 8, skipped: 1),
    ImportScopeOption.sale: (source: 1284, skipped: 4),
    ImportScopeOption.purchase: (source: 196, skipped: 2),
    ImportScopeOption.voucher: (source: 84, skipped: 0),
    ImportScopeOption.issueChallan: (source: 46, skipped: 1),
    ImportScopeOption.attendance: (source: 62, skipped: 0),
  };
}
