import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:crochet_tool/core/database/powersync.dart';
import 'package:powersync/powersync.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

@riverpod
PowerSyncDatabase? database(DatabaseRef ref) {
  if (kIsWeb) {
    // Return null on web - database features won't work
    return null;
  }
  try {
    return db;
  } catch (e) {
    return null;
  }
}
