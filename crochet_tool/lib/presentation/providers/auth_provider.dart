import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crochet_tool/core/supabase/supabase.dart';

part 'auth_provider.g.dart';

@riverpod
Stream<AuthState> authState(AuthStateRef ref) {
  try {
    return supabase.auth.onAuthStateChange;
  } catch (e) {
    // Return empty stream if Supabase not initialized
    return Stream.value(const AuthState(AuthChangeEvent.initialSession, null));
  }
}

@riverpod
User? currentUser(CurrentUserRef ref) {
  try {
    return supabase.auth.currentUser;
  } catch (e) {
    // Return null if Supabase not initialized
    return null;
  }
}

@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() async {
    // Initialize auth state
  }

  Future<void> signInWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
    });
  }

  Future<void> signUpWithEmail(String email, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await supabase.auth.signUp(
        email: email,
        password: password,
      );
    });
  }

  Future<void> signOut() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await supabase.auth.signOut();
    });
  }
}
