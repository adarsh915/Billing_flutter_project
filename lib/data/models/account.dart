import 'package:equatable/equatable.dart';

/// Immutable Account Master (Ledger) record.
/// All money values are stored strictly in integer paise; percentages as integer.
class Account extends Equatable {
  const Account({
    required this.id,
    required this.entryDate,
    required this.name,
    required this.groupName,
    required this.address,
    required this.gstinNo,
    required this.state,
    required this.phone,
    required this.email,
    required this.transportVehicle,
    required this.city,
    required this.pinCode,
    required this.openingBalancePaise,
    required this.creditLimitPaise,
    required this.discountPercent,
    required this.salaryPaise,
    required this.dateOfBirth,
    required this.dateOfJoining,
    required this.isLeft,
    required this.picturePath,
  });

  final String id;
  final DateTime entryDate;
  final String name;
  final String groupName;
  final String address;
  final String gstinNo;
  final String state;
  final String phone;
  final String email;
  final String transportVehicle;
  final String city;
  final String pinCode;
  final int openingBalancePaise;
  final int creditLimitPaise;
  final int discountPercent;
  final int salaryPaise;
  final DateTime dateOfBirth;
  final DateTime dateOfJoining;
  final bool isLeft;
  final String picturePath;

  Account copyWith({
    String? id,
    DateTime? entryDate,
    String? name,
    String? groupName,
    String? address,
    String? gstinNo,
    String? state,
    String? phone,
    String? email,
    String? transportVehicle,
    String? city,
    String? pinCode,
    int? openingBalancePaise,
    int? creditLimitPaise,
    int? discountPercent,
    int? salaryPaise,
    DateTime? dateOfBirth,
    DateTime? dateOfJoining,
    bool? isLeft,
    String? picturePath,
  }) {
    return Account(
      id: id ?? this.id,
      entryDate: entryDate ?? this.entryDate,
      name: name ?? this.name,
      groupName: groupName ?? this.groupName,
      address: address ?? this.address,
      gstinNo: gstinNo ?? this.gstinNo,
      state: state ?? this.state,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      transportVehicle: transportVehicle ?? this.transportVehicle,
      city: city ?? this.city,
      pinCode: pinCode ?? this.pinCode,
      openingBalancePaise: openingBalancePaise ?? this.openingBalancePaise,
      creditLimitPaise: creditLimitPaise ?? this.creditLimitPaise,
      discountPercent: discountPercent ?? this.discountPercent,
      salaryPaise: salaryPaise ?? this.salaryPaise,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      dateOfJoining: dateOfJoining ?? this.dateOfJoining,
      isLeft: isLeft ?? this.isLeft,
      picturePath: picturePath ?? this.picturePath,
    );
  }

  @override
  List<Object?> get props => [
        id,
        entryDate,
        name,
        groupName,
        address,
        gstinNo,
        state,
        phone,
        email,
        transportVehicle,
        city,
        pinCode,
        openingBalancePaise,
        creditLimitPaise,
        discountPercent,
        salaryPaise,
        dateOfBirth,
        dateOfJoining,
        isLeft,
        picturePath,
      ];
}
