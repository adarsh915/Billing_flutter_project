import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../app/router/app_router.dart';
import '../../../../../core/shortcuts/master_shortcuts.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/utils/money.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/audit_log.dart';
import '../../../widgets/utility_date_box.dart';
import '../../../widgets/utility_popup_box.dart';
import '../providers/log_report_provider.dart';
import '../widgets/log_report_widgets.dart';

/// POS Audit Log Report screen under Utilities (`/utilities/log-report`).
class LogReportScreen extends ConsumerStatefulWidget {
  const LogReportScreen({super.key});

  @override
  ConsumerState<LogReportScreen> createState() => _LogReportScreenState();
}

class _LogReportScreenState extends ConsumerState<LogReportScreen> {
  final _searchCtrl = TextEditingController();
  Timer? _searchDebounce;
  String? _selectedId;

  static final DateFormat _rowDateFormat = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _rangeFormat = DateFormat('dd/MM/yyyy');

  static const _desktopColumns = [
    AppDataColumn(label: 'Date & Time', width: 142),
    AppDataColumn(label: 'User', width: 126),
    AppDataColumn(label: 'Module', width: 92),
    AppDataColumn(label: 'Action', width: 124),
    AppDataColumn(label: 'Ref No.', width: 102),
    AppDataColumn(label: 'Details', flex: 3),
  ];

  static const _compactColumns = [
    AppDataColumn(label: 'Date', width: 92),
    AppDataColumn(label: 'User', width: 64),
    AppDataColumn(label: 'Action', flex: 1),
    AppDataColumn(label: 'Details', flex: 2),
  ];

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _updateFilter(LogReportFilter Function(LogReportFilter current) fn) {
    final current = ref.read(logReportFilterProvider);
    ref.read(logReportFilterProvider.notifier).apply(fn(current));
  }

