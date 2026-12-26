import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/utils/money.dart';
import '../../../../../core/widgets/master/app_data_table.dart';
import '../../../../../data/models/export_tally.dart';

/// Voucher category radio list + `Item wise Single entry` / `Tax wise` + `Customer [F2]`.
class ExportTallyOptionsCard extends StatefulWidget {
  const ExportTallyOptionsCard({
    super.key,
    required this.category,
    required this.itemWiseSingleEntry,
    required this.taxWise,
    required this.customerCtrl,
    required this.selectedCustomerLabel,
    required this.onCategoryChanged,
    required this.onItemWiseChanged,
    required this.onTaxWiseChanged,
    required this.onLookupCustomer,
  });

  final TallyVoucherCategory category;
  final bool itemWiseSingleEntry;
  final bool taxWise;
  final TextEditingController customerCtrl;
  final String selectedCustomerLabel;
  final ValueChanged<TallyVoucherCategory> onCategoryChanged;
  final ValueChanged<bool> onItemWiseChanged;
  final ValueChanged<bool> onTaxWiseChanged;
  final VoidCallback onLookupCustomer;

  @override
  State<ExportTallyOptionsCard> createState() =>
      _ExportTallyOptionsCardState();
}

class _ExportTallyOptionsCardState extends State<ExportTallyOptionsCard> {
  final FocusNode _custFocus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _custFocus.addListener(_onFocusChange);
  }

  void _onFocusChange() {
    if (mounted && _focused != _custFocus.hasFocus) {
      setState(() => _focused = _custFocus.hasFocus);
    }
  }

  @override
  void dispose() {
    _custFocus
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppSizes.spaceMd),
      decoration: BoxDecoration(
        color: posColors.pageBackground.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: posColors.cardBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 46,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Voucher Category :',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: posColors.cardContent,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                for (final option in TallyVoucherCategory.values)
                  InkWell(
                    onTap: () => widget.onCategoryChanged(option),
                    borderRadius: BorderRadius.circular(AppSizes.radiusSm),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 4,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            widget.category == option
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_off_rounded,
                            size: 17,
                            color: widget.category == option
                                ? posColors.accent
                                : colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSizes.spaceXs),
                          Expanded(
                            child: Text(
                              option.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyMedium?.copyWith(
                                fontSize: 13,
                                fontWeight: widget.category == option
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                color: posColors.cardContent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSizes.spaceMd),
          Expanded(
            flex: 54,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Posting Options :',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: posColors.cardContent,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                _CheckOptionTile(
                  label: 'Item wise Single entry',
                  value: widget.itemWiseSingleEntry,
                  onChanged: widget.onItemWiseChanged,
                ),
                const SizedBox(height: AppSizes.spaceXs),
                _CheckOptionTile(
                  label: 'Tax wise',
                  value: widget.taxWise,
                  onChanged: widget.onTaxWiseChanged,
                ),
                const SizedBox(height: AppSizes.spaceMd),
                Text(
                  'Customer :',
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: posColors.cardContent,
                  ),
                ),
                const SizedBox(height: AppSizes.spaceXs),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _custFocus.requestFocus(),
                        child: Container(
                          height: 34,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.spaceSm,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: posColors.fieldBackground,
                            borderRadius: BorderRadius.circular(
                              AppSizes.masterFieldRadius,
                            ),
                            border: Border.all(
                              color: _focused
                                  ? posColors.accent
                                  : posColors.fieldBorder,
                              width: _focused ? 1.4 : 1.0,
                            ),
                          ),
                          child: TextField(
                            focusNode: _custFocus,
                            controller: widget.customerCtrl,
                            textCapitalization: TextCapitalization.characters,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              height: 1.15,
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              isCollapsed: true,
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.zero,
                              hintText: 'All Customers',
                              hintStyle: textTheme.bodyMedium?.copyWith(
                                fontSize: 12.5,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSizes.spaceXs),
                    SizedBox(
                      height: 34,
                      child: FilledButton(
                        onPressed: widget.onLookupCustomer,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          backgroundColor: posColors.headerBackground,
                          foregroundColor: posColors.onHeader,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSizes.masterFieldRadius,
                            ),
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
                ),
                if (widget.selectedCustomerLabel.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    widget.selectedCustomerLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium?.copyWith(
                      fontSize: 12,
                      color: posColors.addIcon,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckOptionTile extends StatelessWidget {
  const _CheckOptionTile({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppSizes.radiusSm),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
        decoration: BoxDecoration(
          color: value ? posColors.addBg : colorScheme.surface,
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(
            color: value ? posColors.addIcon : posColors.fieldBorder,
          ),
        ),
        child: Row(
          children: [
            Icon(
              value
                  ? Icons.check_box_rounded
                  : Icons.check_box_outline_blank_rounded,
              size: 18,
              color: value ? posColors.addIcon : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: AppSizes.spaceXs),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: value ? posColors.addIcon : posColors.cardContent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Right-hand voucher summary table + generated XML / Bridge preview.
class ExportTallyPreviewPanel extends StatelessWidget {
  const ExportTallyPreviewPanel({
    super.key,
    required this.result,
    required this.selectedRowId,
    required this.onSelectRow,
    required this.onCopyPayload,
  });

  final TallyExportResult result;
  final String? selectedRowId;
  final ValueChanged<String> onSelectRow;
  final VoidCallback onCopyPayload;

  static final DateFormat _dateFmt = DateFormat('dd/MM/yyyy');

  static const _columns = [
    AppDataColumn(label: 'Date', width: 96),
    AppDataColumn(label: 'Voucher', width: 96),
    AppDataColumn(label: 'Party Ledger', flex: 2),
    AppDataColumn(
      label: 'Net Amt',
      width: 108,
      alignment: Alignment.centerRight,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final rows = [
      for (final v in result.vouchers)
        AppDataRow(
          id: v.id,
          cells: [
            _dateFmt.format(v.dateUtc.toLocal()),
            v.voucherNo,
            v.partyLedger,
            Money.format(v.netPaise),
          ],
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: AppSizes.spaceSm),
          decoration: BoxDecoration(
            color: posColors.addBg,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            border: Border.all(
              color: posColors.addIcon.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline_rounded,
                  size: 16, color: posColors.addIcon),
              const SizedBox(width: AppSizes.spaceXs),
              Expanded(
                child: Text(
                  '${result.target.label} • ${result.vouchers.length} voucher(s) • Total ${Money.format(result.totalNetPaise)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: posColors.addIcon,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onCopyPayload,
                icon: const Icon(Icons.copy_rounded, size: 15),
                label: const Text('Copy'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSizes.spaceXs),
        Expanded(
          flex: 55,
          child: AppDataTable(
            columns: _columns,
            rows: rows,
            selectedId:
                selectedRowId ?? (rows.isNotEmpty ? rows.first.id : null),
            onSelect: onSelectRow,
            emptyMessage: 'No vouchers matched the selected filters.',
          ),
        ),
        const SizedBox(height: AppSizes.spaceXs),
        Expanded(
          flex: 45,
          child: Container(
            padding: const EdgeInsets.all(AppSizes.spaceSm),
            decoration: BoxDecoration(
              color: posColors.fieldBackground,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              border: Border.all(color: posColors.fieldBorder),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                result.payloadText,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 12,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
