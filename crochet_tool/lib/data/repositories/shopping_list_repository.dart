import 'package:crochet_tool/domain/entities/shopping_item.dart';
import 'package:powersync/powersync.dart';

class ShoppingListRepository {
  final PowerSyncDatabase? _db;

  ShoppingListRepository(this._db);

  bool get isAvailable => _db != null;

  /// Watch all shopping list items for a user
  Stream<List<ShoppingItem>> watchShoppingList(String userId) {
    if (_db == null) {
      return Stream.value([]);
    }
    return _db
        .watch('SELECT * FROM shopping_list WHERE user_id = "$userId" ORDER BY is_completed ASC, created_at DESC')
        .map((rows) => rows.map((row) => ShoppingItem.fromJson(row)).toList());
  }

  /// Add a new shopping list item
  Future<void> addShoppingItem(ShoppingItem item) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'INSERT INTO shopping_list (id, user_id, item_name, category, quantity, notes, is_completed, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        item.id,
        item.userId,
        item.itemName,
        item.category,
        item.quantity,
        item.notes,
        item.isCompleted ? 1 : 0,
        item.createdAt.toIso8601String(),
        now,
      ],
    );
  }

  /// Update an existing shopping list item
  Future<void> updateShoppingItem(ShoppingItem item) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'UPDATE shopping_list SET item_name = ?, category = ?, quantity = ?, notes = ?, is_completed = ?, updated_at = ? WHERE id = ?',
      [
        item.itemName,
        item.category,
        item.quantity,
        item.notes,
        item.isCompleted ? 1 : 0,
        now,
        item.id,
      ],
    );
  }

  /// Toggle completion status
  Future<void> toggleCompletion(String itemId, bool isCompleted) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'UPDATE shopping_list SET is_completed = ?, updated_at = ? WHERE id = ?',
      [isCompleted ? 1 : 0, now, itemId],
    );
  }

  /// Delete a shopping list item
  Future<void> deleteShoppingItem(String id) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute('DELETE FROM shopping_list WHERE id = ?', [id]);
  }
}

