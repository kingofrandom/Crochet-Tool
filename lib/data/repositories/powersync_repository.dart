import 'package:powersync/powersync.dart';

import 'package:crochet_tool/core/database/powersync.dart';

class PowerSyncRepository {
  final PowerSyncStoreApp _db;

  PowerSyncRepository(this._db);

  // Example of how to use the PowerSync database
  Stream<List<Map<String, Object?>>> watchProfiles() {
    return _db.watch('SELECT * FROM profiles');
  }

  Future<void> addProfile(Map<String, Object?> profile) async {
    await _db.execute('INSERT INTO profiles (id, username, theme_preference) VALUES (?, ?, ?)', [
      profile['id'],
      profile['username'],
      profile['theme_preference'],
    ]);
  }
}

