import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';

import 'package:crochet_tool/core/database/schema.dart';

late final PowerSyncStoreApp _db;

/// Returns the initialized PowerSync database instance.
PowerSyncStoreApp get db => _db;

// Factory for PowerSync database
class PowerSyncStoreApp extends PowerSyncDatabase {
  PowerSyncStoreApp({
    required super.path,
    super.schema = schema,
  });
}

/// Initialize the PowerSync client.
Future<void> openDatabase() async {
  // Required for Flutter apps:
  WidgetsFlutterBinding.ensureInitialized();

  final dir = await getApplicationDocumentsDirectory();
  final path = join(dir.path, 'powersync-app.db');

  _db = PowerSyncStoreApp(path: path);
  await _db.open();
}

