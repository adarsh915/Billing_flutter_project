import 'package:equatable/equatable.dart';

/// Immutable Floor Master record. Color is stored as an ARGB integer (pure Dart model).
class Floor extends Equatable {
  const Floor({
    required this.id,
    required this.name,
    required this.colorValue,
  });

  final String id;
  final String name;
  final int colorValue;

  Floor copyWith({
    String? id,
    String? name,
    int? colorValue,
  }) {
    return Floor(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
    );
  }

  @override
  List<Object?> get props => [id, name, colorValue];
}
