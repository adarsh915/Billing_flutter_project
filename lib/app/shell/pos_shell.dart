import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/responsive.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/navigation/action_toolbar.dart';
import '../../core/widgets/navigation/mobile_action_grid.dart';
import '../../core/widgets/navigation/pos_drawer.dart';
import '../../core/widgets/navigation/top_menu_bar.dart';
import '../../data/models/menu_action.dart';
import '../../data/models/top_menu_item.dart';
import '../../features/groups/widgets/group_master_dialog.dart';
import '../router/app_router.dart';
import 'navigation_provider.dart';

/// Persistent app shell hosting the top menu bar, dropdowns, action toolbar, and mobile drawer.
class PosShell extends ConsumerWidget {
  const PosShell({
    super.key,
    required this.child,
    this.isHomeRoute = false,
  });

  final Widget child;
  final bool isHomeRoute;

  void _showSelectionSnackBar(BuildContext context, String label) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(label),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _navigateOrNotify(
    BuildContext context, {
    required String? route,
    required String fallbackLabel,
  }) {
    if (route != null && GoRouter.maybeOf(context) != null) {
      context.go(route);
      return;
    }
    _showSelectionSnackBar(context, fallbackLabel);
  }

  void _onBrandTap(BuildContext context, WidgetRef ref) {
    ref.read(openMenuIdProvider.notifier).close();
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    }
  }

  void _onToggleMenu(WidgetRef ref, TopMenuItem item) {
    ref.read(selectedMenuIdProvider.notifier).select(item.id);
    if (item.sections.isEmpty) {
      ref.read(openMenuIdProvider.notifier).close();
      return;
    }
    ref.read(openMenuIdProvider.notifier).toggle(item.id);
  }

  void _onCloseMenu(WidgetRef ref) {
    ref.read(openMenuIdProvider.notifier).close();
  }

  Future<void> _onSubItemTap(
    BuildContext context,
    WidgetRef ref,
    TopMenuItem menu,
    MenuSubItem subItem,
    MenuSubItem? parent,
  ) async {
    ref.read(selectedMenuIdProvider.notifier).select(menu.id);
    ref.read(openMenuIdProvider.notifier).close();

    if (subItem.id == 'master_group') {
      final choice = await GroupMasterDialog.show(context);
      if (choice == null || !context.mounted) return;
      if (choice == GroupMasterChoice.department &&
          GoRouter.maybeOf(context) != null) {
        context.go(AppRoutes.departmentMaster);
        return;
      }
      if (choice == GroupMasterChoice.menu &&
          GoRouter.maybeOf(context) != null) {
        context.go(AppRoutes.menuMaster);
        return;
      }
      _showSelectionSnackBar(context, 'Group Master → ${choice.label}');
      return;
    }

    final path = parent != null
        ? '${menu.label} → ${parent.label} → ${subItem.label}'
        : '${menu.label} → ${subItem.label}';
    _navigateOrNotify(context, route: subItem.route, fallbackLabel: path);
  }

  void _onActionTap(BuildContext context, WidgetRef ref, MenuAction action) {
    ref.read(openMenuIdProvider.notifier).close();
    ref.read(selectedActionIdProvider.notifier).select(action.id);
    _navigateOrNotify(
      context,
      route: action.route,
      fallbackLabel: action.label,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final posColors = context.posColors;
    final menuItemsAsync = ref.watch(topMenuItemsProvider);
    final actionsAsync = ref.watch(menuActionsProvider);
    final selectedMenuId = ref.watch(selectedMenuIdProvider);
    final openMenuId = ref.watch(openMenuIdProvider);
    final selectedActionId = ref.watch(selectedActionIdProvider);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isTablet = Responsive.isTablet(screenWidth);

    final topMenuBar = menuItemsAsync.when(
      data: (items) {
        if (items.isEmpty) {
          return Container(
            height: AppSizes.topMenuHeight,
            color: posColors.headerBackground,
          );
        }
        return TopMenuBar(
          items: items,
          selectedId: selectedMenuId,
          openMenuId: openMenuId,
          scrollable: isTablet,
          onToggleMenu: (item) => _onToggleMenu(ref, item),
          onCloseMenu: () => _onCloseMenu(ref),
          onSubItemTap: (menu, subItem, parent) =>
              _onSubItemTap(context, ref, menu, subItem, parent),
        );
      },
      loading: () => Container(
        height: AppSizes.topMenuHeight,
        color: posColors.headerBackground,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
        child: SizedBox(
          width: AppSizes.spaceXl,
          height: AppSizes.spaceXl,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: posColors.onHeader,
          ),
        ),
      ),
      error: (_, _) => Container(
        height: AppSizes.topMenuHeight,
        color: posColors.headerBackground,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
        child: Row(
          children: [
            Text(
              'Unable to load menu',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: posColors.onHeader,
                  ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            TextButton(
              onPressed: () => ref.invalidate(topMenuItemsProvider),
              child: Text(
                'Retry',
                style: TextStyle(color: posColors.brandIcon),
              ),
            ),
          ],
        ),
      ),
    );

    final drawer = menuItemsAsync.when(
      data: (items) => PosDrawer(
        items: items,
        selectedId: selectedMenuId,
        onSubItemTap: (menu, subItem, parent) =>
            _onSubItemTap(context, ref, menu, subItem, parent),
      ),
      loading: () => const Drawer(
        width: AppSizes.mobileDrawerWidth,
        child: LoadingState(message: 'Loading menu...'),
      ),
      error: (_, _) => Drawer(
        width: AppSizes.mobileDrawerWidth,
        child: ErrorState(
          message: 'Unable to load menu.',
          onRetry: () => ref.invalidate(topMenuItemsProvider),
        ),
      ),
    );

    final toolbar = actionsAsync.when(
      data: (actions) {
        if (actions.isEmpty) {
          return Container(
            width: double.infinity,
            color: posColors.toolbarBackground,
            padding: const EdgeInsets.all(AppSizes.toolbarPadding),
            child: const EmptyState(
              title: 'No actions available',
              icon: Icons.apps_outlined,
            ),
          );
        }
        return ActionToolbar(
          actions: actions,
          selectedActionId: selectedActionId,
          onBrandTap: () => _onBrandTap(context, ref),
          onActionTap: (action) => _onActionTap(context, ref, action),
        );
      },
      loading: () => Container(
        width: double.infinity,
        color: posColors.toolbarBackground,
        padding: const EdgeInsets.all(AppSizes.toolbarPadding),
        child: const LoadingState(
          compact: true,
          message: 'Loading POS actions...',
        ),
      ),
      error: (_, _) => Container(
        width: double.infinity,
        color: posColors.toolbarBackground,
        padding: const EdgeInsets.all(AppSizes.toolbarPadding),
        child: ErrorState(
          compact: true,
          message: 'Unable to load POS actions.',
          onRetry: () => ref.invalidate(menuActionsProvider),
        ),
      ),
    );

    final mobileBody = isHomeRoute
        ? actionsAsync.when(
            data: (actions) {
              if (actions.isEmpty) {
                return const EmptyState(
                  title: 'No actions available',
                  subtitle: 'Quick POS actions will appear here.',
                  icon: Icons.apps_outlined,
                );
              }
              return MobileActionGrid(
                actions: actions,
                selectedActionId: selectedActionId,
                onBrandTap: () => _onBrandTap(context, ref),
                onActionTap: (action) => _onActionTap(context, ref, action),
              );
            },
            loading: () => const LoadingState(message: 'Loading POS actions...'),
            error: (_, _) => ErrorState(
              message: 'Unable to load POS actions.',
              onRetry: () => ref.invalidate(menuActionsProvider),
            ),
          )
        : child;

    return AppShell(
      mobileTitle: 'POS System',
      topMenuBar: topMenuBar,
      toolbar: toolbar,
      drawer: drawer,
      desktopBody: child,
      mobileBody: mobileBody,
    );
  }
}