  void _onSearchChanged(String text) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      _updateFilter((f) => f.copyWith(searchQuery: text));
    });
  }

  void _refreshLogs() {
    ref.invalidate(logReportEntriesProvider);
  }

  void _resetFilters() {
    _searchDebounce?.cancel();
    _searchCtrl.clear();
    ref.read(logReportFilterProvider.notifier).reset();
  }

  Future<void> _exportExcelCsv(List<AuditLogEntry> entries) async {
    if (entries.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('No log rows available to export.')),
        );
      return;
    }
    final copied = await showDialog<bool>(
      context: context,
      builder: (_) => LogReportExportDialog(entries: entries),
    );
    if (copied == true && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              'Copied ${entries.length} audit log rows as Excel-ready CSV.',
            ),
          ),
        );
    }
  }

  void _exitScreen() {
    if (GoRouter.maybeOf(context) != null) {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;
    final filter = ref.watch(logReportFilterProvider);
    final entriesAsync = ref.watch(logReportEntriesProvider);
    final userCodes =
        ref.watch(logReportUsersProvider).value ?? const <String>['ALL'];

    return CallbackShortcuts(
      bindings: {
        MasterShortcuts.add: _refreshLogs,
        MasterShortcuts.exit: _exitScreen,
        const SingleActivator(LogicalKeyboardKey.f8): _resetFilters,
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
                color: Theme.of(context).colorScheme.surface,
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
                  final useCompactCols = constraints.maxWidth < 920;
                  final isMobile = constraints.maxWidth < 760;

                  final header = _LogReportHeader(
                    filter: filter,
                    dateRangeLabel:
                        '${_rangeFormat.format(filter.fromDateUtc.toLocal())} - ${_rangeFormat.format(filter.toDateUtc.toLocal())}',
                    countLabel: entriesAsync.maybeWhen(
                      data: (list) => '${list.length} Logs',
                      orElse: () => 'Loading...',
                    ),
                  );

                  final filterBar = _LogReportFilterBar(
                    filter: filter,
                    userCodes: userCodes,
                    searchCtrl: _searchCtrl,
                    onFromChanged: (date) => _updateFilter(
                      (f) => f.copyWith(
                        fromDateUtc: date,
                        toDateUtc:
                            date.isAfter(f.toDateUtc) ? date : f.toDateUtc,
                      ),
                    ),
                    onToChanged: (date) => _updateFilter(
                      (f) => f.copyWith(
                        toDateUtc: date,
                        fromDateUtc:
                            date.isBefore(f.fromDateUtc) ? date : f.fromDateUtc,
                      ),
                    ),
                    onUserChanged: (code) =>
                        _updateFilter((f) => f.copyWith(userCode: code)),
                    onModuleChanged: (module) => _updateFilter(
                      (f) => module == null
                          ? f.copyWith(clearModule: true)
                          : f.copyWith(module: module),
                    ),
                    onActionFilterChanged: (actionFilter) => _updateFilter(
                      (f) => f.copyWith(actionFilter: actionFilter),
                    ),
                    onSearchChanged: _onSearchChanged,
                    onClearFilters: _resetFilters,
                  );

                  Widget buildBody(bool scrollVertically) {
                    return entriesAsync.when(
                      loading: () => const LoadingState(
                        message: 'Loading POS audit logs...',
                      ),
                      error: (_, _) => ErrorState(
                        message: 'Unable to load Log Report entries.',
                        onRetry: _refreshLogs,
                      ),
                      data: (entries) {
                        final selected = entries
                                .where((e) => e.id == _selectedId)
                                .firstOrNull ??
                            entries.firstOrNull;

                        final rows = [
                          for (final entry in entries)
                            AppDataRow(
                              id: entry.id,
                              cells: useCompactCols
                                  ? [
                                      _rangeFormat.format(
                                        entry.timestampUtc.toLocal(),
                                      ),
                                      entry.userCode,
                                      entry.action.label,
                                      entry.summary,
                                    ]
                                  : [
                                      _rowDateFormat.format(
                                        entry.timestampUtc.toLocal(),
                                      ),
                                      '${entry.userCode} - ${entry.userName}',
                                      entry.module.label,
                                      entry.action.label,
                                      entry.referenceNo,
                                      entry.amountPaise > 0
                                          ? '${entry.summary} (${Money.format(entry.amountPaise)})'
                                          : entry.summary,
                                    ],
                            ),
                        ];

                        final table = AppDataTable(
                          columns:
                              useCompactCols ? _compactColumns : _desktopColumns,
                          rows: rows,
                          selectedId: selected?.id,
                          emptyMessage:
                              'No POS audit logs match the selected filters.',
                          onSelect: (id) => setState(() => _selectedId = id),
                          onConfirm: (id) => setState(() => _selectedId = id),
                        );

                        final actions = Wrap(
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
                                  onPressed: _refreshLogs,
                                  icon: const Icon(
                                    Icons.refresh_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Show [F5]'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(116, 42),
                                    backgroundColor: posColors.addBg,
                                    foregroundColor: posColors.addIcon,
                                    textStyle: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                FilledButton.icon(
                                  onPressed: () => _exportExcelCsv(entries),
                                  icon: const Icon(
                                    Icons.table_view_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Print to Excel'),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size(138, 42),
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
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                              ),
                              label: const Text('Exit [ESC]'),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(116, 42),
                                backgroundColor: posColors.cancelBg,
                                foregroundColor: posColors.cancelIcon,
                                textStyle: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        );

                        if (scrollVertically) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 280, child: table),
                              const SizedBox(height: AppSizes.spaceSm),
                              LogReportDetailBar(entry: selected),
                              const SizedBox(height: AppSizes.spaceSm),
                              actions,
                            ],
                          );
                        }

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: table),
                            const SizedBox(height: AppSizes.spaceSm),
                            LogReportDetailBar(entry: selected),
                            const SizedBox(height: AppSizes.spaceSm),
                            actions,
                          ],
                        );
                      },
                    );
                  }

                  if (isMobile) {
                    return SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header,
                          const SizedBox(height: AppSizes.spaceSm),
                          filterBar,
                          const SizedBox(height: AppSizes.spaceSm),
                          buildBody(true),
                        ],
                      ),
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      const SizedBox(height: AppSizes.spaceSm),
                      filterBar,
                      const SizedBox(height: AppSizes.spaceSm),
                      Expanded(child: buildBody(false)),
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

class _LogReportHeader extends StatelessWidget {
  const _LogReportHeader({
    required this.filter,
    required this.dateRangeLabel,
    required this.countLabel,
  });

