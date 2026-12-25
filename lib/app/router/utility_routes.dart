import 'package:go_router/go_router.dart';

import '../../features/utilities/bill_setup_screen.dart';

abstract final class UtilityRoutes {
  static const String billSetup = '/utilities/bill-setup';
}

final List<RouteBase> utilityRoutes = [
  GoRoute(
    path: UtilityRoutes.billSetup,
    builder: (context, state) => const BillSetupScreen(),
  ),
];

