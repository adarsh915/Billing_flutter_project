import 'package:equatable/equatable.dart';

/// Immutable Branch Master record used for multi-outlet POS configuration.
class Branch extends Equatable {
  const Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.state,
    required this.gstinNo,
    required this.cityAndPincode,
    required this.ipAddress,
    required this.databaseName,
    required this.user,
    required this.passcode,
  });

  final String id;
  final String name;
  final String address;
  final String state;
  final String gstinNo;
  final String cityAndPincode;
  final String ipAddress;
  final String databaseName;
  final String user;
  final String passcode;

  Branch copyWith({
    String? id,
    String? name,
    String? address,
    String? state,
    String? gstinNo,
    String? cityAndPincode,
    String? ipAddress,
    String? databaseName,
    String? user,
    String? passcode,
  }) {
    return Branch(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      state: state ?? this.state,
      gstinNo: gstinNo ?? this.gstinNo,
      cityAndPincode: cityAndPincode ?? this.cityAndPincode,
      ipAddress: ipAddress ?? this.ipAddress,
      databaseName: databaseName ?? this.databaseName,
      user: user ?? this.user,
      passcode: passcode ?? this.passcode,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        state,
        gstinNo,
        cityAndPincode,
        ipAddress,
        databaseName,
        user,
        passcode,
      ];
}
