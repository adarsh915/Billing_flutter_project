import 'package:go_router/go_router.dart';

import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/home/home_screen.dart';
import '../../features/salesman/salesman_screen.dart';
import '../../features/tables/table_screen.dart';
import '../shell/pos_shell.dart';
import 'utility_routes.dart';

abstract final class AppRoutes {
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String salesmanMaster = '/master/salesman';
  static const String tableMaster = '/master/tables';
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
        ...utilityRoutes,
      ],
    ),
  ],
);
