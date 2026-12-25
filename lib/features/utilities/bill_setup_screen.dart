import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../core/shortcuts/master_shortcuts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_sizes.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/error_state.dart';
import '../../core/widgets/loading_state.dart';
import '../../data/models/bill_setup.dart';
import 'providers/bill_setup_provider.dart';
import 'widgets/bill_setup_company_column.dart';
import 'widgets/bill_setup_controls.dart';
import 'widgets/bill_setup_rules_columns.dart';

/// Bill Setup screen under Utilities, hosted inside `PosShell`.
class BillSetupScreen extends ConsumerStatefulWidget {
  const BillSetupScreen({super.key});

  @override
  ConsumerState<BillSetupScreen> createState() => _BillSetupScreenState();
}

class _BillSetupScreenState extends ConsumerState<BillSetupScreen> {
  final _headingCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _gstnCtrl = TextEditingController();
  final _footer1Ctrl = TextEditingController();
  final _footer2Ctrl = TextEditingController();
  final _orderFooterCtrl = TextEditingController();
  final _startBillCtrl = TextEditingController();
  final _startSaleOrderCtrl = TextEditingController();
  final _startItemCtrl = TextEditingController();
  final _bgImageCtrl = TextEditingController();
  final _pointUnitsCtrl = TextEditingController();
  final _pointAmountCtrl = TextEditingController();
  final _happyStartCtrl = TextEditingController();
  final _happyEndCtrl = TextEditingController();
  final _cessCtrl = TextEditingController();
  final _sChargeCtrl = TextEditingController();
  final _sTaxCtrl = TextEditingController();
  final _billPrefixCtrl = TextEditingController();
  final _defaultQtyCtrl = TextEditingController();
  final _smartCardCostCtrl = TextEditingController();
  final _placeOfSupplyCtrl = TextEditingController();

  BillSetup? _draft;
  BillSetup? _loadedSnapshot;
  bool _dirty = false;
  bool _saving = false;
  bool _syncing = false;

  late final List<TextEditingController> _formControllers = [
    _headingCtrl,
    _titleCtrl,
    _addressCtrl,
    _stateCtrl,
    _gstnCtrl,
    _footer1Ctrl,
    _footer2Ctrl,
    _orderFooterCtrl,
    _startBillCtrl,
    _startSaleOrderCtrl,
    _startItemCtrl,
    _bgImageCtrl,
    _pointUnitsCtrl,
    _pointAmountCtrl,
    _happyStartCtrl,
    _happyEndCtrl,
    _cessCtrl,
    _sChargeCtrl,
    _sTaxCtrl,
    _billPrefixCtrl,
    _defaultQtyCtrl,
    _smartCardCostCtrl,
    _placeOfSupplyCtrl,
  ];

  @override
  void initState() {
    super.initState();
    for (final ctrl in _formControllers) {
      ctrl.addListener(_onFormFieldEdited);
    }
  }

  @override
  void dispose() {
    for (final ctrl in _formControllers) {
      ctrl.dispose();
    }
    super.dispose();
  }

  void _onFormFieldEdited() {
    if (_syncing || _dirty || !mounted) return;
    setState(() => _dirty = true);
  }

