import 'package:crochet_tool/data/repositories/queue_repository.dart';
import 'package:crochet_tool/domain/entities/queue_item.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'queue_provider.g.dart';

@riverpod
QueueRepository queueRepository(QueueRepositoryRef ref) {
  return QueueRepository(ref.watch(databaseProvider));
}

@riverpod
Stream<List<QueueItem>> queue(QueueRef ref, String userId) {
  final repo = ref.watch(queueRepositoryProvider);
  if (!repo.isAvailable) {
    return Stream.value([]);
  }
  return repo.watchQueue(userId);
}