  final LogReportFilter filter;
  final String dateRangeLabel;
  final String countLabel;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: posColors.headerBackground,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      ),
      child: Row(
        children: [
          Icon(Icons.history_rounded, size: 19, color: posColors.onHeader),
          const SizedBox(width: AppSizes.spaceXs),
          Text(
            'LOG REPORT',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: posColors.onHeader,
              letterSpacing: 0.4,
            ),
          ),
          const SizedBox(width: AppSizes.spaceXs),
          Expanded(
            child: Text(
              '• $dateRangeLabel',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12.5,
                color: posColors.onHeader.withValues(alpha: 0.85),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.spaceXs),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceSm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: posColors.onHeader.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Text(
              countLabel,
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12.5,
                color: posColors.onHeader,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LogReportFilterBar extends StatelessWidget {
  const _LogReportFilterBar({
    required this.filter,
    required this.userCodes,
    required this.searchCtrl,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onUserChanged,
    required this.onModuleChanged,
    required this.onActionFilterChanged,
    required this.onSearchChanged,
    required this.onClearFilters,
  });

  final LogReportFilter filter;
  final List<String> userCodes;
  final TextEditingController searchCtrl;
  final ValueChanged<DateTime> onFromChanged;
  final ValueChanged<DateTime> onToChanged;
  final ValueChanged<String> onUserChanged;
  final ValueChanged<AuditModule?> onModuleChanged;
  final ValueChanged<AuditActionFilter> onActionFilterChanged;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Wrap(
      spacing: AppSizes.spaceMd,
      runSpacing: AppSizes.spaceXs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        UtilityDateBox(
          label: 'FROM :',
          valueUtc: filter.fromDateUtc,
          onChanged: onFromChanged,
        ),
        UtilityDateBox(
          label: 'TO :',
          valueUtc: filter.toDateUtc,
          onChanged: onToChanged,
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'User :',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: posColors.cardContent,
              ),
            ),
            const SizedBox(width: AppSizes.spaceXs),
            UtilityPopupBox<String>(
              value: filter.userCode,
              items: userCodes,
              closedLabel: filter.userCode == 'ALL' ? 'All Users' : filter.userCode,
              itemLabelBuilder: (c) => c == 'ALL' ? 'All Users' : c,
              width: 112,
              height: 32,
              fontSize: 13,
              onSelected: onUserChanged,
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Module :',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: posColors.cardContent,
              ),
            ),
            const SizedBox(width: AppSizes.spaceXs),
            UtilityPopupBox<String>(
              value: filter.module?.name ?? 'ALL',
              items: [
                'ALL',
                for (final m in AuditModule.values) m.name,
              ],
              closedLabel: filter.module?.label ?? 'All Modules',
              itemLabelBuilder: (key) => key == 'ALL'
                  ? 'All Modules'
                  : AuditModule.values.byName(key).label,
              width: 128,
              height: 32,
              fontSize: 13,
              onSelected: (key) => onModuleChanged(
                key == 'ALL' ? null : AuditModule.values.byName(key),
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Action :',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: posColors.cardContent,
              ),
            ),
            const SizedBox(width: AppSizes.spaceXs),
            UtilityPopupBox<AuditActionFilter>(
              value: filter.actionFilter,
              items: AuditActionFilter.values,
              closedLabel: filter.actionFilter.label,
              itemLabelBuilder: (a) => a.label,
              width: 158,
              height: 32,
              fontSize: 13,
              onSelected: onActionFilterChanged,
            ),
          ],
        ),
        Container(
          width: 220,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: posColors.fieldBackground,
            borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
            border: Border.all(color: posColors.fieldBorder),
          ),
          child: Row(
            children: [
              Icon(Icons.search_rounded, size: 16, color: posColors.cardContent),
              const SizedBox(width: AppSizes.spaceXs),
              Expanded(
                child: TextField(
                  controller: searchCtrl,
                  onChanged: onSearchChanged,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    height: 1.15,
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Bill / Item / Details...',
                    hintStyle: textTheme.bodyMedium?.copyWith(
                      fontSize: 12.5,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: onClearFilters,
          icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
          label: const Text('Reset [F8]'),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 10),
            side: BorderSide(color: posColors.fieldBorder),
            foregroundColor: posColors.cardContent,
            textStyle: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
