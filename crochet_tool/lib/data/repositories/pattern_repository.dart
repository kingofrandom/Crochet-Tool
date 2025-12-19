import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:powersync/powersync.dart';

class PatternRepository {
  final PowerSyncDatabase? _db;

  PatternRepository(this._db);

  bool get isAvailable => _db != null;

  /// Watch all patterns for a user
  Stream<List<Pattern>> watchPatterns(String userId) {
    if (_db == null) {
      return Stream.value([]);
    }
    return _db
        .watch('SELECT * FROM patterns WHERE user_id = "$userId" ORDER BY created_at DESC')
        .map((rows) => rows.map((row) => Pattern.fromJson(row)).toList());
  }

  /// Watch public patterns
  Stream<List<Pattern>> watchPublicPatterns() {
    if (_db == null) {
      return Stream.value([]);
    }
    return _db
        .watch('SELECT * FROM patterns WHERE is_public = 1 ORDER BY created_at DESC')
        .map((rows) => rows.map((row) => Pattern.fromJson(row)).toList());
  }

  /// Watch a single pattern by ID
  Stream<Pattern?> watchPattern(String patternId) {
    if (_db == null) {
      return Stream.value(null);
    }
    return _db
        .watch('SELECT * FROM patterns WHERE id = "$patternId"')
        .map((rows) => rows.isEmpty
            ? null
            : Pattern.fromJson(rows.first));
  }

  /// Add a new pattern
  Future<void> addPattern(Pattern pattern) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'INSERT INTO patterns (id, user_id, title, designer, difficulty, category, pattern_url, pattern_file_path, photo_url, notes, is_public, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        pattern.id,
        pattern.userId,
        pattern.title,
        pattern.designer,
        pattern.difficulty,
        pattern.category,
        pattern.patternUrl,
        pattern.patternFilePath,
        pattern.photoUrl,
        pattern.notes,
        pattern.isPublic ? 1 : 0,
        pattern.createdAt.toIso8601String(),
        now,
      ],
    );
  }

  /// Update an existing pattern
  Future<void> updatePattern(Pattern pattern) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'UPDATE patterns SET title = ?, designer = ?, difficulty = ?, category = ?, pattern_url = ?, pattern_file_path = ?, photo_url = ?, notes = ?, is_public = ?, updated_at = ? WHERE id = ?',
      [
        pattern.title,
        pattern.designer,
        pattern.difficulty,
        pattern.category,
        pattern.patternUrl,
        pattern.patternFilePath,
        pattern.photoUrl,
        pattern.notes,
        pattern.isPublic ? 1 : 0,
        now,
        pattern.id,
      ],
    );
  }

  /// Delete a pattern
  Future<void> deletePattern(String id) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute('DELETE FROM patterns WHERE id = ?', [id]);
  }
}

