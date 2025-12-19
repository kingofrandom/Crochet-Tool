import 'package:supabase_flutter/supabase_flutter.dart';

// TODO: Replace with your actual Supabase URL and public anonymous key
const String supabaseUrl = 'YOUR_SUPABASE_URL';
const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

late final SupabaseClient supabase;

/// Initialize the Supabase client.
Future<void> initializeSupabase() async {
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  supabase = Supabase.instance.client;
}

