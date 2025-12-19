import 'package:crochet_tool/domain/entities/queue_item.dart';
import 'package:powersync/powersync.dart';

class QueueRepository {
  final PowerSyncDatabase? _db;

  QueueRepository(this._db);

  bool get isAvailable => _db != null;

  /// Watch all queue items for a user
  Stream<List<QueueItem>> watchQueue(String userId) {
    if (_db == null) {
      return Stream.value([]);
    }
    return _db
        .watch('SELECT * FROM queue WHERE user_id = "$userId" ORDER BY position ASC')
        .map((rows) => rows.map((row) => QueueItem.fromJson(row)).toList());
  }

  /// Add a new queue item
  Future<void> addQueueItem(QueueItem item) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute(
      'INSERT INTO queue (id, user_id, item_type, item_id, item_title, position, notes, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
      [
        item.id,
        item.userId,
        item.itemType,
        item.itemId,
        item.itemTitle,
        item.position,
        item.notes,
        item.createdAt.toIso8601String(),
      ],
    );
  }

  /// Update queue item position
  Future<void> updateQueuePosition(String itemId, int newPosition) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute(
      'UPDATE queue SET position = ? WHERE id = ?',
      [newPosition, itemId],
    );
  }

  /// Reorder queue items - updates positions for all items
  Future<void> reorderQueue(List<QueueItem> items) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    // Update positions in order
    for (int i = 0; i < items.length; i++) {
      await _db.execute(
        'UPDATE queue SET position = ? WHERE id = ?',
        [i, items[i].id],
      );
    }
  }

  /// Delete a queue item
  Future<void> deleteQueueItem(String id) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute('DELETE FROM queue WHERE id = ?', [id]);
  }

  /// Get next position for new item
  Future<int> getNextPosition(String userId) async {
    if (_db == null) {
      return 0;
    }
    final result = await _db.get('SELECT MAX(position) as max_pos FROM queue WHERE user_id = "$userId"');
    if (result.isEmpty || result['max_pos'] == null) {
      return 0;
    }
    return (result['max_pos'] as int) + 1;
  }
}

