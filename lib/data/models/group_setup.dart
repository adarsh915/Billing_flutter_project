import 'package:equatable/equatable.dart';

/// Immutable configuration storing the 8 customizable item-grouping captions.
class GroupSetupConfig extends Equatable {
  const GroupSetupConfig({
    required this.labels,
    required this.updatedAtUtc,
  }) : assert(labels.length == 8);

  /// Exactly 8 entries (`Group 1`..`Group 8`).
  final List<String> labels;
  final DateTime updatedAtUtc;

  GroupSetupConfig copyWith({
    List<String>? labels,
    DateTime? updatedAtUtc,
  }) {
    return GroupSetupConfig(
      labels: labels ?? this.labels,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  @override
  List<Object?> get props => [labels, updatedAtUtc];
}
