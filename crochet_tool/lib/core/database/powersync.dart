import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/widgets.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';

import 'package:crochet_tool/core/demo/demo_seed_data.dart';
import 'package:crochet_tool/core/database/schema.dart';

late final PowerSyncDatabase _db;
const bool _resetDemoFixture =
    bool.fromEnvironment('MSA_RESET_DEMO_FIXTURE', defaultValue: false);

/// Returns the initialized PowerSync database instance.
PowerSyncDatabase get db => _db;

/// Initialize the PowerSync client.
Future<void> openDatabase() async {
  // Required for Flutter apps:
  WidgetsFlutterBinding.ensureInitialized();

  String path;

  if (kIsWeb) {
    // Web doesn't support file system access the same way
    // Use IndexedDB or skip database initialization for web
    // For now, we'll use a web-compatible approach
    path = 'powersync-app.db'; // Web will handle this differently
  } else {
    final dir = await getApplicationDocumentsDirectory();
    path = join(dir.path, 'powersync-app.db');
  }

  try {
    _db = PowerSyncDatabase(
      path: path,
      schema: schema,
    );
    await _db.initialize();
    if (_resetDemoFixture) {
      await resetAndSeedDemoData(_db);
    } else {
      await seedDemoData(_db);
    }
  } catch (e) {
    // On web, PowerSync might not be fully supported
    // Create a mock database or handle gracefully
    if (kIsWeb) {
      debugPrint('PowerSync not fully supported on web: $e');
      // For web, we might need to use a different storage solution
      // For now, we'll create a basic instance that won't crash
      throw UnsupportedError(
          'PowerSync requires native platform. Use mobile app for full functionality.');
    }
    rethrow;
  }
}
