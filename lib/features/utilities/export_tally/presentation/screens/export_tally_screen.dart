import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/shortcuts/master_shortcuts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../core/widgets/master/lookup_panel.dart';
import '../../../../../data/dummy/export_tally_dummy.dart';
import '../../../../../data/models/export_tally.dart';
import '../../../widgets/utility_action_card.dart';
import '../../../widgets/utility_date_box.dart';
import '../../../widgets/utility_popup_box.dart';
import '../providers/export_tally_provider.dart';
import '../widgets/export_tally_widgets.dart';

/// Export to Tally screen under Utilities (`/utilities/export-tally`).
class ExportTallyScreen extends ConsumerStatefulWidget {
  const ExportTallyScreen({super.key});

  @override
  ConsumerState<ExportTallyScreen> createState() => _ExportTallyScreenState();
}

class _ExportTallyScreenState extends ConsumerState<ExportTallyScreen> {
  final _customerCtrl = TextEditingController();

  DateTime _fromDateUtc = ExportTallyDummy.defaultFromDateUtc;
  DateTime _toDateUtc = ExportTallyDummy.defaultToDateUtc;
  TallyPaymodeFilter _paymode = TallyPaymodeFilter.all;
  TallyVoucherCategory _category = TallyVoucherCategory.sales;
  bool _itemWiseSingleEntry = false;
  bool _taxWise = false;
  String _selectedCustomerLabel = 'All Customers';
  String? _selectedRowId;

  @override
  void dispose() {
    _customerCtrl.dispose();
    super.dispose();
  }

  TallyExportRequest _buildRequest(TallyExportTarget target) {
    return TallyExportRequest(
      fromDateUtc: _fromDateUtc,
      toDateUtc: _toDateUtc,
      paymode: _paymode,
      category: _category,
      itemWiseSingleEntry: _itemWiseSingleEntry,
      taxWise: _taxWise,
      customerCode: _customerCtrl.text.trim(),
      target: target,
    );
  }

