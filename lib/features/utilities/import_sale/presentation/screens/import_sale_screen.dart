import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/shortcuts/master_shortcuts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/utils/money.dart';
import '../../../../../core/widgets/confirm_dialog.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/import_sale.dart';
import '../providers/import_sale_provider.dart';
import '../widgets/import_sale_widgets.dart';

/// Import Sale screen under Utilities (`/utilities/import-sale`).
class ImportSaleScreen extends ConsumerStatefulWidget {
  const ImportSaleScreen({super.key});

  @override
  ConsumerState<ImportSaleScreen> createState() => _ImportSaleScreenState();
}

class _ImportSaleScreenState extends ConsumerState<ImportSaleScreen> {
  final _filePathCtrl = TextEditingController();
  String? _selectedRowId;
  ImportSaleResult? _lastResult;

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  static const _desktopColumns = [
    AppDataColumn(label: 'Date', width: 100),
    AppDataColumn(label: 'Sale Order Number', flex: 2),
    AppDataColumn(label: 'Invoice number', flex: 2),
    AppDataColumn(
      label: 'Channel Price',
      width: 112,
      alignment: Alignment.centerRight,
    ),
    AppDataColumn(label: 'Channel Ledger', flex: 2),
    AppDataColumn(label: 'Product Name', flex: 2),
    AppDataColumn(label: 'Product SKU Code', flex: 2),
    AppDataColumn(label: 'Qty', width: 58, alignment: Alignment.centerRight),
    AppDataColumn(label: 'CGST', width: 88, alignment: Alignment.centerRight),
    AppDataColumn(label: 'SGST', width: 88, alignment: Alignment.centerRight),
    AppDataColumn(label: 'Status', width: 96),
  ];

  static const _compactColumns = [
    AppDataColumn(label: 'Date', width: 92),
    AppDataColumn(label: 'Order No.', flex: 2),
    AppDataColumn(label: 'Product', flex: 2),
    AppDataColumn(label: 'Qty', width: 54, alignment: Alignment.centerRight),
    AppDataColumn(label: 'Status', width: 90),
  ];

