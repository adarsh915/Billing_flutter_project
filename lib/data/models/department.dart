import 'package:equatable/equatable.dart';

/// Immutable counter option referenced by [Department].
class CounterLookupOption extends Equatable {
  const CounterLookupOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Immutable Department Master record (under Group Master → Department).
class Department extends Equatable {
  const Department({
    required this.id,
    required this.name,
    required this.displayOnScreen,
    required this.displayLocation,
    required this.colorValue,
    required this.counterId,
  });

  final String id;
  final String name;
  final bool displayOnScreen;
  final int displayLocation;
  final int colorValue;
  final String counterId;

  Department copyWith({
    String? id,
    String? name,
    bool? displayOnScreen,
    int? displayLocation,
    int? colorValue,
    String? counterId,
  }) {
    return Department(
      id: id ?? this.id,
      name: name ?? this.name,
      displayOnScreen: displayOnScreen ?? this.displayOnScreen,
      displayLocation: displayLocation ?? this.displayLocation,
      colorValue: colorValue ?? this.colorValue,
      counterId: counterId ?? this.counterId,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        displayOnScreen,
        displayLocation,
        colorValue,
        counterId,
      ];
}
