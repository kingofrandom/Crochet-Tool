import 'package:crochet_tool/domain/entities/project.dart';
import 'package:powersync/powersync.dart';

class ProjectRepository {
  final PowerSyncDatabase? _db;

  ProjectRepository(this._db);

  bool get isAvailable => _db != null;

  /// Watch all projects for a user
  Stream<List<Project>> watchProjects(String userId) {
    if (_db == null) {
      return Stream.value([]);
    }
    return _db
        .watch('SELECT * FROM projects WHERE user_id = "$userId"')
        .map((rows) => rows
            .map((row) => Project.fromJson({
                  ...row,
                  'started_at':
                      row['started_at'], // Keep as string, parse in fromJson
                }))
            .toList());
  }

  /// Watch a single project by ID
  Stream<Project?> watchProject(String projectId) {
    if (_db == null) {
      return Stream.value(null);
    }
    return _db
        .watch('SELECT * FROM projects WHERE id = "$projectId"')
        .map((rows) => rows.isEmpty
            ? null
            : Project.fromJson({
                ...rows.first,
                'started_at': rows.first['started_at'],
              }));
  }

  /// Add a new project
  Future<void> addProject(Project project) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute(
      'INSERT INTO projects (id, user_id, title, status, pattern_pdf_path, started_at, notes, completed_at, pattern_name, pattern_designer, difficulty) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        project.id,
        project.userId,
        project.title,
        project.status,
        project.patternPdfPath,
        project.startedAt.toIso8601String(),
        project.notes,
        project.completedAt?.toIso8601String(),
        project.patternName,
        project.patternDesigner,
        project.difficulty,
      ],
    );
  }

  /// Update an existing project
  Future<void> updateProject(Project project) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute(
      'UPDATE projects SET title = ?, status = ?, pattern_pdf_path = ?, notes = ?, completed_at = ?, pattern_name = ?, pattern_designer = ?, difficulty = ? WHERE id = ?',
      [
        project.title,
        project.status,
        project.patternPdfPath,
        project.notes,
        project.completedAt?.toIso8601String(),
        project.patternName,
        project.patternDesigner,
        project.difficulty,
        project.id,
      ],
    );
  }

  /// Delete a project
  Future<void> deleteProject(String id) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute('DELETE FROM projects WHERE id = ?', [id]);
  }
}
