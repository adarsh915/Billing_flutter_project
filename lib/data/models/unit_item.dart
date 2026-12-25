import 'package:equatable/equatable.dart';

/// Immutable Unit Master record used to measure POS products (e.g. PCS, KG, LTR).
class UnitItem extends Equatable {
  const UnitItem({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  UnitItem copyWith({
    String? id,
    String? name,
  }) {
    return UnitItem(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  List<Object?> get props => [id, name];
}
