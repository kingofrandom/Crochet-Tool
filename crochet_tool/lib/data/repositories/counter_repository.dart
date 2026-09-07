import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:powersync/powersync.dart';

class CounterRepository {
  final PowerSyncDatabase? _db;

  CounterRepository(this._db);

  bool get isAvailable => _db != null;

  /// Watch all counters for a project
  Stream<List<Counter>> watchCounters(String projectId) {
    if (_db == null) {
      return Stream.value([]);
    }
    return _db
        .watch("SELECT * FROM counters WHERE project_id = '$projectId'")
        .map((rows) => rows.map(counterFromRow).toList());
  }

  static Counter counterFromRow(Map<String, Object?> row) {
    return Counter(
      id: row['id'] as String,
      projectId: row['project_id'] as String? ?? row['projectId'] as String,
      label: row['label'] as String? ?? 'Counter',
      currentCount:
          (row['current_count'] as num? ?? row['currentCount'] as num? ?? 0)
              .toInt(),
      maxCount: (row['max_count'] as num? ?? row['maxCount'] as num?)?.toInt(),
    );
  }

  /// Add a new counter
  Future<void> addCounter(Counter counter) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute(
      'INSERT INTO counters (id, project_id, label, current_count, max_count) VALUES (?, ?, ?, ?, ?)',
      [
        counter.id,
        counter.projectId,
        counter.label,
        counter.currentCount,
        counter.maxCount,
      ],
    );
  }

  /// Update a counter's count
  Future<void> updateCounterCount(String counterId, int newCount) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute(
      'UPDATE counters SET current_count = ? WHERE id = ?',
      [newCount, counterId],
    );
  }

  /// Delete a counter
  Future<void> deleteCounter(String id) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute('DELETE FROM counters WHERE id = ?', [id]);
  }
}
