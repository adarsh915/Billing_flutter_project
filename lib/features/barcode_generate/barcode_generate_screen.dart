import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../data/models/barcode_generate_item.dart';
import 'providers/barcode_generate_provider.dart';
import 'widgets/barcode_generate_table.dart';

/// Barcode Generate screen inside the shared `PosShell` `ShellRoute`.
class BarcodeGenerateScreen extends ConsumerStatefulWidget {
  const BarcodeGenerateScreen({super.key});

  @override
  ConsumerState<BarcodeGenerateScreen> createState() =>
      _BarcodeGenerateScreenState();
}

class _BarcodeGenerateScreenState extends ConsumerState<BarcodeGenerateScreen> {
  String? _selectedCode;
  bool _hasLoadedOnce = false;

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

  void _onShow() {
    ref.read(barcodeGenerateRowsProvider.notifier).showFiltered();
    final rows = ref.read(barcodeGenerateRowsProvider);
    setState(() {
      _hasLoadedOnce = true;
      _selectedCode = rows.isNotEmpty ? rows.first.code : null;
    });
  }

  Future<void> _onPickMfgDate(BarcodeGenerateItem row) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: row.mfgDate.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      ref.read(barcodeGenerateRowsProvider.notifier).updateMfgDate(
            row.code,
            DateTime.utc(picked.year, picked.month, picked.day),
          );
    }
  }

  void _onGenerateBarcode() {
    final rows = ref.read(barcodeGenerateRowsProvider);
    if (rows.isEmpty) {
      _showMessage('Tap Show first to load items.');
      return;
    }

    final totalLabels = ref.read(barcodeGenerateTotalLabelsProvider);
    final selectedItems = ref.read(barcodeGenerateSelectedItemsCountProvider);
    if (totalLabels <= 0) {
      _showMessage('Increase Barcode Qty for at least one item.');
      return;
    }

    _showMessage(
      'Generated $totalLabels barcode label(s) for $selectedItems item(s).',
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

    final catalogAsync = ref.watch(barcodeGenerateCatalogProvider);
    final filter = ref.watch(barcodeGroupFilterProvider);
    final departments = ref.watch(barcodeDepartmentsProvider);
    final menus = ref.watch(barcodeMenusProvider);
    final rows = ref.watch(barcodeGenerateRowsProvider);
    final totalLabels = ref.watch(barcodeGenerateTotalLabelsProvider);

    return catalogAsync.when(
      loading: () => const LoadingState(message: 'Loading item catalog...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load items for barcode generation.',
        onRetry: () => ref.invalidate(barcodeGenerateCatalogProvider),
      ),
      data: (_) {
        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: _onShow,
            MasterShortcuts.save: _onGenerateBarcode,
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
                          _BarcodeGenerateTitleBar(onClosePressed: _onExit),
                          _GroupFilterBar(
                            selectedDepartment: filter.department,
                            selectedMenu: filter.menuName,
                            departments: departments,
                            menus: menus,
                            onDepartmentChanged: (value) => ref
                                .read(barcodeGroupFilterProvider.notifier)
                                .setDepartment(value),
                            onMenuChanged: (value) => ref
                                .read(barcodeGroupFilterProvider.notifier)
                                .setMenuName(value),
                          ),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSizes.spaceLg),
                              child: BarcodeGenerateTable(
                                rows: rows,
                                selectedCode: _selectedCode,
                                hasLoadedOnce: _hasLoadedOnce,
                                onSelect: (code) =>
                                    setState(() => _selectedCode = code),
                                onMfgDateTap: _onPickMfgDate,
                                onQtyChanged: (code, qty) => ref
                                    .read(barcodeGenerateRowsProvider.notifier)
                                    .updateQty(code, qty),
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
                                _ActionTileButton(
                                  key: const ValueKey('bcg_show_btn'),
                                  icon: Icons.visibility_rounded,
                                  label: 'Show',
                                  bgColor: posColors.addBg,
                                  fgColor: posColors.addIcon,
                                  textColor: posColors.cardContent,
                                  onTap: _onShow,
                                ),
                                _ActionTileButton(
                                  key: const ValueKey('bcg_generate_btn'),
                                  icon: Icons.view_week_rounded,
                                  label: 'Generate\nBarcode',
                                  bgColor: posColors.editBg,
                                  fgColor: posColors.editIcon,
                                  textColor: posColors.cardContent,
                                  onTap: _onGenerateBarcode,
                                ),
                                _ActionTileButton(
                                  key: const ValueKey('bcg_exit_btn'),
                                  icon: Icons.exit_to_app_rounded,
                                  label: 'Exit',
                                  bgColor: posColors.cancelBg,
                                  fgColor: posColors.cancelIcon,
                                  textColor: posColors.cardContent,
                                  onTap: _onExit,
                                ),
                                if (constraints.maxWidth >= 560 &&
                                    _hasLoadedOnce)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: AppSizes.spaceSm,
                                    ),
                                    child: Text(
                                      'Items: ${rows.length}  |  Labels: $totalLabels',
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

class _BarcodeGenerateTitleBar extends StatelessWidget {
  const _BarcodeGenerateTitleBar({required this.onClosePressed});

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
            Icons.view_week_rounded,
            size: 26,
            color: posColors.onHeader,
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Text(
              'Barcode Generate',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleLarge?.copyWith(
                color: posColors.onHeader,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Tooltip(
            message: 'Close (Esc)',
            child: Material(
              color: posColors.cancelIcon,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const ValueKey('bcg_close_btn'),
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

class _GroupFilterBar extends StatelessWidget {
  const _GroupFilterBar({
    required this.selectedDepartment,
    required this.selectedMenu,
    required this.departments,
    required this.menus,
    required this.onDepartmentChanged,
    required this.onMenuChanged,
  });

  final String selectedDepartment;
  final String selectedMenu;
  final List<String> departments;
  final List<String> menus;
  final ValueChanged<String> onDepartmentChanged;
  final ValueChanged<String> onMenuChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceLg,
        vertical: AppSizes.spaceMd,
      ),
      decoration: BoxDecoration(
        color: posColors.softBlueBar,
        border: Border(
          bottom: BorderSide(color: posColors.cardBorder),
        ),
      ),
      child: Wrap(
        spacing: AppSizes.spaceMd,
        runSpacing: AppSizes.spaceSm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Group',
            style: textTheme.titleSmall?.copyWith(
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
          _GroupDropdown(
            key: const ValueKey('bcg_department_dropdown'),
            value: departments.contains(selectedDepartment)
                ? selectedDepartment
                : kAllGroupOption,
            items: departments,
            allLabel: 'All Departments',
            onChanged: onDepartmentChanged,
          ),
          _GroupDropdown(
            key: const ValueKey('bcg_menu_dropdown'),
            value: menus.contains(selectedMenu) ? selectedMenu : kAllGroupOption,
            items: menus,
            allLabel: 'All Menus',
            onChanged: onMenuChanged,
          ),
        ],
      ),
    );
  }
}

class _GroupDropdown extends StatelessWidget {
  const _GroupDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.allLabel,
    required this.onChanged,
  });

  final String value;
  final List<String> items;
  final String allLabel;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: 220,
      height: AppSizes.masterFieldHeight,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: posColors.fieldBackground,
        borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
        border: Border.all(color: posColors.fieldBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          isDense: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: posColors.cardContent,
          ),
          dropdownColor: colorScheme.surface,
          style: textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          items: [
            for (final item in items)
              DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item == kAllGroupOption ? allLabel : item,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: (next) {
            if (next != null) onChanged(next);
          },
        ),
      ),
    );
  }
}

class _ActionTileButton extends StatelessWidget {
  const _ActionTileButton({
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
      constraints: const BoxConstraints(minWidth: 112, minHeight: 62),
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
              horizontal: AppSizes.spaceLg,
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
