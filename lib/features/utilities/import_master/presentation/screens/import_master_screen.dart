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
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/import_master.dart';
import '../providers/import_master_provider.dart';
import '../widgets/import_master_widgets.dart';

/// Import Master from Excel screen under Utilities (`/utilities/import-master`).
class ImportMasterScreen extends ConsumerStatefulWidget {
  const ImportMasterScreen({super.key});

  @override
  ConsumerState<ImportMasterScreen> createState() => _ImportMasterScreenState();
}

class _ImportMasterScreenState extends ConsumerState<ImportMasterScreen> {
  final _filePathCtrl = TextEditingController();
  ImportMasterMode _mode = ImportMasterMode.item;
  bool _updateStock = false;
  bool _deletePreviousMaster = false;
  String? _selectedRowId;
  ImportMasterResult? _lastResult;

  @override
  void dispose() {
    _filePathCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picker = ref.read(importMasterFilePickerProvider);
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
    final files = await ref
        .read(importMasterRepositoryProvider)
        .fetchSampleFiles(_mode);
    if (!mounted) return;
    final picked = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Select Excel File (${_mode.label})'),
        content: SizedBox(
          width: 440,
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: files.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final path = files[index];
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
          .read(importMasterNotifierProvider.notifier)
          .loadPreview(_mode, _filePathCtrl.text.trim());
    } catch (_) {
      // ErrorState renders cleanly inside the preview grid panel.
    }
  }

  Future<void> _onModeChanged(ImportMasterMode nextMode) async {
    if (_mode == nextMode) return;
    setState(() {
      _mode = nextMode;
      _lastResult = null;
      _selectedRowId = null;
    });
    if (_filePathCtrl.text.trim().isNotEmpty) {
      await _loadPreview();
    }
  }

