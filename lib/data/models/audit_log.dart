import 'package:equatable/equatable.dart';

/// POS module where an audited action occurred.
enum AuditModule {
  pos('POS'),
  kot('KOT'),
  inventory('Inventory'),
  master('Master'),
  utilities('Utilities'),
  accounting('Accounting');

  const AuditModule(this.label);
  final String label;
}

/// Type of user or system action captured in the POS audit trail.
enum AuditActionType {
  billVoid('VOID / CANCEL'),
  refund('REFUND'),
  discount('DISCOUNT'),
  reprint('REPRINT'),
  edit('EDIT'),
  delete('DELETE'),
  security('SECURITY'),
  dayEvent('DAY OPEN/CLOSE'),
  cashDrawer('CASH DRAWER');

  const AuditActionType(this.label);
  final String label;
}

/// Risk level for quick visual filtering (always shown with text label).
enum AuditSeverity {
  normal('Normal'),
  warning('Warning'),
  critical('Critical');

  const AuditSeverity(this.label);
  final String label;
}

/// High-level action filter options in the Log Report filter bar.
enum AuditActionFilter {
  all('All Actions'),
  refundOrVoid('Refund / Void'),
  discount('Discount Override'),
  reprint('Bill Reprint'),
  editsAndDeletes('Edits & Deletes'),
  security('Setup & Security'),
  dayAndCash('Day & Cash Drawer');

  const AuditActionFilter(this.label);
  final String label;

  bool matches(AuditActionType action) {
    return switch (this) {
      AuditActionFilter.all => true,
      AuditActionFilter.refundOrVoid =>
        action == AuditActionType.refund || action == AuditActionType.billVoid,
      AuditActionFilter.discount => action == AuditActionType.discount,
      AuditActionFilter.reprint => action == AuditActionType.reprint,
      AuditActionFilter.editsAndDeletes =>
        action == AuditActionType.edit || action == AuditActionType.delete,
      AuditActionFilter.security => action == AuditActionType.security,
      AuditActionFilter.dayAndCash =>
        action == AuditActionType.dayEvent ||
            action == AuditActionType.cashDrawer,
    };
  }
}

/// Immutable POS audit log entry (all timestamps in UTC, money in int paise).
class AuditLogEntry extends Equatable {
  const AuditLogEntry({
    required this.id,
    required this.timestampUtc,
    required this.userCode,
    required this.userName,
    required this.module,
    required this.action,
    required this.severity,
    required this.referenceNo,
    required this.terminalName,
    required this.summary,
    required this.oldValue,
    required this.newValue,
    required this.amountPaise,
    required this.authorizedBy,
  });

  final String id;
  final DateTime timestampUtc;
  final String userCode;
  final String userName;
  final AuditModule module;
  final AuditActionType action;
  final AuditSeverity severity;
  final String referenceNo;
  final String terminalName;
  final String summary;
  final String oldValue;
  final String newValue;
  final int amountPaise;
  final String authorizedBy;

  AuditLogEntry copyWith({
    String? id,
    DateTime? timestampUtc,
    String? userCode,
    String? userName,
    AuditModule? module,
    AuditActionType? action,
    AuditSeverity? severity,
    String? referenceNo,
    String? terminalName,
    String? summary,
    String? oldValue,
    String? newValue,
    int? amountPaise,
    String? authorizedBy,
  }) {
    return AuditLogEntry(
      id: id ?? this.id,
      timestampUtc: timestampUtc ?? this.timestampUtc,
      userCode: userCode ?? this.userCode,
      userName: userName ?? this.userName,
      module: module ?? this.module,
      action: action ?? this.action,
      severity: severity ?? this.severity,
      referenceNo: referenceNo ?? this.referenceNo,
      terminalName: terminalName ?? this.terminalName,
      summary: summary ?? this.summary,
      oldValue: oldValue ?? this.oldValue,
      newValue: newValue ?? this.newValue,
      amountPaise: amountPaise ?? this.amountPaise,
      authorizedBy: authorizedBy ?? this.authorizedBy,
    );
  }

  @override
  List<Object?> get props => [
        id,
        timestampUtc,
        userCode,
        userName,
        module,
        action,
        severity,
        referenceNo,
        terminalName,
        summary,
        oldValue,
        newValue,
        amountPaise,
        authorizedBy,
      ];
}

/// Filter parameters for querying the POS audit log trail.
class LogReportFilter extends Equatable {
  const LogReportFilter({
    required this.fromDateUtc,
    required this.toDateUtc,
    this.userCode = 'ALL',
    this.module,
    this.actionFilter = AuditActionFilter.all,
    this.searchQuery = '',
  });

  final DateTime fromDateUtc;
  final DateTime toDateUtc;
  final String userCode;
  final AuditModule? module;
  final AuditActionFilter actionFilter;
  final String searchQuery;

  LogReportFilter copyWith({
    DateTime? fromDateUtc,
    DateTime? toDateUtc,
    String? userCode,
    AuditModule? module,
    bool clearModule = false,
    AuditActionFilter? actionFilter,
    String? searchQuery,
  }) {
    return LogReportFilter(
      fromDateUtc: fromDateUtc ?? this.fromDateUtc,
      toDateUtc: toDateUtc ?? this.toDateUtc,
      userCode: userCode ?? this.userCode,
      module: clearModule ? null : (module ?? this.module),
      actionFilter: actionFilter ?? this.actionFilter,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        fromDateUtc,
        toDateUtc,
        userCode,
        module,
        actionFilter,
        searchQuery,
      ];
}
