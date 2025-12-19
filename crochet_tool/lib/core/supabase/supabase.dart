import 'package:flutter/foundation.dart' show debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart';

// Supabase project credentials
// Project URL extracted from JWT token ref: hpccyiiluvpfonurpahw
const String supabaseUrl = 'https://hpccyiiluvpfonurpahw.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImhwY2N5aWlsdXZwZm9udXJwYWh3Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjQxMjM0NTIsImV4cCI6MjA3OTY5OTQ1Mn0._kWy53gYDuOf63UoDPgEUqXmDBUdzxbNNFRaM9X_Id4';

late final SupabaseClient supabase;

/// Initialize the Supabase client.
Future<void> initializeSupabase() async {
  // Check if credentials are still placeholders
  if (supabaseUrl.contains('placeholder') ||
      supabaseAnonKey.contains('placeholder')) {
    debugPrint('⚠️  WARNING: Using placeholder Supabase credentials.');
    debugPrint(
        '⚠️  Auth and storage features will not work until you set real credentials.');
    debugPrint(
        '⚠️  Update lib/core/supabase/supabase.dart with your Supabase URL and key.');
  }

  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
    supabase = Supabase.instance.client;
    debugPrint('✅ Supabase initialized successfully');
  } catch (e) {
    debugPrint('❌ Supabase initialization error: $e');
    // Even if initialization fails, try to get the instance
    // This prevents LateInitializationError
    try {
      supabase = Supabase.instance.client;
    } catch (_) {
      // If that also fails, we'll need to handle it in providers
      rethrow;
    }
  }
}
