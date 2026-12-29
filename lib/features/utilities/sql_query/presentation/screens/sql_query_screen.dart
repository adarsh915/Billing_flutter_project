import 'package:flutter/services.dart';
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
import '../../../../../data/models/sql_query.dart';
import '../../../../../data/repositories/sql_query_repository.dart';
import '../providers/sql_query_provider.dart';
import '../widgets/sql_query_widgets.dart';

/// SQL Query console screen under Utilities (`/utilities/sql-query`).
class SqlQueryScreen extends ConsumerStatefulWidget {
  const SqlQueryScreen({super.key});

  @override
  ConsumerState<SqlQueryScreen> createState() => _SqlQueryScreenState();
}

class _SqlQueryScreenState extends ConsumerState<SqlQueryScreen> {
  final _sqlCtrl = TextEditingController(text: 'SELECT * FROM items;');
  final _editorFocus = FocusNode();
  String? _selectedRowId;

  static const _ctrlEnter =
      SingleActivator(LogicalKeyboardKey.enter, control: true);

  @override
  void dispose() {
    _sqlCtrl.dispose();
    _editorFocus.dispose();
    super.dispose();
  }

  Future<void> _onRun() async {
    final sql = _sqlCtrl.text.trim();
    if (sql.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Please enter a SQL query to run.')),
        );
      _editorFocus.requestFocus();
      return;
    }

    if (isDestructiveSqlQuery(sql)) {
      final confirmed = await ConfirmDialog.show(
        context,
        title: 'Confirm Write / Modify SQL',
        message: 'This query modifies database records or structure:\n\n$sql',
        confirmLabel: 'Execute Query',
        destructive: true,
      );
      if (!confirmed || !mounted) return;
    }

    try {
      setState(() => _selectedRowId = null);
      await ref.read(sqlQueryExecutionProvider.notifier).run(sql);
    } catch (_) {
      // Error state is rendered cleanly inside the results panel.
    }
  }

  void _onClear() {
    _sqlCtrl.clear();
    setState(() => _selectedRowId = null);
    ref.read(sqlQueryExecutionProvider.notifier).clear();
    _editorFocus.requestFocus();
  }

  Future<void> _copyCsv(SqlQueryResult result) async {
    await Clipboard.setData(ClipboardData(text: formatSqlResultCsv(result)));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Copied ${result.rows.length} rows as CSV.')),
      );
  }

  void _loadPreset(String sql) {
    _sqlCtrl.text = sql;
    _sqlCtrl.selection = TextSelection.collapsed(offset: sql.length);
    _editorFocus.requestFocus();
  }

  void _exitScreen() {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final presets =
        ref.watch(sqlQueryPresetsProvider).value ?? const <SqlQueryPreset>[];
    final history = ref.watch(sqlQueryHistoryProvider);
    final executionAsync = ref.watch(sqlQueryExecutionProvider);
    final currentResult = executionAsync.value;

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.add: _onRun,
        _ctrlEnter: _onRun,
        MasterShortcuts.cancel: _onClear,
        MasterShortcuts.exit: _exitScreen,
      },
      child: Focus(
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
                  final editorHeight = constraints.maxHeight < 590 ? 96.0 : 124.0;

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
                          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.terminal_rounded,
                              size: 19,
                              color: posColors.onHeader,
                            ),
                            const SizedBox(width: AppSizes.spaceXs),
                            Expanded(
                              child: Text(
                                'SQL QUERY CONSOLE',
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
                              currentResult == null
                                  ? 'Ready'
                                  : '${currentResult.rows.length} rows • ${currentResult.executionMs} ms',
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: posColors.onHeader.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSizes.spaceSm),
                      SqlQueryPresetBar(
                        presets: presets,
                        history: history,
                        onSelectSql: _loadPreset,
                      ),
                      const SizedBox(height: AppSizes.spaceSm),
                      SqlQueryEditorBox(
                        controller: _sqlCtrl,
                        focusNode: _editorFocus,
                        height: editorHeight,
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
                            children: [
                              FilledButton.icon(
                                onPressed:
                                    executionAsync.isLoading ? null : _onRun,
                                icon: const Icon(
                                  Icons.play_arrow_rounded,
                                  size: 20,
                                ),
                                label: const Text('Run [F5]'),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size(120, 40),
                                  backgroundColor: posColors.addBg,
                                  foregroundColor: posColors.addIcon,
                                  textStyle: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: _onClear,
                                icon: const Icon(
                                  Icons.cleaning_services_outlined,
                                  size: 16,
                                ),
                                label: const Text('Clear [F8]'),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(110, 40),
                                  side: BorderSide(color: posColors.fieldBorder),
                                  foregroundColor: posColors.cardContent,
                                  textStyle: textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (currentResult != null &&
                                  currentResult.rows.isNotEmpty)
                                FilledButton.icon(
                                  onPressed: () => _copyCsv(currentResult),
                                  icon: const Icon(Icons.copy_rounded, size: 17),
                                  label: const Text('Copy CSV'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(120, 40),
                                    backgroundColor: posColors.editBg,
                                    foregroundColor: posColors.editIcon,
                                    textStyle: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          FilledButton.icon(
                            onPressed: _exitScreen,
                            icon: const Icon(Icons.close_rounded, size: 18),
                            label: const Text('Exit [ESC]'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(118, 40),
                              backgroundColor: posColors.cancelBg,
                              foregroundColor: posColors.cancelIcon,
                              textStyle: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSizes.spaceSm),
                      Expanded(
                        child: executionAsync.when(
                          loading: () => const LoadingState(
                            message: 'Executing SQL query...',
                          ),
                          error: (err, _) => ErrorState(
                            message: err
                                .toString()
                                .replaceFirst('FormatException: ', '')
                                .replaceFirst('Bad state: ', ''),
                            onRetry: _onRun,
                          ),
                          data: (result) {
                            if (result == null) {
                              return Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.all(AppSizes.spaceLg),
                                decoration: BoxDecoration(
                                  color: posColors.pageBackground
                                      .withValues(alpha: 0.45),
                                  borderRadius:
                                      BorderRadius.circular(AppSizes.radiusSm),
                                  border: Border.all(color: posColors.cardBorder),
                                ),
                                child: Text(
                                  'Enter a SQL query or choose a preset above, then click Run [F5] or press Ctrl+Enter.\nAvailable tables: items, bills, salesmen, audit_logs, bill_setup',
                                  textAlign: TextAlign.center,
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }
                            return SqlQueryResultTable(
                              result: result,
                              selectedRowId: _selectedRowId,
                              onSelectRow: (id) =>
                                  setState(() => _selectedRowId = id),
                            );
                          },
                        ),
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
