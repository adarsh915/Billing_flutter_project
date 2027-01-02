import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/item_help_dialog.dart';
import '../../core/widgets/item_touch_lookup_dialog.dart';
import '../../core/widgets/loading_state.dart';
import '../../data/models/pos_item.dart';
import 'providers/combo_provider.dart';
import 'widgets/combo_table.dart';

/// Combo Item screen reusing the shared `ItemHelpDialog` inside `PosShell` `ShellRoute`.
class ComboScreen extends ConsumerStatefulWidget {
  const ComboScreen({super.key});

  @override
  ConsumerState<ComboScreen> createState() => _ComboScreenState();
}

class _ComboScreenState extends ConsumerState<ComboScreen> {
  final TextEditingController _itemCodeController = TextEditingController();
  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void dispose() {
    _itemCodeController.dispose();
    super.dispose();
  }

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

  Future<void> _openTouchAddItem(List<PosItem> catalog) async {
    final chosen = await ItemTouchLookupDialog.show(
      context,
      items: catalog,
      initialSelectedId: _itemCodeController.text.trim().isEmpty
          ? null
          : _itemCodeController.text.trim(),
      onPrint: (item) => _showMessage(
        'Queued item details print for ${item.name} (${item.id}).',
      ),
    );
    if (chosen == null || !mounted) return;
    _itemCodeController.text = chosen.id;
    ref.read(comboDraftProvider.notifier).addItem(chosen);
    _showMessage('Added ${chosen.name} to combo.');
  }

  Future<void> _openItemHelp(List<PosItem> catalog) async {
    final chosen = await ItemHelpDialog.show(
      context,
      items: catalog,
      initialSelectedId: _itemCodeController.text.trim().isEmpty
          ? null
          : _itemCodeController.text.trim(),
    );
    if (chosen == null || !mounted) return;
    _itemCodeController.text = chosen.id;
    ref.read(comboDraftProvider.notifier).addItem(chosen);
    _showMessage('Added ${chosen.name} to combo.');
  }

  void _onCodeSubmitted(List<PosItem> catalog, String raw) {
    final query = raw.trim().toLowerCase();
    if (query.isEmpty) {
      _openItemHelp(catalog);
      return;
    }

    for (final item in catalog) {
      if (item.id.toLowerCase() == query ||
          item.name.toLowerCase().contains(query)) {
        _itemCodeController.text = item.id;
        ref.read(comboDraftProvider.notifier).addItem(item);
        _showMessage('Added ${item.name} to combo.');
        return;
      }
    }
    _showMessage('No item found for "$raw".');
  }

