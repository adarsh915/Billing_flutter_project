import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/utils/money.dart';
import '../../../../../core/widgets/error_state.dart';
import '../../../../../core/widgets/loading_state.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/item_merging.dart';

/// Selectable `Old A/c` / `New A/c` target slot box paired with `F2` Look-Up trigger.
class MergeAccountSlotRow extends StatelessWidget {
  const MergeAccountSlotRow({
    super.key,
    required this.label,
    required this.selected,
    required this.isActiveTarget,
    required this.mode,
    required this.onFocusSlot,
    required this.onClear,
  });

  final String label;
  final MergeCandidate? selected;
  final bool isActiveTarget;
  final MergeEntityMode mode;
  final VoidCallback onFocusSlot;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final displayText = selected == null
        ? 'Click row on right or press F2...'
        : '${selected!.code} — ${selected!.name}';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 78,
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: posColors.cardContent,
            ),
          ),
        ),
        const SizedBox(width: AppSizes.spaceXs),
        Expanded(
          child: InkWell(
            onTap: onFocusSlot,
            borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(
                color: posColors.fieldBackground,
                borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
                border: Border.all(
                  color: isActiveTarget
                      ? posColors.accent
                      : posColors.fieldBorder,
                  width: isActiveTarget ? 1.6 : 1.0,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      displayText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: selected == null
                            ? FontWeight.w500
                            : FontWeight.w700,
                        color: selected == null
                            ? colorScheme.onSurfaceVariant
                            : colorScheme.onSurface,
                      ),
                    ),
                  ),
                  if (selected != null)
                    InkWell(
                      onTap: onClear,
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSizes.spaceXs),
        SizedBox(
          height: 36,
          child: FilledButton(
            onPressed: onFocusSlot,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              backgroundColor: posColors.headerBackground,
              foregroundColor: posColors.onHeader,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSizes.masterFieldRadius),
              ),
            ),
            child: Text(
              'F2',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: posColors.onHeader,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Visual preview summary of what will happen when merging [oldRecord] into [newRecord].
class MergeImpactCard extends StatelessWidget {
  const MergeImpactCard({
    super.key,
    required this.mode,
    required this.oldRecord,
    required this.newRecord,
    required this.lastResult,
  });

  final MergeEntityMode mode;
  final MergeCandidate? oldRecord;
  final MergeCandidate? newRecord;
  final MergeExecutionResult? lastResult;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    if (lastResult != null && oldRecord == null && newRecord == null) {
      return Container(
        padding: const EdgeInsets.all(AppSizes.spaceSm),
        decoration: BoxDecoration(
          color: posColors.addBg,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: posColors.addIcon.withValues(alpha: 0.45)),
        ),
        child: Text(
          'Merged "${lastResult!.oldRecord.name}" (${lastResult!.oldRecord.code}) → "${lastResult!.newRecord.name}" (${lastResult!.newRecord.code}). Moved ${lastResult!.movedTransactions} record(s).',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: posColors.addIcon,
          ),
        ),
      );
    }

    if (oldRecord == null && newRecord == null) {
      return Container(
        padding: const EdgeInsets.all(AppSizes.spaceSm),
        decoration: BoxDecoration(
          color: posColors.pageBackground.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: posColors.cardBorder),
        ),
        child: Text(
          '1. Pick Old A/c (duplicate to absorb)\n2. Pick New A/c (record to keep)\n3. Click Confirm [F12]',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 12.5,
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final sameId =
        oldRecord != null &&
        newRecord != null &&
        oldRecord!.id == newRecord!.id;

    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceSm),
      decoration: BoxDecoration(
        color: sameId ? posColors.deleteBg : posColors.editBg,
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(
          color: (sameId ? posColors.deleteIcon : posColors.editIcon)
              .withValues(alpha: 0.45),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sameId)
            Text(
              'Old A/c and New A/c cannot be the same record.',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: posColors.deleteIcon,
              ),
            )
          else ...[
            if (oldRecord != null)
              Text(
                'Remove Old: ${oldRecord!.name} (${oldRecord!.linkedTransactions} bills'
                '${mode == MergeEntityMode.itemMaster ? ", Stock: ${oldRecord!.stock}" : ", Bal: ${Money.format(oldRecord!.balancePaise)}"})',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: posColors.cardContent,
                ),
              ),
            if (newRecord != null)
              Text(
                'Keep New: ${newRecord!.name}'
                '${mode == MergeEntityMode.itemMaster ? " (Merged Stock: ${(oldRecord?.stock ?? 0) + newRecord!.stock})" : " (Merged Bal: ${Money.format((oldRecord?.balancePaise ?? 0) + newRecord!.balancePaise)})"}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: posColors.editIcon,
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// Docked `ITEM HELP` / `ACCOUNT HELP` panel with search, `With Stock`, Enter/Esc & virtualized table.
class MergeHelpPanel extends StatefulWidget {
  const MergeHelpPanel({
    super.key,
    required this.mode,
    required this.activeSlot,
    required this.searchController,
    required this.searchFocus,
    required this.withStockOnly,
    required this.candidatesAsync,
    required this.highlightedId,
    required this.onSearchChanged,
    required this.onSubmitSearch,
    required this.onWithStockChanged,
    required this.onSwitchSlot,
    required this.onHighlight,
    required this.onPick,
    required this.onClearSearch,
    required this.onRetry,
  });

  final MergeEntityMode mode;
  final MergeTargetSlot activeSlot;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final bool withStockOnly;
  final AsyncValue<List<MergeCandidate>> candidatesAsync;
  final String? highlightedId;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSubmitSearch;
  final ValueChanged<bool> onWithStockChanged;
  final ValueChanged<MergeTargetSlot> onSwitchSlot;
  final ValueChanged<String> onHighlight;
  final ValueChanged<MergeCandidate> onPick;
  final VoidCallback onClearSearch;
  final VoidCallback onRetry;

  @override
  State<MergeHelpPanel> createState() => _MergeHelpPanelState();
}

class _MergeHelpPanelState extends State<MergeHelpPanel> {
  static const _itemCols = [
    AppDataColumn(label: 'Name', flex: 3),
    AppDataColumn(label: 'Code', width: 70),
    AppDataColumn(label: 'Expiry', width: 92),
    AppDataColumn(label: 'RATE', width: 92, alignment: Alignment.centerRight),
    AppDataColumn(label: 'Stock', width: 64, alignment: Alignment.centerRight),
    AppDataColumn(label: 'MRP', width: 92, alignment: Alignment.centerRight),
  ];

  static const _accountCols = [
    AppDataColumn(label: 'Name', flex: 3),
    AppDataColumn(label: 'Code', width: 76),
    AppDataColumn(label: 'Group', flex: 2),
    AppDataColumn(
      label: 'Balance',
      width: 112,
      alignment: Alignment.centerRight,
    ),
  ];

  static const _itemCompactCols = [
    AppDataColumn(label: 'Name', flex: 3),
    AppDataColumn(label: 'Code', width: 64),
    AppDataColumn(label: 'Stock', width: 60, alignment: Alignment.centerRight),
  ];

  static const _accountCompactCols = [
    AppDataColumn(label: 'Name', flex: 3),
    AppDataColumn(label: 'Code', width: 68),
    AppDataColumn(
      label: 'Balance',
      width: 96,
      alignment: Alignment.centerRight,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final list = widget.candidatesAsync.value ?? const <MergeCandidate>[];
    final byId = {for (final c in list) c.id: c};
    final activeId =
        (widget.highlightedId != null && byId.containsKey(widget.highlightedId))
        ? widget.highlightedId
        : (list.isNotEmpty ? list.first.id : null);

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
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
                  Icons.help_outline_rounded,
                  size: 18,
                  color: posColors.onHeader,
                ),
                const SizedBox(width: AppSizes.spaceXs),
                Expanded(
                  child: Text(
                    widget.mode == MergeEntityMode.itemMaster
                        ? 'ITEM HELP'
                        : 'ACCOUNT HELP',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: posColors.onHeader,
                    ),
                  ),
                ),
                const SizedBox(width: AppSizes.spaceXs),
                InkWell(
                  onTap: () => widget.onSwitchSlot(
                    widget.activeSlot == MergeTargetSlot.oldTarget
                        ? MergeTargetSlot.newTarget
                        : MergeTargetSlot.oldTarget,
                  ),
                  borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.spaceSm,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: posColors.onHeader.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    ),
                    child: Text(
                      'Slot: ${widget.activeSlot.label}',
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: posColors.onHeader,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSizes.spaceSm),
            child: Wrap(
              spacing: AppSizes.spaceXs,
              runSpacing: AppSizes.spaceXs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Container(
                  width: 240,
                  height: 32,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceSm,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: posColors.fieldBackground,
                    borderRadius: BorderRadius.circular(
                      AppSizes.masterFieldRadius,
                    ),
                    border: Border.all(color: posColors.fieldBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.search_rounded,
                        size: 16,
                        color: posColors.cardContent,
                      ),
                      const SizedBox(width: AppSizes.spaceXs),
                      Expanded(
                        child: TextField(
                          controller: widget.searchController,
                          focusNode: widget.searchFocus,
                          onChanged: widget.onSearchChanged,
                          onSubmitted: (_) => widget.onSubmitSearch(),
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
                            hintText: 'Search name or code...',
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
                OutlinedButton(
                  onPressed: widget.onClearSearch,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(64, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    side: BorderSide(color: posColors.fieldBorder),
                    foregroundColor: posColors.cardContent,
                  ),
                  child: const Text('Esc'),
                ),
                FilledButton(
                  onPressed: widget.onSubmitSearch,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(74, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: posColors.editBg,
                    foregroundColor: posColors.editIcon,
                  ),
                  child: const Text('Enter'),
                ),
                if (widget.mode == MergeEntityMode.itemMaster)
                  InkWell(
                    onTap: () =>
                        widget.onWithStockChanged(!widget.withStockOnly),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.spaceSm,
                      ),
                      decoration: BoxDecoration(
                        color: widget.withStockOnly
                            ? posColors.addBg
                            : colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                        border: Border.all(
                          color: widget.withStockOnly
                              ? posColors.addIcon
                              : posColors.fieldBorder,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.withStockOnly
                                ? Icons.check_box_rounded
                                : Icons.check_box_outline_blank_rounded,
                            size: 16,
                            color: widget.withStockOnly
                                ? posColors.addIcon
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'With Stock',
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: widget.withStockOnly
                                  ? posColors.addIcon
                                  : posColors.cardContent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: widget.candidatesAsync.when(
              loading: () =>
                  const LoadingState(message: 'Loading Help records...'),
              error: (err, _) => ErrorState(
                message: err
                    .toString()
                    .replaceFirst('FormatException: ', '')
                    .replaceFirst('Bad state: ', ''),
                onRetry: widget.onRetry,
              ),
              data: (candidates) => LayoutBuilder(
                builder: (context, tableConstraints) {
                  final compact = tableConstraints.maxWidth < 540;
                  final columns = widget.mode == MergeEntityMode.itemMaster
                      ? (compact ? _itemCompactCols : _itemCols)
                      : (compact ? _accountCompactCols : _accountCols);

                  final rows = [
                    for (final c in candidates)
                      AppDataRow(
                        id: c.id,
                        cells: widget.mode == MergeEntityMode.itemMaster
                            ? (compact
                                  ? [c.name, c.code, '${c.stock}']
                                  : [
                                      c.name,
                                      c.code,
                                      c.expiryLabel,
                                      Money.format(c.ratePaise),
                                      '${c.stock}',
                                      Money.format(c.mrpPaise),
                                    ])
                            : (compact
                                  ? [
                                      c.name,
                                      c.code,
                                      Money.format(c.balancePaise),
                                    ]
                                  : [
                                      c.name,
                                      c.code,
                                      c.groupLabel,
                                      Money.format(c.balancePaise),
                                    ]),
                      ),
                  ];

                  return AppDataTable(
                    columns: columns,
                    rows: rows,
                    selectedId: activeId,
                    emptyMessage: 'No matching records found.',
                    onSelect: (id) {
                      widget.onHighlight(id);
                      final match = byId[id];
                      if (match != null) widget.onPick(match);
                    },
                    onConfirm: (id) {
                      final match = byId[id];
                      if (match != null) widget.onPick(match);
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
