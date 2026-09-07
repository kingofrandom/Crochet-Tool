import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crochet_tool/app.dart';
import 'package:crochet_tool/core/database/powersync.dart';
import 'package:crochet_tool/core/supabase/supabase.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize PowerSync database (skip on web)
  if (!kIsWeb) {
    try {
      await openDatabase();
    } catch (e) {
      // On web, PowerSync isn't fully supported
      // The app will work but database features will be limited
      debugPrint('Database initialization skipped: $e');
    }
  }

  // Initialize Supabase (required for auth and storage)
  // Must complete before running app to prevent LateInitializationError
  final supabaseState = await initializeSupabase();
  if (!supabaseState.isInitialized && supabaseState.message != null) {
    debugPrint('Supabase warning: ${supabaseState.message}');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const App();
  }
}