  Future<void> _lookupCustomer() async {
    final customers = await ref.read(exportTallyCustomersProvider.future);
    if (!mounted) return;
    String selectedId = customers
            .where((c) =>
                c.code.toUpperCase() ==
                _customerCtrl.text.trim().toUpperCase())
            .firstOrNull
            ?.id ??
        customers.first.id;

    final chosenId = await showDialog<String>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: SizedBox(
          width: 540,
          height: 360,
          child: StatefulBuilder(
            builder: (context, setDialogState) => LookupPanel(
              title: 'LOOK-UP CUSTOMER',
              selectedId: selectedId,
              autofocus: true,
              columns: const [
                AppDataColumn(label: 'Code', width: 92),
                AppDataColumn(label: 'Customer Name', flex: 2),
                AppDataColumn(label: 'GSTIN', flex: 1),
              ],
              rows: [
                for (final c in customers)
                  AppDataRow(
                    id: c.id,
                    cells: [
                      c.code.isEmpty ? 'ALL' : c.code,
                      c.name,
                      c.gstin,
                    ],
                  ),
              ],
              onSelect: (id) => setDialogState(() => selectedId = id),
              onConfirm: (id) => Navigator.of(context).pop(id),
              onClose: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      ),
    );

    if (chosenId != null && mounted) {
      final customer = customers.where((c) => c.id == chosenId).firstOrNull;
      if (customer != null) {
        setState(() {
          _customerCtrl.text = customer.code;
          _selectedCustomerLabel = customer.name;
        });
      }
    }
  }

  Future<void> _generate(TallyExportTarget target) async {
    setState(() => _selectedRowId = null);
    try {
      await ref
          .read(exportTallyNotifierProvider.notifier)
          .generate(_buildRequest(target));
    } catch (_) {
      // ErrorState renders cleanly inside the preview pane.
    }
  }

  Future<void> _copyPayload(TallyExportResult result) async {
    await Clipboard.setData(ClipboardData(text: result.payloadText));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Copied ${result.target.label} output to clipboard.'),
        ),
      );
  }

  void _onExit() {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final exportAsync = ref.watch(exportTallyNotifierProvider);

    final leftConfig = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSizes.spaceSm,
          runSpacing: AppSizes.spaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            UtilityDateBox(
              label: 'From :',
              valueUtc: _fromDateUtc,
              onChanged: (d) => setState(() {
                _fromDateUtc = d;
                if (d.isAfter(_toDateUtc)) _toDateUtc = d;
              }),
            ),
            UtilityDateBox(
              label: 'TO :',
              valueUtc: _toDateUtc,
              onChanged: (d) => setState(() {
                _toDateUtc = d;
                if (d.isBefore(_fromDateUtc)) _fromDateUtc = d;
              }),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Paymode :',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: posColors.cardContent,
                  ),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                UtilityPopupBox<TallyPaymodeFilter>(
                  value: _paymode,
                  items: TallyPaymodeFilter.values,
                  closedLabel: _paymode.label,
                  itemLabelBuilder: (p) => p.label,
                  width: 108,
                  height: 32,
                  fontSize: 13,
                  onSelected: (p) => setState(() => _paymode = p),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceSm),
        ExportTallyOptionsCard(
          category: _category,
          itemWiseSingleEntry: _itemWiseSingleEntry,
          taxWise: _taxWise,
          customerCtrl: _customerCtrl,
          selectedCustomerLabel: _selectedCustomerLabel,
          onCategoryChanged: (c) => setState(() => _category = c),
          onItemWiseChanged: (v) => setState(() => _itemWiseSingleEntry = v),
          onTaxWiseChanged: (v) => setState(() => _taxWise = v),
          onLookupCustomer: _lookupCustomer,
        ),
        const SizedBox(height: AppSizes.spaceMd),
        Row(
          children: [
            Expanded(
              child: UtilityActionCard(
                height: 88,
                iconSize: 24,
                icon: Icons.hub_outlined,
                label: 'Generate for bridge',
                shortcut: 'F5',
                backgroundColor: posColors.editBg,
                foregroundColor: posColors.editIcon,
                onPressed: exportAsync.isLoading
                    ? null
                    : () => _generate(TallyExportTarget.bridge),
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Expanded(
              child: UtilityActionCard(
                height: 88,
                iconSize: 24,
                icon: Icons.download_rounded,
                label: 'Generate for Tally',
                shortcut: 'F12',
                backgroundColor: posColors.addBg,
                foregroundColor: posColors.addIcon,
                onPressed: exportAsync.isLoading
                    ? null
                    : () => _generate(TallyExportTarget.tally),
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            SizedBox(
              width: 104,
              child: UtilityActionCard(
                height: 88,
                iconSize: 24,
                icon: Icons.cancel_rounded,
                label: 'Exit',
                shortcut: 'ESC',
                backgroundColor: posColors.cancelBg,
                foregroundColor: posColors.cancelIcon,
                onPressed: _onExit,
              ),
            ),
          ],
        ),
      ],
    );

    final rightPreview = exportAsync.when(
      loading: () => const LoadingState(
        message: 'Generating vouchers for Tally / Bridge...',
      ),
      error: (err, _) => ErrorState(
        message: err
            .toString()
            .replaceFirst('FormatException: ', '')
            .replaceFirst('Bad state: ', ''),
        onRetry: () => _generate(TallyExportTarget.tally),
      ),
      data: (result) {
        if (result == null) {
          return Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppSizes.spaceLg),
            decoration: BoxDecoration(
              color: posColors.pageBackground.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              border: Border.all(color: posColors.cardBorder),
            ),
            child: Text(
              'Select date range, paymode, voucher type, and customer [F2], then click "Generate for bridge" or "Generate for Tally".',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }
        return ExportTallyPreviewPanel(
          result: result,
          selectedRowId: _selectedRowId,
          onSelectRow: (id) => setState(() => _selectedRowId = id),
          onCopyPayload: () => _copyPayload(result),
        );
      },
    );

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.lookup: _lookupCustomer,
        MasterShortcuts.add: () => _generate(TallyExportTarget.bridge),
        MasterShortcuts.save: () => _generate(TallyExportTarget.tally),
        MasterShortcuts.exit: _onExit,
      },
      child: Focus(
        autofocus: true,
        child: ColoredBox(
          color: posColors.pageBackground,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spaceSm),
            child: Container(
              padding: const EdgeInsets.all(AppSizes.spaceMd),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(AppSizes.radiusCard),
                border: Border.all(color: posColors.cardBorder),
                boxShadow: [
                  BoxShadow(
                    color: posColors.cardShadow,
                    blurRadius: AppSizes.cardShadowBlur,
                    offset: const Offset(0, AppSizes.cardShadowOffsetY),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceMd,
                    ),
                    decoration: BoxDecoration(
                      color: posColors.headerBackground,
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          size: 19,
                          color: posColors.onHeader,
                        ),
                        const SizedBox(width: AppSizes.spaceSm),
                        Text(
                          'EXPORT TO TALLY',
                          style: textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: posColors.onHeader,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceSm),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 1060) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 50, child: leftConfig),
                              const SizedBox(width: AppSizes.spaceMd),
                              Expanded(flex: 50, child: rightPreview),
                            ],
                          );
                        }
                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              leftConfig,
                              const SizedBox(height: AppSizes.spaceMd),
                              SizedBox(height: 320, child: rightPreview),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
