import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smartserv_pos/core/theme/app_theme.dart';
import 'package:smartserv_pos/data/repositories/bill_setup_repository.dart';
import 'package:smartserv_pos/data/repositories/export_tally_repository.dart';
import 'package:smartserv_pos/data/repositories/group_setup_repository.dart';
import 'package:smartserv_pos/data/repositories/import_database_repository.dart';
import 'package:smartserv_pos/data/repositories/import_master_repository.dart';
import 'package:smartserv_pos/data/repositories/import_sale_repository.dart';
import 'package:smartserv_pos/data/repositories/item_merging_repository.dart';
import 'package:smartserv_pos/data/repositories/log_report_repository.dart';
import 'package:smartserv_pos/data/repositories/sql_query_repository.dart';
import 'package:smartserv_pos/data/repositories/update_tax_repository.dart';
import 'package:smartserv_pos/data/repositories/user_rights_repository.dart';
import 'package:smartserv_pos/features/utilities/bill_setup/presentation/providers/bill_setup_provider.dart';
import 'package:smartserv_pos/features/utilities/bill_setup/presentation/screens/bill_setup_screen.dart';
import 'package:smartserv_pos/features/utilities/export_tally/presentation/providers/export_tally_provider.dart';
import 'package:smartserv_pos/features/utilities/export_tally/presentation/screens/export_tally_screen.dart';
import 'package:smartserv_pos/features/utilities/group_setup/presentation/providers/group_setup_provider.dart';
import 'package:smartserv_pos/features/utilities/group_setup/presentation/screens/group_setup_screen.dart';
import 'package:smartserv_pos/features/utilities/import_database/presentation/providers/import_database_provider.dart';
import 'package:smartserv_pos/features/utilities/import_database/presentation/screens/import_database_screen.dart';
import 'package:smartserv_pos/features/utilities/import_master/presentation/providers/import_master_provider.dart';
import 'package:smartserv_pos/features/utilities/import_master/presentation/screens/import_master_screen.dart';
import 'package:smartserv_pos/features/utilities/import_sale/presentation/providers/import_sale_provider.dart';
import 'package:smartserv_pos/features/utilities/import_sale/presentation/screens/import_sale_screen.dart';
import 'package:smartserv_pos/features/utilities/item_merging/presentation/providers/item_merging_provider.dart';
import 'package:smartserv_pos/features/utilities/item_merging/presentation/screens/item_merging_screen.dart';
import 'package:smartserv_pos/features/utilities/log_report/presentation/providers/log_report_provider.dart';
import 'package:smartserv_pos/features/utilities/log_report/presentation/screens/log_report_screen.dart';
import 'package:smartserv_pos/features/utilities/sql_query/presentation/providers/sql_query_provider.dart';
import 'package:smartserv_pos/features/utilities/sql_query/presentation/screens/sql_query_screen.dart';
import 'package:smartserv_pos/features/utilities/update_tax/presentation/providers/update_tax_provider.dart';
import 'package:smartserv_pos/features/utilities/update_tax/presentation/screens/update_tax_screen.dart';
import 'package:smartserv_pos/features/utilities/user_rights/presentation/providers/user_rights_provider.dart';
import 'package:smartserv_pos/features/utilities/user_rights/presentation/screens/user_rights_screen.dart';

void main() {
  final screens = <(String, Widget)>[
    ('BillSetupScreen', const BillSetupScreen()),
    ('UserRightsScreen', const UserRightsScreen()),
    ('LogReportScreen', const LogReportScreen()),
    ('SqlQueryScreen', const SqlQueryScreen()),
    ('ImportDatabaseScreen', const ImportDatabaseScreen()),
    ('ImportSaleScreen', const ImportSaleScreen()),
    ('ExportTallyScreen', const ExportTallyScreen()),
    ('UpdateTaxScreen', const UpdateTaxScreen()),
    ('ImportMasterScreen', const ImportMasterScreen()),
    ('ItemMergingScreen', const ItemMergingScreen()),
    ('GroupSetupScreen', const GroupSetupScreen()),
  ];

  for (final (name, widget) in screens) {
    testWidgets('$name renders cleanly on mobile 360x740 & tablet 768x900',
        (tester) async {
      for (final size in const [Size(360, 740), Size(768, 900)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('$name-$size'),
            overrides: [
              billSetupRepositoryProvider.overrideWithValue(
                DummyBillSetupRepository(latency: Duration.zero),
              ),
              userRightsRepositoryProvider.overrideWithValue(
                DummyUserRightsRepository(latency: Duration.zero),
              ),
              logReportRepositoryProvider.overrideWithValue(
                DummyLogReportRepository(latency: Duration.zero),
              ),
              sqlQueryRepositoryProvider.overrideWithValue(
                DummySqlQueryRepository(latency: Duration.zero),
              ),
              importDatabaseRepositoryProvider.overrideWithValue(
                DummyImportDatabaseRepository(latency: Duration.zero),
              ),
              importSaleRepositoryProvider.overrideWithValue(
                DummyImportSaleRepository(latency: Duration.zero),
              ),
              exportTallyRepositoryProvider.overrideWithValue(
                DummyExportTallyRepository(latency: Duration.zero),
              ),
              updateTaxRepositoryProvider.overrideWithValue(
                DummyUpdateTaxRepository(latency: Duration.zero),
              ),
              importMasterRepositoryProvider.overrideWithValue(
                DummyImportMasterRepository(latency: Duration.zero),
              ),
              itemMergingRepositoryProvider.overrideWithValue(
                DummyItemMergingRepository(latency: Duration.zero),
              ),
              groupSetupRepositoryProvider.overrideWithValue(
                DummyGroupSetupRepository(latency: Duration.zero),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.light,
              home: Scaffold(
                body: MediaQuery(
                  data: MediaQueryData(size: size),
                  child: widget,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          tester.takeException(),
          isNull,
          reason: '$name overflowed or threw at $size',
        );
      }
    });
  }
}
