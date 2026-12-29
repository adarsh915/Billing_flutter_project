import 'package:go_router/go_router.dart';

import '../../features/accounts/account_screen.dart';
import '../../features/barcode/barcode_screen.dart';
import '../../features/barcode_generate/barcode_generate_screen.dart';
import '../../features/branches/branch_screen.dart';
import '../../features/combos/combo_screen.dart';
import '../../features/customer_rates/customer_rate_screen.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/discounts/discount_screen.dart';
import '../../features/fa_groups/fa_group_screen.dart';
import '../../features/floors/floor_screen.dart';
import '../../features/groups/department_screen.dart';
import '../../features/groups/menu_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/items/item_screen.dart';
import '../../features/modifiers/modifier_screen.dart';
import '../../features/payments/payment_method_screen.dart';
import '../../features/random_items/random_item_screen.dart';
import '../../features/salesman/salesman_screen.dart';
import '../../features/swipe_cards/swipe_card_screen.dart';
import '../../features/tables/table_screen.dart';
import '../../features/units/unit_screen.dart';
import '../../features/users/user_screen.dart';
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
  static const String branchMaster = '/master/branches';
  static const String accountMaster = '/master/accounts';
  static const String swipeCardMaster = '/master/swipe-cards';
  static const String userMaster = '/master/users';
  static const String departmentMaster = '/master/groups/departments';
  static const String menuMaster = '/master/groups/menus';
  static const String itemMaster = '/master/items';
  static const String paymentModeMaster = '/master/payment-methods';
  static const String barcodePrinting = '/master/barcode-printing';
  static const String barcodeGeneration = '/master/barcode-generation';
  static const String comboItem = '/master/combo-items';
  static const String randomItemMaster = '/master/random-items';
  static const String customerRateMaster = '/master/customer-rates';
  static const String discountMaster = '/master/discounts';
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
        GoRoute(
          path: AppRoutes.branchMaster,
          builder: (context, state) => const BranchScreen(),
        ),
        GoRoute(
          path: AppRoutes.accountMaster,
          builder: (context, state) => const AccountScreen(),
        ),
        GoRoute(
          path: AppRoutes.swipeCardMaster,
          builder: (context, state) => const SwipeCardScreen(),
        ),
        GoRoute(
          path: AppRoutes.userMaster,
          builder: (context, state) => const UserScreen(),
        ),
        GoRoute(
          path: AppRoutes.departmentMaster,
          builder: (context, state) => const DepartmentScreen(),
        ),
        GoRoute(
          path: AppRoutes.menuMaster,
          builder: (context, state) => const MenuScreen(),
        ),
        GoRoute(
          path: AppRoutes.itemMaster,
          builder: (context, state) => const ItemScreen(),
        ),
        GoRoute(
          path: AppRoutes.paymentModeMaster,
          builder: (context, state) => const PaymentMethodScreen(),
        ),
        GoRoute(
          path: AppRoutes.barcodePrinting,
          builder: (context, state) => const BarcodeScreen(),
        ),
        GoRoute(
          path: AppRoutes.barcodeGeneration,
          builder: (context, state) => const BarcodeGenerateScreen(),
        ),
        GoRoute(
          path: AppRoutes.comboItem,
          builder: (context, state) => const ComboScreen(),
        ),
        GoRoute(
          path: AppRoutes.randomItemMaster,
          builder: (context, state) => const RandomItemScreen(),
        ),
        GoRoute(
          path: AppRoutes.customerRateMaster,
          builder: (context, state) => const CustomerRateScreen(),
        ),
        GoRoute(
          path: AppRoutes.discountMaster,
          builder: (context, state) => const DiscountScreen(),
        ),
        ...utilityRoutes,
      ],
    ),
  ],
);
