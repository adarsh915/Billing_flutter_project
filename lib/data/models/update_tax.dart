import 'package:equatable/equatable.dart';

/// Tax & bill recalculation operations matching the Update Tax utility checkboxes.
enum UpdateTaxOption {
  updateTax('Update Tax'),
  itemIssueUpdate('Item Issue Update'),
  reNumberBill('Re Number Bill'),
  cashOnly('Cash only'),
  arrangeBillSummary('Arrange Bill Summary'),
  removeDuplicateBill('Remove Duplicate Bill'),
  updateHsn('Update HSN'),
  updateGroup('Update Group');

  const UpdateTaxOption(this.label);
  final String label;
}

/// Immutable request parameters for executing Update Tax batch maintenance.
class UpdateTaxRequest extends Equatable {
  const UpdateTaxRequest({
    required this.fromDateUtc,
    required this.toDateUtc,
    required this.selectedOptions,
  });

  final DateTime fromDateUtc;
  final DateTime toDateUtc;
  final Set<UpdateTaxOption> selectedOptions;

  @override
  List<Object?> get props => [fromDateUtc, toDateUtc, selectedOptions];
}

/// Outcome of one selected operation inside [UpdateTaxSummary].
class UpdateTaxTaskResult extends Equatable {
  const UpdateTaxTaskResult({
    required this.option,
    required this.affectedRecords,
    required this.statusLabel,
    required this.details,
  });

  final UpdateTaxOption option;
  final int affectedRecords;
  final String statusLabel;
  final String details;

  @override
  List<Object?> get props => [option, affectedRecords, statusLabel, details];
}

/// Aggregated summary returned by [UpdateTaxRepository.proceed].
class UpdateTaxSummary extends Equatable {
  const UpdateTaxSummary({
    required this.processedCount,
    required this.statusMessage,
    required this.durationMs,
    required this.completedAtUtc,
    required this.taskResults,
  });

  final int processedCount;
  final String statusMessage;
  final int durationMs;
  final DateTime completedAtUtc;
  final List<UpdateTaxTaskResult> taskResults;

  @override
  List<Object?> get props => [
        processedCount,
        statusMessage,
        durationMs,
        completedAtUtc,
        taskResults,
      ];
}
