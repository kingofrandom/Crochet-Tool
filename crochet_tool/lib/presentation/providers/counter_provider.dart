import 'package:crochet_tool/data/repositories/counter_repository.dart';
import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'counter_provider.g.dart';

@riverpod
CounterRepository? counterRepository(CounterRepositoryRef ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return null;
  return CounterRepository(db);
}

@riverpod
Stream<List<Counter>> counters(CountersRef ref, String projectId) {
  final repo = ref.watch(counterRepositoryProvider);
  if (repo == null) {
    return Stream.value([]);
  }
  return repo.watchCounters(projectId);
}
