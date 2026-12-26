import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/shortcuts/master_shortcuts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../data/dummy/update_tax_dummy.dart';
import '../../../../../data/models/update_tax.dart';
import '../../../widgets/utility_action_card.dart';
import '../../../widgets/utility_date_box.dart';
import '../providers/update_tax_provider.dart';
import '../widgets/update_tax_widgets.dart';

/// Update Tax & Bill Recalculation utility screen (`/utilities/update-tax`).
class UpdateTaxScreen extends ConsumerStatefulWidget {
  const UpdateTaxScreen({super.key});

  @override
  ConsumerState<UpdateTaxScreen> createState() => _UpdateTaxScreenState();
}

class _UpdateTaxScreenState extends ConsumerState<UpdateTaxScreen> {
  DateTime _fromDateUtc = UpdateTaxDummy.defaultFromDateUtc;
  DateTime _toDateUtc = UpdateTaxDummy.defaultToDateUtc;
  Set<UpdateTaxOption> _selectedOptions = {UpdateTaxOption.updateTax};
  String _statusText = 'Select tasks and click PROCEED';
  bool _statusIsError = false;
  int _processedCounter = 0;
  String? _selectedRowId;

  Future<void> _onProceed() async {
    if (_selectedOptions.isEmpty) {
      setState(() {
        _statusText = 'Select at least one maintenance task first.';
        _statusIsError = true;
      });
      return;
    }

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Confirm Batch Update',
      message:
          'Run ${_selectedOptions.length} selected tax/bill maintenance task(s) on the chosen date range?',
      confirmLabel: 'Proceed',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      final summary = await ref
          .read(updateTaxNotifierProvider.notifier)
          .proceed(
            UpdateTaxRequest(
              fromDateUtc: _fromDateUtc,
              toDateUtc: _toDateUtc,
              selectedOptions: _selectedOptions,
            ),
          );
      if (!mounted) return;
      setState(() {
        _selectedRowId = null;
        _processedCounter = summary.processedCount;
        _statusText = summary.statusMessage;
        _statusIsError = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _statusText = err
            .toString()
            .replaceFirst('FormatException: ', '')
            .replaceFirst('Bad state: ', '');
        _statusIsError = true;
      });
    }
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
    final execAsync = ref.watch(updateTaxNotifierProvider);

    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSizes.spaceMd,
          runSpacing: AppSizes.spaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            UtilityDateBox(
              label: 'FROM :',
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
          ],
        ),
        const SizedBox(height: AppSizes.spaceSm),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 34,
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: _statusIsError ? posColors.deleteBg : posColors.addBg,
                  borderRadius:
                      BorderRadius.circular(AppSizes.masterFieldRadius),
                  border: Border.all(
                    color: (_statusIsError
                            ? posColors.deleteIcon
                            : posColors.addIcon)
                        .withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  _statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _statusIsError
                        ? posColors.deleteIcon
                        : posColors.addIcon,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSizes.spaceSm),
            Container(
              width: 96,
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
              alignment: Alignment.centerRight,
              decoration: BoxDecoration(
                color: posColors.fieldBackground,
                borderRadius:
                    BorderRadius.circular(AppSizes.masterFieldRadius),
                border: Border.all(color: posColors.fieldBorder),
              ),
              child: Text(
                '$_processedCounter',
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceSm),
        UpdateTaxOptionsPanel(
          selectedOptions: _selectedOptions,
          onToggle: (opt, selected) => setState(() {
            _selectedOptions = {
              ..._selectedOptions,
              if (selected) opt,
            };
            if (!selected) {
              _selectedOptions = Set.of(_selectedOptions)..remove(opt);
            }
          }),
          onSelectAll: () => setState(
            () => _selectedOptions = UpdateTaxOption.values.toSet(),
          ),
          onClearAll: () => setState(() => _selectedOptions = {}),
        ),
        const SizedBox(height: AppSizes.spaceMd),
        Row(
          children: [
            Expanded(
              child: UtilityActionCard(
                height: 78,
                iconSize: 26,
                icon: Icons.play_circle_outline_rounded,
                label: execAsync.isLoading ? 'Running...' : 'PROCEED',
                shortcut: 'F12',
                backgroundColor: posColors.editBg,
                foregroundColor: posColors.editIcon,
                onPressed: execAsync.isLoading ? null : _onProceed,
              ),
            ),
            const SizedBox(width: AppSizes.spaceMd),
            Expanded(
              child: UtilityActionCard(
                height: 78,
                iconSize: 26,
                icon: Icons.cancel_rounded,
                label: 'EXIT',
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

    final rightPane = execAsync.when(
      loading: () =>
          const LoadingState(message: 'Recalculating taxes & bills...'),
      error: (err, _) => ErrorState(
        message: err
            .toString()
            .replaceFirst('FormatException: ', '')
            .replaceFirst('Bad state: ', ''),
        onRetry: _onProceed,
      ),
      data: (summary) => UpdateTaxResultPanel(
        summary: summary,
        selectedOptions: _selectedOptions,
        selectedRowId: _selectedRowId,
        onSelectRow: (id) => setState(() => _selectedRowId = id),
      ),
    );

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.save: _onProceed,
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
                          Icons.percent_rounded,
                          size: 19,
                          color: posColors.onHeader,
                        ),
                        const SizedBox(width: AppSizes.spaceSm),
                        Expanded(
                          child: Text(
                            'UPDATE TAX & BILL RECALCULATION',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: posColors.onHeader,
                              letterSpacing: 0.5,
                            ),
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
                              Expanded(flex: 48, child: leftPane),
                              const SizedBox(width: AppSizes.spaceMd),
                              Expanded(flex: 52, child: rightPane),
                            ],
                          );
                        }
                        return SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              leftPane,
                              const SizedBox(height: AppSizes.spaceMd),
                              SizedBox(height: 280, child: rightPane),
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
