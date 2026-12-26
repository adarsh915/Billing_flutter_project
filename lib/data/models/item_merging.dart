import 'package:equatable/equatable.dart';

/// Entity mode selected on Item Merging (`Item Master` vs `Accounts`).
enum MergeEntityMode {
  itemMaster('Item Master'),
  accounts('Accounts');

  const MergeEntityMode(this.label);
  final String label;
}

/// Which field (`Old A/c` or `New A/c`) receives selections from the Help table.
enum MergeTargetSlot {
  oldTarget('Old A/c'),
  newTarget('New A/c');

  const MergeTargetSlot(this.label);
  final String label;
}

/// Selectable item or account record in the `ITEM HELP` / `ACCOUNT HELP` grid.
/// All money amounts are stored as integer paise.
class MergeCandidate extends Equatable {
  const MergeCandidate({
    required this.id,
    required this.code,
    required this.name,
    required this.expiryLabel,
    required this.ratePaise,
    required this.stock,
    required this.mrpPaise,
    required this.groupLabel,
    required this.balancePaise,
    this.linkedTransactions = 0,
  });

  final String id;
  final String code;
  final String name;
  final String expiryLabel;
  final int ratePaise;
  final int stock;
  final int mrpPaise;
  final String groupLabel;
  final int balancePaise;
  final int linkedTransactions;

  MergeCandidate copyWith({
    String? id,
    String? code,
    String? name,
    String? expiryLabel,
    int? ratePaise,
    int? stock,
    int? mrpPaise,
    String? groupLabel,
    int? balancePaise,
    int? linkedTransactions,
  }) {
    return MergeCandidate(
      id: id ?? this.id,
      code: code ?? this.code,
      name: name ?? this.name,
      expiryLabel: expiryLabel ?? this.expiryLabel,
      ratePaise: ratePaise ?? this.ratePaise,
      stock: stock ?? this.stock,
      mrpPaise: mrpPaise ?? this.mrpPaise,
      groupLabel: groupLabel ?? this.groupLabel,
      balancePaise: balancePaise ?? this.balancePaise,
      linkedTransactions: linkedTransactions ?? this.linkedTransactions,
    );
  }

  @override
  List<Object?> get props => [
        id,
        code,
        name,
        expiryLabel,
        ratePaise,
        stock,
        mrpPaise,
        groupLabel,
        balancePaise,
        linkedTransactions,
      ];
}

/// Outcome summary after merging [oldRecord] into [newRecord].
class MergeExecutionResult extends Equatable {
  const MergeExecutionResult({
    required this.mode,
    required this.oldRecord,
    required this.newRecord,
    required this.movedTransactions,
    required this.mergedStock,
    required this.completedAtUtc,
  });

  final MergeEntityMode mode;
  final MergeCandidate oldRecord;
  final MergeCandidate newRecord;
  final int movedTransactions;
  final int mergedStock;
  final DateTime completedAtUtc;

  @override
  List<Object?> get props => [
        mode,
        oldRecord,
        newRecord,
        movedTransactions,
        mergedStock,
        completedAtUtc,
      ];
}