  void _syncControllersFrom(BillSetup setup) {
    _syncing = true;
    _headingCtrl.text = setup.heading1;
    _titleCtrl.text = setup.title;
    _addressCtrl.text = setup.address;
    _stateCtrl.text = setup.state;
    _gstnCtrl.text = setup.gstnAndPan;
    _footer1Ctrl.text = setup.footer1;
    _footer2Ctrl.text = setup.footer2;
    _orderFooterCtrl.text = setup.orderFooter;
    _startBillCtrl.text = '${setup.startBillNo}';
    _startSaleOrderCtrl.text = '${setup.startSaleOrderNo}';
    _startItemCtrl.text = '${setup.startItemNo}';
    _bgImageCtrl.text = setup.backgroundImagePath;
    _pointUnitsCtrl.text = '${setup.pointValueUnits}';
    _pointAmountCtrl.text = Money.toInputString(setup.pointValueAmountPaise);
    _happyStartCtrl.text = '${setup.happyHourStart}';
    _happyEndCtrl.text = '${setup.happyHourEnd}';
    _cessCtrl.text = '${setup.cessPercent}';
    _sChargeCtrl.text = '${setup.serviceChargePercent}';
    _sTaxCtrl.text = '${setup.serviceTaxPercent}';
    _billPrefixCtrl.text = setup.billPrefix;
    _defaultQtyCtrl.text = '${setup.defaultBillQty}';
    _smartCardCostCtrl.text = Money.toInputString(setup.smartCardCostPaise);
    _placeOfSupplyCtrl.text = setup.placeOfSupply;
    _draft = setup;
    _loadedSnapshot = setup;
    _dirty = false;
    _syncing = false;
  }

  int _parseInt(TextEditingController ctrl, int fallback) =>
      int.tryParse(ctrl.text.trim()) ?? fallback;

