import 'package:crochet_tool/domain/entities/yarn_stash.dart';
import 'package:powersync/powersync.dart';

class YarnStashRepository {
  final PowerSyncDatabase? _db;

  YarnStashRepository(this._db);

  bool get isAvailable => _db != null;

  /// Watch all yarn stash items for a user
  Stream<List<YarnStash>> watchYarnStash(String userId) {
    if (_db == null) {
      return Stream.value([]); // Return empty stream on web
    }
    return _db
        .watch("SELECT * FROM yarn_stash WHERE user_id = '$userId'")
        .map((rows) => rows.map((row) => YarnStash.fromJson(row)).toList());
  }

  /// Add a new yarn stash item
  Future<void> addYarnStash(YarnStash yarn) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'INSERT INTO yarn_stash (id, user_id, brand, colorway, dye_lot, quantity, weight, photo_url, notes, purchase_location, purchase_price, purchase_date, yardage, fiber_content, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        yarn.id,
        yarn.userId,
        yarn.brand,
        yarn.colorway,
        yarn.dyeLot,
        yarn.quantity,
        yarn.weight,
        yarn.photoUrl,
        yarn.notes,
        yarn.purchaseLocation,
        yarn.purchasePrice,
        yarn.purchaseDate,
        yarn.yardage,
        yarn.fiberContent,
        yarn.createdAt ?? now,
        yarn.updatedAt ?? now,
      ],
    );
  }

  /// Update an existing yarn stash item
  Future<void> updateYarnStash(YarnStash yarn) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'UPDATE yarn_stash SET brand = ?, colorway = ?, dye_lot = ?, quantity = ?, weight = ?, photo_url = ?, notes = ?, purchase_location = ?, purchase_price = ?, purchase_date = ?, yardage = ?, fiber_content = ?, updated_at = ? WHERE id = ?',
      [
        yarn.brand,
        yarn.colorway,
        yarn.dyeLot,
        yarn.quantity,
        yarn.weight,
        yarn.photoUrl,
        yarn.notes,
        yarn.purchaseLocation,
        yarn.purchasePrice,
        yarn.purchaseDate,
        yarn.yardage,
        yarn.fiberContent,
        now,
        yarn.id,
      ],
    );
  }

  /// Delete a yarn stash item
  Future<void> deleteYarnStash(String id) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute('DELETE FROM yarn_stash WHERE id = ?', [id]);
  }
}
