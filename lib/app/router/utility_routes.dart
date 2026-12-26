import 'package:go_router/go_router.dart';

import '../../features/utilities/bill_setup/presentation/screens/bill_setup_screen.dart';
import '../../features/utilities/export_tally/presentation/screens/export_tally_screen.dart';
import '../../features/utilities/group_setup/presentation/screens/group_setup_screen.dart';
import '../../features/utilities/import_database/presentation/screens/import_database_screen.dart';
import '../../features/utilities/import_master/presentation/screens/import_master_screen.dart';
import '../../features/utilities/import_sale/presentation/screens/import_sale_screen.dart';
import '../../features/utilities/item_merging/presentation/screens/item_merging_screen.dart';
import '../../features/utilities/log_report/presentation/screens/log_report_screen.dart';
import '../../features/utilities/sql_query/presentation/screens/sql_query_screen.dart';
import '../../features/utilities/update_tax/presentation/screens/update_tax_screen.dart';
import '../../features/utilities/user_rights/presentation/screens/user_rights_screen.dart';

abstract final class UtilityRoutes {
  static const String billSetup = '/utilities/bill-setup';
  static const String userRights = '/utilities/user-rights';
  static const String logReport = '/utilities/log-report';
  static const String sqlQuery = '/utilities/sql-query';
  static const String importDatabase = '/utilities/import-database';
  static const String importSale = '/utilities/import-sale';
  static const String exportTally = '/utilities/export-tally';
  static const String updateTax = '/utilities/update-tax';
  static const String importMaster = '/utilities/import-master';
  static const String itemMerging = '/utilities/item-merging';
  static const String groupSetup = '/utilities/group-setup';
}

final List<RouteBase> utilityRoutes = [
  GoRoute(
    path: UtilityRoutes.billSetup,
    builder: (context, state) => const BillSetupScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.userRights,
    builder: (context, state) => const UserRightsScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.logReport,
    builder: (context, state) => const LogReportScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.sqlQuery,
    builder: (context, state) => const SqlQueryScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.importDatabase,
    builder: (context, state) => const ImportDatabaseScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.importSale,
    builder: (context, state) => const ImportSaleScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.exportTally,
    builder: (context, state) => const ExportTallyScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.updateTax,
    builder: (context, state) => const UpdateTaxScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.importMaster,
    builder: (context, state) => const ImportMasterScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.itemMerging,
    builder: (context, state) => const ItemMergingScreen(),
  ),
  GoRoute(
    path: UtilityRoutes.groupSetup,
    builder: (context, state) => const GroupSetupScreen(),
  ),
];

