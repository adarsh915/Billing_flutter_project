import 'package:equatable/equatable.dart';

/// Immutable Modifier Master record used to customize POS items (e.g. Extra Cheese, Less Spicy).
class Modifier extends Equatable {
  const Modifier({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  Modifier copyWith({
    String? id,
    String? name,
  }) {
    return Modifier(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  List<Object?> get props => [id, name];
}
