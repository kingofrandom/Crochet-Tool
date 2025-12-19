import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthRepository {
  final SupabaseClient _supabaseClient;

  SupabaseAuthRepository(this._supabaseClient);

  Stream<AuthState> get authStateChanges => _supabaseClient.auth.onAuthStateChange;

  Future<void> signInWithEmailAndPassword(String email, String password) async {
    await _supabaseClient.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _supabaseClient.auth.signOut();
  }

  // You can add more authentication methods here, like signInWithOAuth, signUp, etc.
}

