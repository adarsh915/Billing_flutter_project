import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/item_help_dialog.dart';
import '../../core/widgets/loading_state.dart';
import '../../core/widgets/master/app_data_table.dart';
import '../../core/widgets/master/lookup_panel.dart';
import '../../data/models/account.dart';
import '../../data/models/customer_rate.dart';
import '../../data/models/pos_item.dart';
import 'providers/customer_rate_provider.dart';
import 'widgets/customer_rate_table.dart';
import 'widgets/party_lookup_dialog.dart';

/// Customer Rate Master screen matching the user's reference layout inside `PosShell` `ShellRoute`.
class CustomerRateScreen extends ConsumerStatefulWidget {
  const CustomerRateScreen({super.key});

  @override
  ConsumerState<CustomerRateScreen> createState() => _CustomerRateScreenState();
}

class _CustomerRateScreenState extends ConsumerState<CustomerRateScreen> {
  final TextEditingController _partyCodeController = TextEditingController();
  String? _selectedItemCode;
  bool _isLookupOpen = false;
  bool _lookupInitialized = false;

  static const List<AppDataColumn> _partyLookupColumns = [
    AppDataColumn(label: 'NAME', flex: 3),
    AppDataColumn(label: 'ID', width: 72),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _lookupInitialized) return;
      _lookupInitialized = true;
      if (MediaQuery.sizeOf(context).width >=
          AppSizes.masterLookupDockBreakpoint) {
        setState(() => _isLookupOpen = true);
      }
    });
  }

  @override
  void dispose() {
    _partyCodeController.dispose();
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

  Future<void> _selectParty(Account chosen) async {
    _partyCodeController.text = chosen.id;
    await ref.read(customerRateProvider.notifier).selectParty(chosen);
    if (!mounted) return;
    setState(() => _selectedItemCode = null);
  }

  Future<void> _openPartyLookup(List<Account> parties) async {
    if (MediaQuery.sizeOf(context).width >=
        AppSizes.masterLookupDockBreakpoint) {
      setState(() => _isLookupOpen = !_isLookupOpen);
      return;
    }

    final chosen = await PartyLookupDialog.show(
      context,
      parties: parties,
      initialSelectedId: _partyCodeController.text.trim().isEmpty
          ? null
          : _partyCodeController.text.trim(),
    );
    if (chosen == null || !mounted) return;
    await _selectParty(chosen);
  }

  Future<void> _onPartyCodeSubmitted(List<Account> parties, String raw) async {
    final query = raw.trim().toLowerCase();
    if (query.isEmpty) {
      await _openPartyLookup(parties);
      return;
    }

    for (final party in parties) {
      if (party.id.toLowerCase() == query ||
          party.name.toLowerCase().contains(query)) {
        _partyCodeController.text = party.id;
        await ref.read(customerRateProvider.notifier).selectParty(party);
        setState(() => _selectedItemCode = null);
        return;
      }
    }
    _showMessage('No party found for "$raw".');
  }

  Future<void> _openItemHelp(List<PosItem> items, String partyCode) async {
    if (partyCode.trim().isEmpty) {
      _showMessage('Press F2 and select a Party Code first.');
      return;
    }
    final chosen = await ItemHelpDialog.show(
      context,
      items: items,
      initialSelectedId: _selectedItemCode,
    );
    if (chosen == null || !mounted) return;
    ref.read(customerRateProvider.notifier).addItem(chosen);
    setState(() => _selectedItemCode = chosen.id);
    _showMessage('Added ${chosen.name}.');
  }

  Future<void> _editRate(CustomerRateLine line) async {
    final controller = TextEditingController(
      text: Money.toInputString(line.ratePaise),
    );
    String? error;

    final updatedPaise = await showDialog<int>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('Set Rate — ${line.name}'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Rate (Rs)',
              errorText: error,
            ),
            onSubmitted: (_) {
              final parsed = Money.parseRupeesToPaise(controller.text);
              if (parsed == null || parsed < 0) {
                setDialogState(() => error = 'Enter a valid amount');
                return;
              }
              Navigator.of(dialogContext).pop(parsed);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final parsed = Money.parseRupeesToPaise(controller.text);
                if (parsed == null || parsed < 0) {
                  setDialogState(() => error = 'Enter a valid amount');
                  return;
                }
                Navigator.of(dialogContext).pop(parsed);
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();

    if (updatedPaise != null && mounted) {
      ref
          .read(customerRateProvider.notifier)
          .updateRatePaise(line.itemCode, updatedPaise);
    }
  }

  void _onPrint() {
    final current = ref.read(customerRateProvider).value;
    if (current == null || current.partyCode.isEmpty) {
      _showMessage('Select a Party Code first.');
      return;
    }
    if (current.lines.isEmpty) {
      _showMessage('No rates to print for ${current.partyName}.');
      return;
    }
    final modeLabel = current.isPurchase ? 'Purchase' : 'Sale';
    _showMessage(
      'Sent ${current.lines.length} $modeLabel rate(s) for ${current.partyName} to printer.',
    );
  }

  Future<void> _onSave() async {
    final current = ref.read(customerRateProvider).value;
    if (current == null || current.partyCode.isEmpty) {
      _showMessage('Select a Party Code first.');
      return;
    }
    final saved = await ref.read(customerRateProvider.notifier).save();
    final modeLabel = saved.isPurchase ? 'Purchase' : 'Sale';
    _showMessage(
      'Saved ${saved.lines.length} $modeLabel rate(s) for ${saved.partyName}.',
    );
  }

  void _onExit() {
    if (_isLookupOpen &&
        MediaQuery.sizeOf(context).width <
            AppSizes.masterLookupDockBreakpoint) {
      setState(() => _isLookupOpen = false);
      return;
    }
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

    final sheetAsync = ref.watch(customerRateProvider);
    final parties = ref.watch(customerRatePartiesProvider).value ?? const [];
    final items = ref.watch(customerRateItemsProvider).value ?? const [];

    return sheetAsync.when(
      loading: () => const LoadingState(message: 'Loading customer rates...'),
      error: (_, _) => ErrorState(
        message: 'Unable to load customer rate data.',
        onRetry: () => ref.invalidate(customerRateProvider),
      ),
      data: (sheet) {
        final effectiveSelected = _selectedItemCode ??
            (sheet.lines.isNotEmpty ? sheet.lines.first.itemCode : null);

        return CallbackShortcuts(
          bindings: {
            MasterShortcuts.lookup: () => _openPartyLookup(parties),
            MasterShortcuts.save: _onSave,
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
                  final isDocked =
                      constraints.maxWidth >= AppSizes.masterLookupDockBreakpoint;

                  final mainCard = Container(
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
                        _TitleBar(onClosePressed: _onExit),
                        _TopFilterBar(
                          partyCodeController: _partyCodeController,
                          partyName: sheet.partyName,
                          isPurchase: sheet.isPurchase,
                          onLookupPressed: () => _openPartyLookup(parties),
                          onCodeSubmitted: (value) =>
                              _onPartyCodeSubmitted(parties, value),
                          onPurchaseChanged: (value) => ref
                              .read(customerRateProvider.notifier)
                              .setPurchase(value),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(AppSizes.spaceLg),
                            child: CustomerRateTable(
                              lines: sheet.lines,
                              selectedCode: effectiveSelected,
                              hasPartySelected: sheet.partyCode.isNotEmpty,
                              onSelect: (code) =>
                                  setState(() => _selectedItemCode = code),
                              onQuantityChanged: (code, qty) => ref
                                  .read(customerRateProvider.notifier)
                                  .updateQuantity(code, qty),
                              onEditRate: _editRate,
                              onRemoveLine: (code) {
                                ref
                                    .read(customerRateProvider.notifier)
                                    .removeLine(code);
                                if (_selectedItemCode == code) {
                                  setState(() => _selectedItemCode = null);
                                }
                              },
                              onAddItemPressed: () =>
                                  _openItemHelp(items, sheet.partyCode),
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
                                key: const ValueKey('crm_print_btn'),
                                icon: Icons.print_rounded,
                                label: 'Print',
                                bgColor: posColors.editBg,
                                fgColor: posColors.editIcon,
                                textColor: posColors.cardContent,
                                onTap: _onPrint,
                              ),
                              _ActionTileButton(
                                key: const ValueKey('crm_save_btn'),
                                icon: Icons.save_rounded,
                                label: 'Save [F12]',
                                bgColor: posColors.saveBg,
                                fgColor: posColors.saveIcon,
                                textColor: posColors.cardContent,
                                onTap: _onSave,
                              ),
                              _ActionTileButton(
                                key: const ValueKey('crm_exit_btn'),
                                icon: Icons.exit_to_app_rounded,
                                label: 'Exit [Esc]',
                                bgColor: posColors.cancelBg,
                                fgColor: posColors.cancelIcon,
                                textColor: posColors.cardContent,
                                onTap: _onExit,
                              ),
                              if (constraints.maxWidth >= 560)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    left: AppSizes.spaceSm,
                                  ),
                                  child: Text(
                                    'Items: ${sheet.lines.length}',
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
                  );

                  if (!isDocked || !_isLookupOpen) {
                    return Padding(
                      padding: EdgeInsets.all(outerPadding),
                      child: mainCard,
                    );
                  }

                  return Padding(
                    padding: EdgeInsets.all(outerPadding),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: mainCard),
                        const SizedBox(width: AppSizes.spaceLg),
                        SizedBox(
                          width: AppSizes.masterLookupWidth,
                          child: LookupPanel(
                            title: 'LOOK-UP',
                            columns: _partyLookupColumns,
                            rows: [
                              for (final party in parties)
                                AppDataRow(
                                  id: party.id,
                                  cells: [party.name, party.id],
                                ),
                            ],
                            selectedId: sheet.partyCode.isEmpty
                                ? null
                                : sheet.partyCode,
                            onSelect: (id) {
                              final match = parties.firstWhere(
                                (p) => p.id == id,
                                orElse: () => parties.first,
                              );
                              _selectParty(match);
                            },
                            onConfirm: (_) {},
                            onClose: () =>
                                setState(() => _isLookupOpen = false),
                          ),
                        ),
                      ],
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

class _TitleBar extends StatelessWidget {
  const _TitleBar({required this.onClosePressed});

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
            Icons.price_change_rounded,
            size: 26,
            color: posColors.onHeader,
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            child: Text(
              'Customer Rate Master',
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
                key: const ValueKey('crm_close_btn'),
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

class _TopFilterBar extends StatelessWidget {
  const _TopFilterBar({
    required this.partyCodeController,
    required this.partyName,
    required this.isPurchase,
    required this.onLookupPressed,
    required this.onCodeSubmitted,
    required this.onPurchaseChanged,
  });

  final TextEditingController partyCodeController;
  final String partyName;
  final bool isPurchase;
  final VoidCallback onLookupPressed;
  final ValueChanged<String> onCodeSubmitted;
  final ValueChanged<bool> onPurchaseChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceLg,
        vertical: AppSizes.spaceMd,
      ),
      decoration: BoxDecoration(
        color: posColors.softBlueBar,
        border: Border(bottom: BorderSide(color: posColors.cardBorder)),
      ),
      child: Wrap(
        spacing: AppSizes.spaceXl,
        runSpacing: AppSizes.spaceSm,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Wrap(
            spacing: AppSizes.spaceMd,
            runSpacing: AppSizes.spaceSm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'PARTY CODE :',
                style: textTheme.titleSmall?.copyWith(
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(
                width: 140,
                height: AppSizes.masterFieldHeight,
                child: TextField(
                  key: const ValueKey('crm_party_code_field'),
                  controller: partyCodeController,
                  onSubmitted: onCodeSubmitted,
                  textAlignVertical: TextAlignVertical.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: 'Code',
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
                      borderSide: BorderSide(color: posColors.fieldBorder),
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
                child: FilledButton(
                  key: const ValueKey('crm_f2_button'),
                  onPressed: onLookupPressed,
                  style: FilledButton.styleFrom(
                    backgroundColor: posColors.accent,
                    foregroundColor: posColors.onHeader,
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
              if (partyName.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceMd,
                    vertical: AppSizes.spaceSm,
                  ),
                  decoration: BoxDecoration(
                    color: posColors.fieldBackground,
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    border: Border.all(color: posColors.fieldBorder),
                  ),
                  child: Text(
                    partyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      color: posColors.cardContent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          InkWell(
            onTap: () => onPurchaseChanged(!isPurchase),
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.spaceSm,
                vertical: AppSizes.spaceXs,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Checkbox(
                    key: const ValueKey('crm_purchase_checkbox'),
                    value: isPurchase,
                    onChanged: (value) => onPurchaseChanged(value ?? false),
                    activeColor: posColors.accent,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                  ),
                  const SizedBox(width: AppSizes.spaceXs),
                  Text(
                    'Purchase',
                    style: textTheme.titleSmall?.copyWith(
                      color: posColors.cardContent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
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
      constraints: const BoxConstraints(minWidth: 118, minHeight: 58),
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
                Icon(icon, size: 22, color: fgColor),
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
