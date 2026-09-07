import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:crochet_tool/core/supabase/supabase.dart';
import 'package:crochet_tool/presentation/providers/user_context_provider.dart';

export 'package:crochet_tool/presentation/providers/user_context_provider.dart'
    show betaDemoUserId, demoModeEnabledProvider;

part 'auth_provider.g.dart';

final effectiveUserIdProvider = Provider<String>((ref) {
  return ref.watch(activeUserIdProvider);
});

final isBetaDemoModeProvider = Provider<bool>((ref) {
  return ref.watch(appUserContextProvider).isDemoMode;
});

@riverpod
Stream<AuthState> authState(AuthStateRef ref) {
  final client = maybeSupabase;
  if (client == null) {
    return Stream.value(const AuthState(AuthChangeEvent.initialSession, null));
  }
  return client.auth.onAuthStateChange;
}

@riverpod
User? currentUser(CurrentUserRef ref) {
  ref.watch(authStateProvider);
  return maybeSupabase?.auth.currentUser;
}

@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<void> build() async {
    // Initialize auth state
  }

  Future<void> signInWithEmail(String email, String password) async {
    final client = maybeSupabase;
    if (client == null) {
      state = AsyncValue.error(
        UnsupportedError(
          'Email sign-in is unavailable. Configure Supabase or continue in demo mode.',
        ),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    });
  }

  Future<void> signUpWithEmail(String email, String password) async {
    final client = maybeSupabase;
    if (client == null) {
      state = AsyncValue.error(
        UnsupportedError(
          'Email sign-up is unavailable in this beta build.',
        ),
        StackTrace.current,
      );
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await client.auth.signUp(
        email: email,
        password: password,
      );
    });
  }

  Future<void> signOut() async {
    final client = maybeSupabase;
    if (client == null) {
      state = const AsyncValue.data(null);
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      await client.auth.signOut();
    });
  }
}
