import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/update_tax.dart';

/// 2-column grid of all 8 maintenance & tax update checkboxes with All/None helpers.
class UpdateTaxOptionsPanel extends StatelessWidget {
  const UpdateTaxOptionsPanel({
    super.key,
    required this.selectedOptions,
    required this.onToggle,
    required this.onSelectAll,
    required this.onClearAll,
  });

  final Set<UpdateTaxOption> selectedOptions;
  final void Function(UpdateTaxOption option, bool selected) onToggle;
  final VoidCallback onSelectAll;
  final VoidCallback onClearAll;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    const options = UpdateTaxOption.values;
    final leftOptions = options.sublist(0, 4);
    final rightOptions = options.sublist(4);

    Widget buildCheckRow(UpdateTaxOption option) {
      final selected = selectedOptions.contains(option);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: InkWell(
          onTap: () => onToggle(option, !selected),
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          child: Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
            decoration: BoxDecoration(
              color: selected ? posColors.addBg : colorScheme.surface,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              border: Border.all(
                color: selected ? posColors.addIcon : posColors.fieldBorder,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.check_box_rounded
                      : Icons.check_box_outline_blank_rounded,
                  size: 18,
                  color:
                      selected ? posColors.addIcon : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSizes.spaceXs),
                Expanded(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color:
                          selected ? posColors.addIcon : posColors.cardContent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceSm),
      decoration: BoxDecoration(
        color: posColors.pageBackground.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: posColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Maintenance Tasks :',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: posColors.cardContent,
                  ),
                ),
              ),
              TextButton(
                onPressed: onSelectAll,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(40, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text('All'),
              ),
              TextButton(
                onPressed: onClearAll,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  minimumSize: const Size(44, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: const Text('None'),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceXs),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 420) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final opt in leftOptions) buildCheckRow(opt),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final opt in rightOptions) buildCheckRow(opt),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final opt in options) buildCheckRow(opt)],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Live task queue / batch recalculation summary table on the right side.
class UpdateTaxResultPanel extends StatelessWidget {
  const UpdateTaxResultPanel({
    super.key,
    required this.summary,
    required this.selectedOptions,
    required this.selectedRowId,
    required this.onSelectRow,
  });

  final UpdateTaxSummary? summary;
  final Set<UpdateTaxOption> selectedOptions;
  final String? selectedRowId;
  final ValueChanged<String> onSelectRow;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final textTheme = Theme.of(context).textTheme;

    final columns = summary == null
        ? const [
            AppDataColumn(label: 'Task', flex: 2),
            AppDataColumn(label: 'State', flex: 2),
          ]
        : const [
            AppDataColumn(label: 'Task', flex: 2),
            AppDataColumn(
              label: 'Records',
              width: 82,
              alignment: Alignment.centerRight,
            ),
            AppDataColumn(label: 'Status', width: 98),
            AppDataColumn(label: 'Details', flex: 3),
          ];

    final rows = summary == null
        ? [
            for (final opt in UpdateTaxOption.values)
              if (selectedOptions.contains(opt))
                AppDataRow(id: opt.name, cells: [opt.label, 'Ready to Run']),
          ]
        : [
            for (final r in summary!.taskResults)
              AppDataRow(
                id: r.option.name,
                cells: [
                  r.option.label,
                  '${r.affectedRecords}',
                  r.statusLabel,
                  r.details,
                ],
              ),
          ];

    return Container(
      decoration: BoxDecoration(
        color: posColors.pageBackground.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: posColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceMd),
            color: posColors.headerBackground,
            child: Row(
              children: [
                Icon(
                  summary == null
                      ? Icons.checklist_rounded
                      : Icons.task_alt_rounded,
                  size: 17,
                  color: posColors.onHeader,
                ),
                const SizedBox(width: AppSizes.spaceXs),
                Expanded(
                  child: Text(
                    summary == null ? 'TASK QUEUE' : 'BATCH RESULT',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: posColors.onHeader,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                Text(
                  summary == null
                      ? '${selectedOptions.length} selected'
                      : '${summary!.processedCount} updated • ${summary!.durationMs} ms',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    color: posColors.onHeader.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: AppDataTable(
              columns: columns,
              rows: rows,
              selectedId:
                  selectedRowId ?? (rows.isNotEmpty ? rows.first.id : null),
              onSelect: onSelectRow,
              emptyMessage: 'Select one or more tasks to run.',
            ),
          ),
        ],
      ),
    );
  }
}
