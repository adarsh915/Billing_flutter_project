import 'package:equatable/equatable.dart';

/// Accounting classification for an FA Group Master record.
enum BalanceSheetType {
  assets('Assets'),
  liabilities('Liabilities'),
  income('Income'),
  expenses('Expenses');

  const BalanceSheetType(this.label);

  final String label;
}

/// Immutable FA Group Master record used for financial accounting grouping.
class FaGroup extends Equatable {
  const FaGroup({
    required this.id,
    required this.name,
    required this.alias,
    required this.underGroup,
    required this.balanceSheetType,
  });

  final String id;
  final String name;
  final String alias;
  final String underGroup;
  final BalanceSheetType balanceSheetType;

  FaGroup copyWith({
    String? id,
    String? name,
    String? alias,
    String? underGroup,
    BalanceSheetType? balanceSheetType,
  }) {
    return FaGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      alias: alias ?? this.alias,
      underGroup: underGroup ?? this.underGroup,
      balanceSheetType: balanceSheetType ?? this.balanceSheetType,
    );
  }

  @override
  List<Object?> get props => [id, name, alias, underGroup, balanceSheetType];
}