  Future<void> _onImportMaster(ImportMasterPreview? preview) async {
    if (preview == null || preview.rows.isEmpty) return;

    final warningNote = _deletePreviousMaster
        ? '\n\nWARNING: "Delete Previous Master" is ON — existing records will be replaced!'
        : '';

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Confirm ${_mode.label}',
      message:
          '${_mode.label}: import ${preview.rows.length} record(s) from:\n${preview.filePath}$warningNote',
      confirmLabel: _mode.label,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    try {
      final result = await ref
          .read(importMasterNotifierProvider.notifier)
          .importPreview(
            preview: preview,
            updateStock: _updateStock,
            deletePreviousMaster: _deletePreviousMaster,
          );
      if (!mounted) return;
      setState(() => _lastResult = result);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              '${_mode.label} complete: ${result.importedCount} row(s) imported.',
            ),
          ),
        );
    } catch (_) {
      // ErrorState renders cleanly inside the preview area.
    }
  }

  void _onClear() {
    _filePathCtrl.clear();
    setState(() {
      _lastResult = null;
      _selectedRowId = null;
    });
    ref.read(importMasterNotifierProvider.notifier).clear();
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
    final previewAsync = ref.watch(importMasterNotifierProvider);
    final preview = previewAsync.value;

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.lookup: _pickFile,
        MasterShortcuts.add: _loadPreview,
        MasterShortcuts.cancel: _onClear,
        MasterShortcuts.save: () => _onImportMaster(preview),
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
                  final useCompactCols = constraints.maxWidth < 960;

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
                                'IMPORT MASTER FROM EXCEL',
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
                            const SizedBox(width: AppSizes.spaceXs),
                            Flexible(
                              child: Text(
                                preview == null
                                    ? _mode.label
                                    : '${preview.mode.label} • ${preview.rows.length} rows',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyMedium?.copyWith(
                                  fontSize: 12.5,
                                  color: posColors.onHeader
                                      .withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceSm),
                      ImportMasterControlsBar(
                        controller: _filePathCtrl,
                        mode: _mode,
                        loading: previewAsync.isLoading,
                        onPickFile: _pickFile,
                        onLoadPreview: _loadPreview,
                        onClear: _onClear,
                        onModeChanged: _onModeChanged,
                      ),
                      if (_lastResult != null) ...[
                        const SizedBox(height: AppSizes.spaceXs),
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
                            '${_lastResult!.mode.label} completed: ${_lastResult!.importedCount} record(s) imported'
                            '${_lastResult!.updatedStock ? " • Stock Updated" : ""}'
                            '${_lastResult!.deletedPreviousMaster ? " • Previous Master Cleared" : ""}',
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
                        child: previewAsync.when(
                          loading: () => const LoadingState(
                            message: 'Reading Excel master sheet...',
                          ),
                          error: (err, _) => ErrorState(
                            message: err
                                .toString()
                                .replaceFirst('FormatException: ', '')
                                .replaceFirst('Bad state: ', ''),
                            onRetry: _loadPreview,
                          ),
                          data: (loadedPreview) {
                            if (loadedPreview == null) {
                              return Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.all(AppSizes.spaceLg),
                                decoration: BoxDecoration(
                                  color: posColors.pageBackground
                                      .withValues(alpha: 0.4),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.radiusSm),
                                  border: Border.all(color: posColors.cardBorder),
                                ),
                                child: Text(
                                  'Click [?] to choose an Excel/CSV file (*.xls, *.xlsx, *.csv) for ${_mode.label}.',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }

                            final cols = useCompactCols
                                ? [
                                    for (final label
                                        in loadedPreview.columns.take(4))
                                      AppDataColumn(label: label, flex: 1),
                                  ]
                                : [
                                    for (int i = 0;
                                        i < loadedPreview.columns.length;
                                        i++)
                                      AppDataColumn(
                                        label: loadedPreview.columns[i],
                                        flex: i == 1 ? 2 : 1,
                                      ),
                                  ];

                            final tableRows = [
                              for (final r in loadedPreview.rows)
                                AppDataRow(
                                  id: r.id,
                                  cells: useCompactCols
                                      ? r.cells.take(4).toList()
                                      : r.cells,
                                ),
                            ];

                            final activeId = _selectedRowId ??
                                (tableRows.isNotEmpty
                                    ? tableRows.first.id
                                    : null);
                            final extraInfo = activeId != null
                                ? loadedPreview.detailsByRowId[activeId]
                                : null;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: AppDataTable(
                                    columns: cols,
                                    rows: tableRows,
                                    selectedId: activeId,
                                    onSelect: (id) =>
                                        setState(() => _selectedRowId = id),
                                    emptyMessage:
                                        'No rows found in selected Excel file.',
                                  ),
                                ),
                                if (extraInfo != null) ...[
                                  const SizedBox(height: AppSizes.spaceXs),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: AppSizes.spaceMd,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: posColors.pageBackground
                                          .withValues(alpha: 0.5),
                                      borderRadius: BorderRadius.circular(
                                        AppSizes.radiusSm,
                                      ),
                                      border: Border.all(
                                        color: posColors.cardBorder,
                                      ),
                                    ),
                                    child: Text(
                                      extraInfo,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontSize: 12.5,
                                        color: posColors.cardContent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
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
                          Wrap(
                            spacing: AppSizes.spaceSm,
                            runSpacing: AppSizes.spaceXs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              ImportMasterToggleChip(
                                label: 'Update Stock',
                                value: _updateStock,
                                onChanged: (v) =>
                                    setState(() => _updateStock = v),
                              ),
                              ImportMasterToggleChip(
                                label: 'Delete Previous Master',
                                value: _deletePreviousMaster,
                                destructiveTint: true,
                                onChanged: (v) =>
                                    setState(() => _deletePreviousMaster = v),
                              ),
                              FilledButton.icon(
                                onPressed: preview == null ||
                                        preview.rows.isEmpty ||
                                        previewAsync.isLoading
                                    ? null
                                    : () => _onImportMaster(preview),
                                icon:
                                    const Icon(Icons.upload_rounded, size: 19),
                                label: Text('${_mode.label} [F12]'),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(168, 42),
                                  backgroundColor: posColors.addBg,
                                  foregroundColor: posColors.addIcon,
                                  textStyle: textTheme.bodyMedium?.copyWith(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          FilledButton.icon(
                            onPressed: _onExit,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Exit [ESC]'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(120, 42),
                              backgroundColor: posColors.cancelBg,
                              foregroundColor: posColors.cancelIcon,
                              textStyle: textTheme.bodyMedium?.copyWith(
                                fontSize: 13.5,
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
