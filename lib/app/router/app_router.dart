import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/fa_groups/fa_group_screen.dart';
import '../../features/floors/floor_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/modifiers/modifier_screen.dart';
import '../../features/salesman/salesman_screen.dart';
import '../../features/tables/table_screen.dart';
import '../../features/units/unit_screen.dart';
import '../shell/pos_shell.dart';
import 'utility_routes.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String salesmanMaster = '/master/salesman';
  static const String tableMaster = '/master/tables';
  static const String floorMaster = '/master/floors';
  static const String modifierMaster = '/master/modifiers';
  static const String faGroupMaster = '/master/fa-groups';
  static const String unitMaster = '/master/units';
}

final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    ShellRoute(
      builder: (context, state, child) => PosShell(
        isHomeRoute: state.matchedLocation == AppRoutes.home,
        child: child,
      ),
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: AppRoutes.dashboard,
          builder: (context, state) => const DashboardPage(),
        ),
        GoRoute(
          path: AppRoutes.salesmanMaster,
          builder: (context, state) => const SalesmanScreen(),
        ),
        GoRoute(
          path: AppRoutes.tableMaster,
          builder: (context, state) => const TableScreen(),
        ),
        GoRoute(
          path: AppRoutes.floorMaster,
          builder: (context, state) => const FloorScreen(),
        ),
        GoRoute(
          path: AppRoutes.modifierMaster,
          builder: (context, state) => const ModifierScreen(),
        ),
        GoRoute(
          path: AppRoutes.faGroupMaster,
          builder: (context, state) => const FaGroupScreen(),
        ),
        GoRoute(
          path: AppRoutes.unitMaster,
          builder: (context, state) => const UnitScreen(),
        ),
        ...utilityRoutes,
      ],
    ),
  ],
);