  @override
  void dispose() {
    _filePathCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picker = ref.read(importSaleFilePickerProvider);
    if (picker.isNativeSupported) {
      try {
        final picked = await picker.pickFile(
          dialogTitle: 'Open',
          filterLabel: 'Excel / CSV Files',
          extensions: const ['xls', 'xlsx', 'csv'],
        );
        if (picked != null && picked.isNotEmpty && mounted) {
          _filePathCtrl.text = picked;
          await _loadPreview();
        }
      } catch (err) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text('Unable to open file manager: $err')),
          );
      }
      return;
    }

    // Fallback dialog on Web where local filesystem browse paths are sandboxed.
    final samples = await ref.read(importSaleSamplesProvider.future);
    if (!mounted) return;
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Excel / CSV Sale File'),
        content: SizedBox(
          width: 440,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: samples.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final path = samples[index];
              return ListTile(
                leading: const Icon(Icons.table_chart_outlined),
                title: Text(path),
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
      _filePathCtrl.text = picked;
      await _loadPreview();
    }
  }

  Future<void> _loadPreview() async {
    setState(() {
      _lastResult = null;
      _selectedRowId = null;
    });
    try {
      await ref
          .read(importSaleNotifierProvider.notifier)
          .loadPreview(_filePathCtrl.text.trim());
    } catch (_) {
      // ErrorState renders directly in the table panel.
    }
  }

  Future<void> _onImportSale(List<ImportSaleRow> rows) async {
    if (rows.isEmpty) return;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Confirm Import Sale',
      message:
          'Import ${rows.length} channel sale row(s) from:\n${_filePathCtrl.text.trim()}',
      confirmLabel: 'Import Sale',
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      final result = await ref
          .read(importSaleNotifierProvider.notifier)
          .importRows(_filePathCtrl.text.trim());
      if (!mounted) return;
      setState(() => _lastResult = result);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Imported ${result.importedCount} sale row(s) (${Money.format(result.totalAmountPaise)}).',
            ),
          ),
        );
    } catch (_) {
      // ErrorState renders cleanly in the table area.
    }
  }

  void _onClear() {
    _filePathCtrl.clear();
    setState(() {
      _selectedRowId = null;
      _lastResult = null;
    });
    ref.read(importSaleNotifierProvider.notifier).clear();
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

    final rowsAsync = ref.watch(importSaleNotifierProvider);
    final rows = rowsAsync.value ?? const <ImportSaleRow>[];
    final totalNetPaise =
        rows.fold(0, (sum, row) => sum + row.lineTotalPaise);

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.lookup: _pickFile,
        MasterShortcuts.add: _loadPreview,
        MasterShortcuts.cancel: _onClear,
        MasterShortcuts.save: () => _onImportSale(rows),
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final useCompactCols = constraints.maxWidth < 1060;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSizes.spaceMd,
                        ),
                        decoration: BoxDecoration(
                          color: posColors.headerBackground,
                          borderRadius:
                              BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.upload_file_rounded,
                              size: 19,
                              color: posColors.onHeader,
                            ),
                            const SizedBox(width: AppSizes.spaceXs),
                            Expanded(
                              child: Text(
                                'IMPORT SALE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: posColors.onHeader,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSizes.spaceXs),
                            Text(
                              rows.isEmpty
                                  ? 'No file loaded'
                                  : '${rows.length} rows • Net ${Money.format(totalNetPaise)}',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: posColors.onHeader.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceSm),
                      ImportSaleFileBar(
                        controller: _filePathCtrl,
                        loading: rowsAsync.isLoading,
                        onPickFile: _pickFile,
                        onLoadPreview: _loadPreview,
                        onClear: _onClear,
                      ),
                      if (_lastResult != null) ...[
                        const SizedBox(height: AppSizes.spaceSm),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.spaceMd,
                            vertical: AppSizes.spaceXs,
                          ),
                          decoration: BoxDecoration(
                            color: posColors.addBg,
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusSm),
                            border: Border.all(
                              color: posColors.addIcon.withValues(alpha: 0.45),
                            ),
                          ),
                          child: Text(
                            'Imported ${_lastResult!.importedCount} sale row(s), Skipped ${_lastResult!.skippedCount} duplicate(s) • Total ${Money.format(_lastResult!.totalAmountPaise)}',
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: posColors.addIcon,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSizes.spaceSm),
                      Expanded(
                        child: rowsAsync.when(
                          loading: () => const LoadingState(
                            message: 'Reading sale sheet rows...',
                          ),
                          error: (err, _) => ErrorState(
                            message: err
                                .toString()
                                .replaceFirst('FormatException: ', '')
                                .replaceFirst('Bad state: ', ''),
                            onRetry: _loadPreview,
                          ),
                          data: (loadedRows) {
                            final tableRows = [
                              for (final r in loadedRows)
                                AppDataRow(
                                  id: r.id,
                                  cells: useCompactCols
                                      ? [
                                          _dateFormat.format(r.dateUtc.toLocal()),
                                          r.saleOrderNumber,
                                          r.productName,
                                          '${r.qty}',
                                          r.status.label,
                                        ]
                                      : [
                                          _dateFormat.format(r.dateUtc.toLocal()),
                                          r.saleOrderNumber,
                                          r.invoiceNumber,
                                          Money.format(r.channelPricePaise),
                                          r.channelLedger,
                                          r.productName,
                                          r.productSkuCode,
                                          '${r.qty}',
                                          Money.format(r.cgstPaise),
                                          Money.format(r.sgstPaise),
                                          r.status.label,
                                        ],
                                ),
                            ];

                            return AppDataTable(
                              columns: useCompactCols
                                  ? _compactColumns
                                  : _desktopColumns,
                              rows: tableRows,
                              selectedId: _selectedRowId ??
                                  (tableRows.isNotEmpty
                                      ? tableRows.first.id
                                      : null),
                              onSelect: (id) =>
                                  setState(() => _selectedRowId = id),
                              emptyMessage:
                                  'Click [?] to select an Excel/CSV sale file (*.xls, *.xlsx, *.csv) and preview rows.',
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceSm),
                      Wrap(
                        spacing: AppSizes.spaceSm,
                        runSpacing: AppSizes.spaceXs,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: rows.isEmpty || rowsAsync.isLoading
                                ? null
                                : () => _onImportSale(rows),
                            icon: const Icon(Icons.upload_rounded, size: 19),
                            label: const Text('Import Sale [F12]'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(176, 44),
                              backgroundColor: posColors.addBg,
                              foregroundColor: posColors.addIcon,
                              textStyle: textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          FilledButton.icon(
                            onPressed: _onExit,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Exit [ESC]'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(124, 44),
                              backgroundColor: posColors.cancelBg,
                              foregroundColor: posColors.cancelIcon,
                              textStyle: textTheme.bodyMedium?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
