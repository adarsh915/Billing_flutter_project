import '../dummy/update_tax_dummy.dart';
import '../models/update_tax.dart';

/// Contract for running batch Update Tax & Bill Recalculation tasks.
abstract class UpdateTaxRepository {
  Future<UpdateTaxSummary> proceed(UpdateTaxRequest request);
}

/// Validates dates/options and simulates batch updates in dummy mode.
class DummyUpdateTaxRepository implements UpdateTaxRepository {
  DummyUpdateTaxRepository({
    this.latency = const Duration(milliseconds: 130),
    this.shouldFail = false,
  });

  final Duration latency;
  final bool shouldFail;

  @override
  Future<UpdateTaxSummary> proceed(UpdateTaxRequest request) async {
    final watch = Stopwatch()..start();
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Unable to run Update Tax batch service');
    }
    if (request.fromDateUtc.isAfter(request.toDateUtc)) {
      throw const FormatException('From Date cannot be after To Date.');
    }
    if (request.selectedOptions.isEmpty) {
      throw const FormatException(
        'Select at least one task (Update Tax, Update HSN, etc.) to proceed.',
      );
    }

    final ordered = [
      for (final opt in UpdateTaxOption.values)
        if (request.selectedOptions.contains(opt)) opt,
    ];

    final results = <UpdateTaxTaskResult>[
      for (final opt in ordered)
        () {
          final info = UpdateTaxDummy.outcomes[opt]!;
          return UpdateTaxTaskResult(
            option: opt,
            affectedRecords: info.count,
            statusLabel: info.status,
            details: info.details,
          );
        }(),
    ];

    final processed =
        results.fold(0, (sum, item) => sum + item.affectedRecords);

    return UpdateTaxSummary(
      processedCount: processed,
      statusMessage:
          'Completed ${results.length} task(s): $processed record(s) processed.',
      durationMs: watch.elapsedMilliseconds + 14,
      completedAtUtc: DateTime.now().toUtc(),
      taskResults: results,
    );
  }
}
