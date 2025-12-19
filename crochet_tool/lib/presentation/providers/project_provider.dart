import 'package:crochet_tool/data/repositories/project_repository.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'project_provider.g.dart';

@riverpod
ProjectRepository? projectRepository(ProjectRepositoryRef ref) {
  final db = ref.watch(databaseProvider);
  if (db == null) return null;
  return ProjectRepository(db);
}

@riverpod
Stream<List<Project>> projectList(ProjectListRef ref, String userId) {
  final repo = ref.watch(projectRepositoryProvider);
  if (repo == null) {
    return Stream.value([]);
  }
  return repo.watchProjects(userId);
}

@riverpod
Stream<Project?> project(ProjectRef ref, String projectId) {
  final repo = ref.watch(projectRepositoryProvider);
  if (repo == null) {
    return Stream.value(null);
  }
  return repo.watchProject(projectId);
}