  Future<void> _pickValidTill(DateTime current) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current.toLocal(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      ref.read(comboDraftProvider.notifier).setValidTill(
            DateTime.utc(picked.year, picked.month, picked.day),
          );
    }
  }

  Future<void> _onSave() async {
    await ref.read(comboDraftProvider.notifier).saveDraft();
    _showMessage('Combo item saved.');
  }

  void _onPrint() {
    final total = ref.read(comboTotalPaiseProvider);
    _showMessage('Combo summary sent to printer (${Money.format(total)}).');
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

    final draftAsync = ref.watch(comboDraftProvider);
    final catalog = ref.watch(comboItemCatalogProvider).value ?? const [];
    final totalPaise = ref.watch(comboTotalPaiseProvider);

    return draftAsync.when(
      loading: () => const LoadingState(message: 'Loading combo items...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load combo item data.',
        onRetry: () => ref.invalidate(comboDraftProvider),
      ),
      data: (draft) {
        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () => _openItemHelp(catalog),
            MasterShortcuts.save: _onSave,
            MasterShortcuts.exit: _onExit,
          },
          child: Focus(
            autofocus: true,
            child: ColoredBox(
              color: posColors.pageBackground,
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.spaceLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Top bar: ITEM CODE + F2 + Valid Till
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceLg,
                        vertical: AppSizes.spaceMd,
                      ),
                      decoration: BoxDecoration(
                        color: posColors.softBlueBar,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusCard),
                        border: Border.all(color: posColors.cardBorder),
                      ),
                      child: Wrap(
                        spacing: AppSizes.spaceLg,
                        runSpacing: AppSizes.spaceMd,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Wrap(
                            spacing: AppSizes.spaceMd,
                            runSpacing: AppSizes.spaceSm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'ITEM CODE',
                                style: textTheme.titleSmall?.copyWith(
                                  color: posColors.cardContent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(
                                width: 156,
                                height: AppSizes.masterFieldHeight,
                                child: TextField(
                                  controller: _itemCodeController,
                                  onSubmitted: (val) =>
                                      _onCodeSubmitted(catalog, val),
                                  textAlignVertical: TextAlignVertical.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  decoration: InputDecoration(
                                    isDense: true,
                                    hintText: 'Code or name',
                                    filled: true,
                                    fillColor: posColors.fieldBackground,
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.spaceMd,
                                      vertical: 10,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.masterFieldRadius,
                                      ),
                                      borderSide: BorderSide(
                                        color: posColors.fieldBorder,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.masterFieldRadius,
                                      ),
                                      borderSide: BorderSide(
                                        color: posColors.accent,
                                        width: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: AppSizes.masterFieldHeight,
                                child: OutlinedButton(
                                  key: const ValueKey('combo_f2_button'),
                                  onPressed: () => _openItemHelp(catalog),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: posColors.accent,
                                    foregroundColor: posColors.onHeader,
                                    side: BorderSide(color: posColors.accent),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.spaceLg,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.masterFieldRadius,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    'F2',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: posColors.onHeader,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Valid Till',
                                style: textTheme.titleSmall?.copyWith(
                                  color: posColors.cardContent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(width: AppSizes.spaceMd),
                              SizedBox(
                                height: AppSizes.masterFieldHeight,
                                child: Material(
                                  color: posColors.fieldBackground,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppSizes.masterFieldRadius,
                                    ),
                                    side: BorderSide(
                                      color: posColors.fieldBorder,
                                    ),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () =>
                                        _pickValidTill(draft.validTill),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSizes.spaceLg,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            _dateFormat.format(
                                              draft.validTill.toLocal(),
                                            ),
                                            style: textTheme.bodyMedium
                                                ?.copyWith(
                                              color: colorScheme.onSurface,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: AppSizes.spaceMd,
                                          ),
                                          Icon(
                                            Icons.calendar_month_outlined,
                                            size: 18,
                                            color: posColors.accent,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceLg),
                    // Center zebra-striped combo items table
                    Expanded(
                      child: ComboTable(
                        lines: draft.lines,
                        onQtyChanged: (code, qty) => ref
                            .read(comboDraftProvider.notifier)
                            .updateQty(code, qty),
                        onRemoveLine: (code) => ref
                            .read(comboDraftProvider.notifier)
                            .removeLine(code),
                      ),
                    ),
                    const SizedBox(height: AppSizes.spaceLg),
                    // Bottom bar: Save, Print, Exit [Esc], and AMOUNT display
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceLg,
                        vertical: AppSizes.spaceMd,
                      ),
                      decoration: BoxDecoration(
                        color: posColors.softBlueBar,
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusCard),
                        border: Border.all(color: posColors.cardBorder),
                      ),
                      child: Wrap(
                        spacing: AppSizes.spaceLg,
                        runSpacing: AppSizes.spaceMd,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Wrap(
                            spacing: AppSizes.spaceMd,
                            runSpacing: AppSizes.spaceSm,
                            children: [
                              _BottomActionTile(
                                key: const ValueKey('combo_add_btn'),
                                icon: Icons.add_circle_rounded,
                                label: 'Add',
                                bgColor: posColors.addBg,
                                fgColor: posColors.addIcon,
                                onTap: () => _openTouchAddItem(catalog),
                              ),
                              _BottomActionTile(
                                icon: Icons.save_rounded,
                                label: 'Save',
                                bgColor: posColors.saveBg,
                                fgColor: posColors.saveIcon,
                                onTap: _onSave,
                              ),
                              _BottomActionTile(
                                icon: Icons.print_rounded,
                                label: 'Print',
                                bgColor: posColors.editBg,
                                fgColor: posColors.editIcon,
                                onTap: _onPrint,
                              ),
                              _BottomActionTile(
                                icon: Icons.exit_to_app_rounded,
                                label: 'Exit [Esc]',
                                bgColor: posColors.exitBg,
                                fgColor: posColors.exitContent,
                                onTap: _onExit,
                              ),
                            ],
                          ),
                          Container(
                            constraints: const BoxConstraints(minWidth: 260),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.spaceXl,
                              vertical: AppSizes.spaceMd,
                            ),
                            decoration: BoxDecoration(
                              color: posColors.cardBackground,
                              borderRadius:
                                  BorderRadius.circular(AppSizes.radiusCard),
                              border: Border.all(color: posColors.fieldBorder),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'AMOUNT',
                                  style: textTheme.titleSmall?.copyWith(
                                    color: posColors.cardContent,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                const SizedBox(width: AppSizes.spaceXl),
                                Text(
                                  Money.format(totalPaise),
                                  key: const ValueKey('combo_total_amount'),
                                  style: textTheme.titleLarge?.copyWith(
                                    color: posColors.accent,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _BottomActionTile extends StatelessWidget {
  const _BottomActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.fgColor,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color bgColor;
  final Color fgColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppSizes.radiusCard);
    final posColors = context.posColors;

    return SizedBox(
      height: 52,
      child: Material(
        color: bgColor,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: fgColor.withValues(alpha: 0.3)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: borderRadius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceLg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: fgColor),
                const SizedBox(width: AppSizes.spaceSm),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: posColors.cardContent,
                        fontWeight: FontWeight.w700,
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
