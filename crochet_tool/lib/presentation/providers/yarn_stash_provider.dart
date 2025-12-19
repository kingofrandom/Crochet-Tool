import 'package:crochet_tool/data/repositories/yarn_stash_repository.dart';
import 'package:crochet_tool/domain/entities/yarn_stash.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'yarn_stash_provider.g.dart';

@riverpod
YarnStashRepository? yarnStashRepository(YarnStashRepositoryRef ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return null;
  return YarnStashRepository(db);
}

@riverpod
Stream<List<YarnStash>> yarnStashList(YarnStashListRef ref, String userId) {
  final repo = ref.watch(yarnStashRepositoryProvider);
  if (repo == null) {
    return Stream.value([]); // Return empty list on web
  }
  return repo.watchYarnStash(userId);
}