  BillSetup _collectDraft(BillSetup base) {
    final pointPaise = Money.parseRupeesToPaise(_pointAmountCtrl.text) ??
        base.pointValueAmountPaise;
    final cardPaise = Money.parseRupeesToPaise(_smartCardCostCtrl.text) ??
        base.smartCardCostPaise;

    return base.copyWith(
      heading1: _headingCtrl.text.trim(),
      title: _titleCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      gstnAndPan: _gstnCtrl.text.trim(),
      footer1: _footer1Ctrl.text.trim(),
      footer2: _footer2Ctrl.text.trim(),
      orderFooter: _orderFooterCtrl.text.trim(),
      startBillNo: _parseInt(_startBillCtrl, base.startBillNo),
      startSaleOrderNo: _parseInt(_startSaleOrderCtrl, base.startSaleOrderNo),
      startItemNo: _parseInt(_startItemCtrl, base.startItemNo),
      backgroundImagePath: _bgImageCtrl.text.trim(),
      pointValueUnits: _parseInt(_pointUnitsCtrl, base.pointValueUnits),
      pointValueAmountPaise: pointPaise,
      happyHourStart: _parseInt(_happyStartCtrl, base.happyHourStart),
      happyHourEnd: _parseInt(_happyEndCtrl, base.happyHourEnd),
      cessPercent: _parseInt(_cessCtrl, base.cessPercent),
      serviceChargePercent: _parseInt(_sChargeCtrl, base.serviceChargePercent),
      serviceTaxPercent: _parseInt(_sTaxCtrl, base.serviceTaxPercent),
      billPrefix: _billPrefixCtrl.text.trim(),
      defaultBillQty: _parseInt(_defaultQtyCtrl, base.defaultBillQty),
      smartCardCostPaise: cardPaise,
      placeOfSupply: _placeOfSupplyCtrl.text.trim(),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _onSave() async {
    final current = _draft;
    if (current == null || _saving) return;

    final updated = _collectDraft(current);
    setState(() => _saving = true);
    try {
      final saved = await ref.read(billSetupProvider.notifier).save(updated);
      if (!mounted) return;
      setState(() {
        _syncControllersFrom(saved);
        _saving = false;
      });
      _showMessage('Bill setup saved for ${saved.companyName}.');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _showMessage('Failed to save bill setup.');
    }
  }

  Future<void> _onExit() async {
    if (_dirty) {
      final discard = await ConfirmDialog.show(
        context,
        title: 'Discard Unsaved Changes?',
        message: 'You have unsaved changes in Bill Setup. Exit without saving?',
        confirmLabel: 'Discard',
        destructive: true,
      );
      if (!discard || !mounted) return;
    }
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    }
  }

  Future<void> _pickBackgroundPreset() async {
    final presets = await ref.read(billSetupBackgroundPresetsProvider.future);
    if (!mounted) return;
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Background Image'),
        content: SizedBox(
          width: 340,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: presets.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final path = presets[index];
              return ListTile(
                title: Text(path.isEmpty ? 'None (Default Plain)' : path),
                onTap: () => Navigator.of(context).pop(path),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
    if (picked != null && mounted) {
      setState(() {
        _bgImageCtrl.text = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _openMorePrintSettings(BillSetup activeSetup) async {
    final updated = await showDialog<BillSetup>(
      context: context,
      builder: (context) => _ExtraPrintSettingsDialog(initial: activeSetup),
    );
    if (updated != null && mounted) {
      setState(() {
        _draft = updated;
        _dirty = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final setupAsync = ref.watch(billSetupProvider);
    final companies =
        ref.watch(billSetupCompaniesProvider).value ?? const <String>[];
    final languageFonts =
        ref.watch(billSetupLanguageFontsProvider).value ?? const <String>[];

    ref.listen<AsyncValue<BillSetup>>(billSetupProvider, (_, next) {
      final value = next.value;
      if (value != null &&
          (_loadedSnapshot == null ||
              _loadedSnapshot!.companyName != value.companyName)) {
        setState(() => _syncControllersFrom(value));
      }
    });

    final initialValue = setupAsync.value;
    if (_draft == null && initialValue != null) {
      _syncControllersFrom(initialValue);
    }

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.save: _onSave,
        MasterShortcuts.exit: _onExit,
      },
      child: Focus(
        autofocus: true,
        child: ColoredBox(
          color: posColors.pageBackground,
          child: setupAsync.when(
            loading: () =>
                const LoadingState(message: 'Loading Bill Setup...'),
            error: (_, _) => ErrorState(
              message: 'Unable to load Bill Setup configuration.',
              onRetry: () => ref.invalidate(billSetupProvider),
            ),
            data: (loaded) {
              final activeSetup = _draft ?? loaded;

              return LayoutBuilder(
                builder: (context, constraints) {
                  final metrics = BillSetupMetrics.forHeight(constraints.maxHeight);

                  final col1 = BillSetupCompanyColumn(
                    metrics: metrics,
                    setup: activeSetup,
                    companies: companies,
                    languageFonts: languageFonts,
                    headingCtrl: _headingCtrl,
                    titleCtrl: _titleCtrl,
                    addressCtrl: _addressCtrl,
                    stateCtrl: _stateCtrl,
                    gstnCtrl: _gstnCtrl,
                    footer1Ctrl: _footer1Ctrl,
                    footer2Ctrl: _footer2Ctrl,
                    orderFooterCtrl: _orderFooterCtrl,
                    startBillCtrl: _startBillCtrl,
                    startSaleOrderCtrl: _startSaleOrderCtrl,
                    startItemCtrl: _startItemCtrl,
                    bgImageCtrl: _bgImageCtrl,
                    onCompanyChanged: (name) {
                      _loadedSnapshot = null;
                      _draft = null;
                      ref
                          .read(selectedBillSetupCompanyProvider.notifier)
                          .select(name);
                    },
                    onPickBackgroundPreset: _pickBackgroundPreset,
                    onSetupChanged: (updated) => setState(() {
                      _draft = updated;
                      _dirty = true;
                    }),
                  );

                  final col2 = BillSetupRulesColumn(
                    metrics: metrics,
                    setup: activeSetup,
                    pointUnitsCtrl: _pointUnitsCtrl,
                    pointAmountCtrl: _pointAmountCtrl,
                    happyStartCtrl: _happyStartCtrl,
                    happyEndCtrl: _happyEndCtrl,
                    cessCtrl: _cessCtrl,
                    sChargeCtrl: _sChargeCtrl,
                    sTaxCtrl: _sTaxCtrl,
                    onSetupChanged: (updated) => setState(() {
                      _draft = updated;
                      _dirty = true;
                    }),
                  );

                  final col3 = Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BillSetupPrefixColumn(
                        metrics: metrics,
                        setup: activeSetup,
                        billPrefixCtrl: _billPrefixCtrl,
                        defaultQtyCtrl: _defaultQtyCtrl,
                        smartCardCostCtrl: _smartCardCostCtrl,
                        placeOfSupplyCtrl: _placeOfSupplyCtrl,
                        onSetupChanged: (updated) => setState(() {
                          _draft = updated;
                          _dirty = true;
                        }),
                      ),
                      const SizedBox(height: AppSizes.spaceLg),
                      _BillSetupActionsBlock(
                        dirty: _dirty,
                        saving: _saving,
                        onSave: _onSave,
                        onExit: _onExit,
                        onOpenMore: () => _openMorePrintSettings(activeSetup),
                      ),
                    ],
                  );

                  if (constraints.maxWidth >= 1180) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 0,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceMd,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusCard),
                          border: Border.all(color: posColors.cardBorder),
                          boxShadow: [
                            BoxShadow(
                              color: posColors.cardShadow,
                              blurRadius: AppSizes.cardShadowBlur,
                              offset: const Offset(0, AppSizes.cardShadowOffsetY),
                            ),
                          ],
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 42, child: col1),
                              VerticalDivider(
                                width: AppSizes.spaceLg,
                                thickness: 1,
                                color: posColors.cardBorder,
                              ),
                              Expanded(flex: 32, child: col2),
                              VerticalDivider(
                                width: AppSizes.spaceLg,
                                thickness: 1,
                                color: posColors.cardBorder,
                              ),
                              Expanded(flex: 26, child: col3),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  if (constraints.maxWidth >= 780) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSizes.spaceMd),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: col1),
                          const SizedBox(width: AppSizes.spaceMd),
                          Expanded(
                            child: Column(
                              children: [
                                col2,
                                const SizedBox(height: AppSizes.spaceMd),
                                col3,
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSizes.spaceMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        col1,
                        const SizedBox(height: AppSizes.spaceMd),
                        col2,
                        const SizedBox(height: AppSizes.spaceMd),
                        col3,
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BillSetupActionsBlock extends StatelessWidget {
  const _BillSetupActionsBlock({
    required this.dirty,
    required this.saving,
    required this.onSave,
    required this.onExit,
    required this.onOpenMore,
  });

  final bool dirty;
  final bool saving;
  final VoidCallback onSave;
  final VoidCallback onExit;
  final VoidCallback onOpenMore;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: _BillSetupBigButton(
                icon: Icons.save_rounded,
                label: saving ? 'Saving...' : 'Save',
                shortcut: 'F12',
                backgroundColor: posColors.editBg,
                foregroundColor: posColors.editIcon,
                onPressed: saving ? null : onSave,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: _BillSetupBigButton(
                icon: Icons.cancel_rounded,
                label: 'Exit',
                shortcut: 'ESC',
                backgroundColor: posColors.cancelBg,
                foregroundColor: posColors.cancelIcon,
                onPressed: onExit,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceMd),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.spaceMd,
            vertical: AppSizes.spaceSm,
          ),
          decoration: BoxDecoration(
            color: dirty ? posColors.deleteBg : posColors.addBg,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(
              color: dirty ? posColors.deleteIcon : posColors.addIcon,
            ),
          ),
          child: Row(
            children: [
              Icon(
                dirty
                    ? Icons.edit_note_rounded
                    : Icons.check_circle_outline_rounded,
                size: 16,
                color: dirty ? posColors.deleteIcon : posColors.addIcon,
              ),
              const SizedBox(width: AppSizes.spaceXs),
              Text(
                dirty ? 'Unsaved Changes' : 'Saved',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12.5,
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.spaceSm),
        OutlinedButton.icon(
          onPressed: onOpenMore,
          icon: Icon(Icons.tune_rounded, size: 17, color: posColors.accent),
          label: Text(
            'More Print & Numbering (7)',
            style: textTheme.bodySmall?.copyWith(
              fontSize: 12.5,
              color: posColors.cardContent,
              fontWeight: FontWeight.w700,
            ),
          ),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 40),
            side: BorderSide(color: posColors.fieldBorder),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
          ),
        ),
      ],
    );
  }
}

class _BillSetupBigButton extends StatelessWidget {
  const _BillSetupBigButton({
    required this.icon,
    required this.label,
    required this.shortcut,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final String shortcut;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(AppSizes.radiusCard);

    return SizedBox(
      height: 88,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: foregroundColor.withValues(alpha: 0.35)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          borderRadius: radius,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: foregroundColor),
              const SizedBox(height: AppSizes.spaceXs),
              Text(
                label,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13.5,
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '[$shortcut]',
                style: textTheme.bodySmall?.copyWith(
                  fontSize: 12,
                  color: posColors.cardContent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExtraPrintSettingsDialog extends StatefulWidget {
  const _ExtraPrintSettingsDialog({required this.initial});

  final BillSetup initial;

  @override
  State<_ExtraPrintSettingsDialog> createState() =>
      _ExtraPrintSettingsDialogState();
}

class _ExtraPrintSettingsDialogState extends State<_ExtraPrintSettingsDialog> {
  late BillSetup _state;
  late final TextEditingController _stockIssueCtrl;
  late final TextEditingController _numBillsCtrl;
  late final TextEditingController _numKotsCtrl;

  static final _digitsOnly = [FilteringTextInputFormatter.digitsOnly];

  @override
  void initState() {
    super.initState();
    _state = widget.initial;
    _stockIssueCtrl =
        TextEditingController(text: '${_state.startStockIssueNo}');
    _numBillsCtrl = TextEditingController(text: '${_state.numberOfBills}');
    _numKotsCtrl = TextEditingController(text: '${_state.numberOfKots}');
  }

  @override
  void dispose() {
    _stockIssueCtrl.dispose();
    _numBillsCtrl.dispose();
    _numKotsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('More Print & Numbering Settings'),
      content: SizedBox(
        width: 380,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BillSetupYesNoRow(
              icon: Icons.qr_code_scanner_rounded,
              label: 'PLU Activate :',
              value: _state.pluActivate,
              onChanged: (v) =>
                  setState(() => _state = _state.copyWith(pluActivate: v)),
            ),
            BillSetupNumberRow(
              icon: Icons.inventory_2_outlined,
              label: 'Start Stock Issue No :',
              controller: _stockIssueCtrl,
              inputFormatters: _digitsOnly,
            ),
            BillSetupNumberRow(
              icon: Icons.receipt_outlined,
              label: 'Number Of Bills :',
              controller: _numBillsCtrl,
              inputFormatters: _digitsOnly,
            ),
            BillSetupNumberRow(
              icon: Icons.restaurant_menu_rounded,
              label: 'Number Of KOT :',
              controller: _numKotsCtrl,
              inputFormatters: _digitsOnly,
            ),
            BillSetupYesNoRow(
              icon: Icons.print_rounded,
              label: 'Bill Print Y/N :',
              value: _state.billPrintEnabled,
              onChanged: (v) => setState(
                () => _state = _state.copyWith(billPrintEnabled: v),
              ),
            ),
            BillSetupYesNoRow(
              icon: Icons.list_alt_rounded,
              label: 'Print Item In Coupon :',
              value: _state.printItemInCoupon,
              onChanged: (v) => setState(
                () => _state = _state.copyWith(printItemInCoupon: v),
              ),
            ),
            BillSetupYesNoRow(
              icon: Icons.table_view_outlined,
              label: 'Print Excel :',
              value: _state.printExcel,
              onChanged: (v) =>
                  setState(() => _state = _state.copyWith(printExcel: v)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.of(context).pop(
              _state.copyWith(
                startStockIssueNo: int.tryParse(_stockIssueCtrl.text) ??
                    _state.startStockIssueNo,
                numberOfBills:
                    int.tryParse(_numBillsCtrl.text) ?? _state.numberOfBills,
                numberOfKots:
                    int.tryParse(_numKotsCtrl.text) ?? _state.numberOfKots,
              ),
            );
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
