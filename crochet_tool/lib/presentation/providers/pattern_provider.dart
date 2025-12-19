import 'package:crochet_tool/data/repositories/pattern_repository.dart';
import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pattern_provider.g.dart';

@riverpod
PatternRepository patternRepository(PatternRepositoryRef ref) {
  return PatternRepository(ref.watch(databaseProvider));
}

@riverpod
Stream<List<Pattern>> patternList(PatternListRef ref, String userId) {
  final repo = ref.watch(patternRepositoryProvider);
  if (!repo.isAvailable) {
    return Stream.value([]);
  }
  return repo.watchPatterns(userId);
}

@riverpod
Stream<Pattern?> pattern(PatternRef ref, String patternId) {
  final repo = ref.watch(patternRepositoryProvider);
  if (!repo.isAvailable) {
    return Stream.value(null);
  }
  return repo.watchPattern(patternId);
}

@riverpod
Stream<List<Pattern>> publicPatterns(PublicPatternsRef ref) {
  final repo = ref.watch(patternRepositoryProvider);
  if (!repo.isAvailable) {
    return Stream.value([]);
  }
  return repo.watchPublicPatterns();
}

