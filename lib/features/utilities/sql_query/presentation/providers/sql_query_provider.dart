import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../data/models/sql_query.dart';
import '../../../../../data/repositories/sql_query_repository.dart';

final sqlQueryRepositoryProvider = Provider<SqlQueryRepository>(
  (ref) => DummySqlQueryRepository(),
);

final sqlQueryPresetsProvider = FutureProvider<List<SqlQueryPreset>>(
  (ref) => ref.watch(sqlQueryRepositoryProvider).fetchPresets(),
);

class SqlQueryHistoryNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => const [];

  void add(String sql) {
    final normalized = sql.trim();
    if (normalized.isEmpty) return;
    state = [
      normalized,
      ...state.where((q) => q != normalized),
    ].take(8).toList();
  }
}

final sqlQueryHistoryProvider =
    NotifierProvider<SqlQueryHistoryNotifier, List<String>>(
  SqlQueryHistoryNotifier.new,
);

class SqlQueryExecutionNotifier extends AsyncNotifier<SqlQueryResult?> {
  @override
  Future<SqlQueryResult?> build() async => null;

  Future<SqlQueryResult> run(String sql) async {
    state = const AsyncLoading();
    final repo = ref.read(sqlQueryRepositoryProvider);
    final result = await AsyncValue.guard(() => repo.execute(sql));
    state = result;
    if (result.hasValue && result.value != null) {
      ref.read(sqlQueryHistoryProvider.notifier).add(sql);
      return result.value!;
    }
    throw result.error ?? StateError('SQL query failed');
  }

  void clear() {
    state = const AsyncData(null);
  }
}

final sqlQueryExecutionProvider =
    AsyncNotifierProvider<SqlQueryExecutionNotifier, SqlQueryResult?>(
  SqlQueryExecutionNotifier.new,
);
