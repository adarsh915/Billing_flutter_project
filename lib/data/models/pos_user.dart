import 'package:equatable/equatable.dart';

/// Immutable branch option used inside User Master lookup without cross-feature imports.
class BranchLookupOption extends Equatable {
  const BranchLookupOption({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  @override
  List<Object?> get props => [id, name];
}

/// Immutable User Master (Cashier) record.
class PosUser extends Equatable {
  const PosUser({
    required this.id,
    required this.name,
    required this.userType,
    required this.password,
    required this.dateOfJoining,
    required this.branchId,
    required this.rights,
  });

  final String id;
  final String name;
  final String userType;
  final String password;
  final DateTime dateOfJoining;
  final String branchId;
  final List<String> rights;

  PosUser copyWith({
    String? id,
    String? name,
    String? userType,
    String? password,
    DateTime? dateOfJoining,
    String? branchId,
    List<String>? rights,
  }) {
    return PosUser(
      id: id ?? this.id,
      name: name ?? this.name,
      userType: userType ?? this.userType,
      password: password ?? this.password,
      dateOfJoining: dateOfJoining ?? this.dateOfJoining,
      branchId: branchId ?? this.branchId,
      rights: rights ?? this.rights,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        userType,
        password,
        dateOfJoining,
        branchId,
        rights,
      ];
}
