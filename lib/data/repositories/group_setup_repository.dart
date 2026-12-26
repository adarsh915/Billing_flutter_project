import '../dummy/group_setup_dummy.dart';
import '../models/group_setup.dart';

/// Contract for loading and saving POS `Group 1..8` captions.
abstract class GroupSetupRepository {
  Future<GroupSetupConfig> fetchConfig();
  Future<GroupSetupConfig> saveConfig(GroupSetupConfig config);
}

/// In-memory dummy repository with simulated latency and error toggle.
class DummyGroupSetupRepository implements GroupSetupRepository {
  DummyGroupSetupRepository({
    this.latency = const Duration(milliseconds: 120),
    this.shouldFail = false,
  }) : _current = GroupSetupDummy.initial;

  final Duration latency;
  final bool shouldFail;
  GroupSetupConfig _current;

  Future<void> _delay() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }
    if (shouldFail) {
      throw StateError('Unable to reach Group Setup store');
    }
  }

  @override
  Future<GroupSetupConfig> fetchConfig() async {
    await _delay();
    return _current;
  }

  @override
  Future<GroupSetupConfig> saveConfig(GroupSetupConfig config) async {
    await _delay();
    final sanitized = [
      for (final label in config.labels) label.trim(),
    ];
    _current = config.copyWith(
      labels: sanitized,
      updatedAtUtc: DateTime.now().toUtc(),
    );
    return _current;
  }
}
