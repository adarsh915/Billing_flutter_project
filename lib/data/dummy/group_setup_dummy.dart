import '../models/group_setup.dart';

/// Default 8 group specification captions (`DEPARTMENT`, `MENU`, etc.).
abstract final class GroupSetupDummy {
  static final GroupSetupConfig initial = GroupSetupConfig(
    labels: const [
      'DEPARTMENT',
      'MENU',
      '',
      '',
      '',
      '',
      '',
      '',
    ],
    updatedAtUtc: DateTime.utc(2026, 12, 26, 9, 0),
  );
}
