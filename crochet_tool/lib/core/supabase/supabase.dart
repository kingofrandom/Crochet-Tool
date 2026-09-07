import 'package:flutter/foundation.dart' show debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

class SupabaseBootstrapState {
  const SupabaseBootstrapState({
    required this.isConfigured,
    required this.isInitialized,
    this.message,
  });

  final bool isConfigured;
  final bool isInitialized;
  final String? message;
}

SupabaseClient? _supabaseClient;

SupabaseBootstrapState _bootstrapState = const SupabaseBootstrapState(
  isConfigured: false,
  isInitialized: false,
  message: 'Supabase has not been initialized yet.',
);

SupabaseClient get supabase {
  final client = _supabaseClient;
  if (client == null) {
    throw StateError(
      'Supabase is unavailable. Provide SUPABASE_URL and SUPABASE_ANON_KEY or use demo mode.',
    );
  }
  return client;
}

SupabaseClient? get maybeSupabase => _supabaseClient;

SupabaseBootstrapState get supabaseBootstrapState => _bootstrapState;

bool get isSupabaseConfigured =>
    supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

/// Initialize the Supabase client.
Future<SupabaseBootstrapState> initializeSupabase() async {
  if (!isSupabaseConfigured) {
    const message =
        'Supabase credentials are not configured. Email auth and cloud sync stay disabled until '
        'SUPABASE_URL and SUPABASE_ANON_KEY are passed via --dart-define.';
    _bootstrapState = const SupabaseBootstrapState(
      isConfigured: false,
      isInitialized: false,
      message: message,
    );
    debugPrint('Supabase warning: $message');
    return _bootstrapState;
  }

  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
    _supabaseClient = Supabase.instance.client;
    _bootstrapState = const SupabaseBootstrapState(
      isConfigured: true,
      isInitialized: true,
      message: 'Supabase initialized successfully.',
    );
    debugPrint('Supabase initialized successfully');
    return _bootstrapState;
  } catch (e) {
    debugPrint('Supabase initialization error: $e');
    _supabaseClient = null;
    _bootstrapState = SupabaseBootstrapState(
      isConfigured: true,
      isInitialized: false,
      message: 'Supabase initialization failed: $e',
    );
    return _bootstrapState;
  }
}
