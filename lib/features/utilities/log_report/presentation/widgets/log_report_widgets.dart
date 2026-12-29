import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_sizes.dart';
import '../../../../../core/utils/money.dart';
import '../../../../../data/models/audit_log.dart';

/// Selected log inspector bar showing old -> new change details, terminal, and approver.
class LogReportDetailBar extends StatelessWidget {
  const LogReportDetailBar({
    super.key,
    required this.entry,
  });

  final AuditLogEntry? entry;

  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm:ss');

  @override
  Widget build(BuildContext context) {
    final posColors = context.posColors;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final item = entry;
    if (item == null) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.spaceMd,
          vertical: AppSizes.spaceSm,
        ),
        decoration: BoxDecoration(
          color: posColors.pageBackground.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(AppSizes.radiusSm),
          border: Border.all(color: posColors.cardBorder),
        ),
        child: Text(
          'Select a log row to inspect full Old -> New change details, terminal, and approver.',
          style: textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final (badgeBg, badgeFg) = switch (item.severity) {
      AuditSeverity.critical => (posColors.deleteBg, posColors.deleteIcon),
      AuditSeverity.warning => (posColors.cancelBg, posColors.cancelIcon),
      AuditSeverity.normal => (posColors.addBg, posColors.addIcon),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.spaceMd,
        vertical: AppSizes.spaceSm,
      ),
      decoration: BoxDecoration(
        color: posColors.pageBackground.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppSizes.radiusSm),
        border: Border.all(color: posColors.cardBorder),
      ),
      child: Wrap(
        spacing: AppSizes.spaceLg,
        runSpacing: AppSizes.spaceXs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.spaceSm,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: badgeBg,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
              border: Border.all(color: badgeFg.withValues(alpha: 0.45)),
            ),
            child: Text(
              '${item.severity.label.toUpperCase()} • ${item.action.label}',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: badgeFg,
              ),
            ),
          ),
          Text(
            '${_dateTimeFormat.format(item.timestampUtc.toLocal())}  •  ${item.terminalName}  •  Auth: ${item.authorizedBy}',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            'Old: ${item.oldValue}   →   New: ${item.newValue}',
            style: textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: posColors.cardContent,
            ),
          ),
          if (item.amountPaise > 0)
            Text(
              'Amount: ${Money.format(item.amountPaise)}',
              style: textTheme.bodyMedium?.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: badgeFg,
              ),
            ),
        ],
      ),
    );
  }
}

/// Builds clean Excel-compatible CSV content from filtered audit logs.
String buildAuditLogCsv(List<AuditLogEntry> entries) {
  final dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm:ss');
  String esc(String raw) => '"${raw.replaceAll('"', '""')}"';

  final buffer = StringBuffer()
    ..writeln(
      'Log ID,Date & Time,User Code,User Name,Module,Action,Severity,Ref No,Terminal,Summary,Old Value,New Value,Amount,Authorized By',
    );
  for (final e in entries) {
    buffer.writeln([
      esc(e.id),
      esc(dateTimeFormat.format(e.timestampUtc.toLocal())),
      esc(e.userCode),
      esc(e.userName),
      esc(e.module.label),
      esc(e.action.label),
      esc(e.severity.label),
      esc(e.referenceNo),
      esc(e.terminalName),
      esc(e.summary),
      esc(e.oldValue),
      esc(e.newValue),
      esc(e.amountPaise > 0 ? Money.format(e.amountPaise) : '-'),
      esc(e.authorizedBy),
    ].join(','));
  }
  return buffer.toString();
}

/// Export preview modal matching "Print to Excel" without leaving the app or inventing file paths.
class LogReportExportDialog extends StatelessWidget {
  const LogReportExportDialog({
    super.key,
    required this.entries,
  });

  final List<AuditLogEntry> entries;

  @override
  Widget build(BuildContext context) {
    final csv = buildAuditLogCsv(entries);
    return AlertDialog(
      title: Text('Export Audit Log (${entries.length} records)'),
      content: SizedBox(
        width: 640,
        height: 280,
        child: SingleChildScrollView(
          child: SelectableText(
            csv,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
        FilledButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: csv));
            if (context.mounted) {
              Navigator.of(context).pop(true);
            }
          },
          icon: const Icon(Icons.copy_rounded, size: 17),
          label: const Text('Copy CSV for Excel'),
        ),
      ],
    );
  }
}
