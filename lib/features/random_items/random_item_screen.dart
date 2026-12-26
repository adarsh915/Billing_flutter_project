import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/item_help_dialog.dart';
import '../../core/widgets/loading_state.dart';
import '../../data/models/pos_item.dart';
import 'providers/random_item_provider.dart';
import 'widgets/random_item_table.dart';

/// Random Item screen inside the shared `PosShell` `ShellRoute`.
class RandomItemScreen extends ConsumerStatefulWidget {
  const RandomItemScreen({super.key});

  @override
  ConsumerState<RandomItemScreen> createState() => _RandomItemScreenState();
}

class _RandomItemScreenState extends ConsumerState<RandomItemScreen> {
  String? _selectedCode;

  void _showMessage(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _openItemHelp(List<PosItem> catalog) async {
    final chosen = await ItemHelpDialog.show(
      context,
      items: catalog,
      initialSelectedId: _selectedCode,
    );
    if (chosen == null || !mounted) return;
    ref.read(randomItemListProvider.notifier).addItem(chosen);
    setState(() => _selectedCode = chosen.id);
    _showMessage('Added ${chosen.name}.');
  }

  Future<void> _onSaveAndPrint() async {
    final saved = await ref.read(randomItemListProvider.notifier).saveAll();
    final totalQty = ref.read(randomItemTotalQuantityProvider);
    _showMessage(
      'Saved & sent ${saved.length} random item(s) (Qty: $totalQty) to printer.',
    );
  }

  void _onExit() {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final linesAsync = ref.watch(randomItemListProvider);
    final catalog = ref.watch(randomItemCatalogProvider).value ?? const [];

    return linesAsync.when(
      loading: () => const LoadingState(message: 'Loading random items...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load random item data.',
        onRetry: () => ref.invalidate(randomItemListProvider),
      ),
      data: (lines) {
        final effectiveSelected = _selectedCode ??
            (lines.isNotEmpty ? lines.first.itemCode : null);

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () => _openItemHelp(catalog),
            MasterShortcuts.save: _onSaveAndPrint,
            MasterShortcuts.exit: _onExit,
          },
          child: Focus(
            autofocus: true,
            child: ColoredBox(
              color: posColors.pageBackground,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final outerPadding = constraints.maxWidth < 600
                      ? AppSizes.spaceMd
                      : AppSizes.spaceXl;

                  return Padding(
                    padding: EdgeInsets.all(outerPadding),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorScheme.surface,
                        borderRadius: BorderRadius.circular(
                          AppSizes.masterCardRadius,
                        ),
                        border: Border.all(color: posColors.cardBorder),
                        boxShadow: [
                          BoxShadow(
                            color: posColors.cardShadow,
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _RandomItemTitleBar(
                            onAddPressed: () => _openItemHelp(catalog),
                            onClosePressed: _onExit,
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSizes.spaceLg),
                              child: RandomItemTable(
                                lines: lines,
                                selectedCode: effectiveSelected,
                                onSelect: (code) =>
                                    setState(() => _selectedCode = code),
                                onQuantityChanged: (code, qty) => ref
                                    .read(randomItemListProvider.notifier)
                                    .updateQuantity(code, qty),
                                onRemoveLine: (code) {
                                  ref
                                      .read(randomItemListProvider.notifier)
                                      .removeLine(code);
                                  if (_selectedCode == code) {
                                    setState(() => _selectedCode = null);
                                  }
                                },
                                onAddPressed: () => _openItemHelp(catalog),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.spaceLg,
                              vertical: AppSizes.spaceMd,
                            ),
                            decoration: BoxDecoration(
                              color: posColors.softBlueBar,
                              border: Border(
                                top: BorderSide(color: posColors.cardBorder),
                              ),
                            ),
                            child: Wrap(
                              spacing: AppSizes.spaceMd,
                              runSpacing: AppSizes.spaceSm,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _RandomItemActionButton(
                                  key: const ValueKey('random_save_print_btn'),
                                  icon: Icons.save_rounded,
                                  label: 'Save & Print\n[F12]',
                                  bgColor: posColors.editBg,
                                  fgColor: posColors.editIcon,
                                  textColor: posColors.cardContent,
                                  onTap: _onSaveAndPrint,
                                ),
                                _RandomItemActionButton(
                                  key: const ValueKey('random_exit_btn'),
                                  icon: Icons.dangerous_rounded,
                                  label: 'Exit (Esc)',
                                  bgColor: posColors.cancelBg,
                                  fgColor: posColors.cancelIcon,
                                  textColor: posColors.cardContent,
                                  onTap: _onExit,
                                ),
                                if (constraints.maxWidth >= 520)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: AppSizes.spaceSm,
                                    ),
                                    child: Text(
                                      'Items: ${lines.length}',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: posColors.cardContent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RandomItemTitleBar extends StatelessWidget {
  const _RandomItemTitleBar({
    required this.onAddPressed,
    required this.onClosePressed,
  });

  final VoidCallback onAddPressed;
  final VoidCallback onClosePressed;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: AppSizes.masterTitleBarHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
      color: posColors.headerBackground,
      child: Row(
        children: [
          Icon(
            Icons.casino_rounded,
            size: 26,
            color: posColors.onHeader,
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Text(
              'Random Item',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(
                color: posColors.onHeader,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton.icon(
            key: const ValueKey('random_add_item_btn'),
            onPressed: onAddPressed,
            style: TextButton.styleFrom(
              foregroundColor: posColors.onHeader,
              backgroundColor: posColors.headerSelectedBackground,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spaceMd,
                vertical: AppSizes.spaceSm,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(
              'Add [F2]',
              style: textTheme.bodySmall?.copyWith(
                color: posColors.onHeader,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceSm),
          Tooltip(
            message: 'Close (Esc)',
            child: Material(
              color: posColors.cancelIcon,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey('random_close_btn'),
                onTap: onClosePressed,
                child: SizedBox(
                  width: 34,
                  height: 30,
                  child: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: posColors.onHeader,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RandomItemActionButton extends StatelessWidget {
  const _RandomItemActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    required this.textColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppSizes.radiusCard);

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 132, minHeight: 62),
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: fgColor.withValues(alpha: 0.45), width: 1.2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceXl,
              vertical: AppSizes.spaceSm,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: fgColor),
                const SizedBox(height: AppSizes.spaceXs),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
