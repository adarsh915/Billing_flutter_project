import 'package:equatable/equatable.dart';

/// Summary record for selecting a POS user in User Rights lookup.
class UserAccountSummary extends Equatable {
  const UserAccountSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.roleLabel,
  });

  final String id;
  final String code;
  final String name;
  final String roleLabel;

  @override
  List<Object?> get props => [id, code, name, roleLabel];
}

/// Single permission flag inside a module group (`Order`, `Bill Refund`, etc.).
class UserPermissionItem extends Equatable {
  const UserPermissionItem({
    required this.key,
    required this.label,
    required this.allowed,
  });

  final String key;
  final String label;
  final bool allowed;

  UserPermissionItem copyWith({
    String? key,
    String? label,
    bool? allowed,
  }) {
    return UserPermissionItem(
      key: key ?? this.key,
      label: label ?? this.label,
      allowed: allowed ?? this.allowed,
    );
  }

  @override
  List<Object?> get props => [key, label, allowed];
}

/// Module permission card (`POS`, `PRODUCTION`, `INVENTORY`, `FA`, `PAYROLL`, `MASTER`, `UTILITY`).
class UserRightsModule extends Equatable {
  const UserRightsModule({
    required this.id,
    required this.title,
    required this.moduleEnabled,
    required this.permissions,
  });

  final String id;
  final String title;
  final bool moduleEnabled;
  final List<UserPermissionItem> permissions;

  int get enabledCount => permissions.where((p) => p.allowed).length;

  /// Sets every permission inside this module to [allowed] at once.
  UserRightsModule setAll(bool allowed) {
    return UserRightsModule(
      id: id,
      title: title,
      moduleEnabled: allowed,
      permissions: [
        for (final item in permissions) item.copyWith(allowed: allowed),
      ],
    );
  }

  /// Updates a single permission item and keeps [moduleEnabled] synchronized.
  UserRightsModule setPermission(String key, bool allowed) {
    final nextPermissions = [
      for (final item in permissions)
        if (item.key == key) item.copyWith(allowed: allowed) else item,
    ];
    return UserRightsModule(
      id: id,
      title: title,
      moduleEnabled: nextPermissions.any((p) => p.allowed),
      permissions: nextPermissions,
    );
  }

  UserRightsModule copyWith({
    String? id,
    String? title,
    bool? moduleEnabled,
    List<UserPermissionItem>? permissions,
  }) {
    return UserRightsModule(
      id: id ?? this.id,
      title: title ?? this.title,
      moduleEnabled: moduleEnabled ?? this.moduleEnabled,
      permissions: permissions ?? this.permissions,
    );
  }

  @override
  List<Object?> get props => [id, title, moduleEnabled, permissions];
}

/// Full rights matrix for a POS user account.
class UserRightsProfile extends Equatable {
  const UserRightsProfile({
    required this.userId,
    required this.userCode,
    required this.userName,
    required this.roleLabel,
    required this.updatedAtUtc,
    required this.modules,
  });

  final String userId;
  final String userCode;
  final String userName;
  final String roleLabel;
  final DateTime updatedAtUtc;
  final List<UserRightsModule> modules;

  int get totalPermissions =>
      modules.fold(0, (sum, m) => sum + m.permissions.length);

  int get totalAllowed =>
      modules.fold(0, (sum, m) => sum + m.enabledCount);

  UserRightsProfile copyWith({
    String? userId,
    String? userCode,
    String? userName,
    String? roleLabel,
    DateTime? updatedAtUtc,
    List<UserRightsModule>? modules,
  }) {
    return UserRightsProfile(
      userId: userId ?? this.userId,
      userCode: userCode ?? this.userCode,
      userName: userName ?? this.userName,
      roleLabel: roleLabel ?? this.roleLabel,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      modules: modules ?? this.modules,
    );
  }

  @override
  List<Object?> get props => [
        userId,
        userCode,
        userName,
        roleLabel,
        updatedAtUtc,
        modules,
      ];
}
