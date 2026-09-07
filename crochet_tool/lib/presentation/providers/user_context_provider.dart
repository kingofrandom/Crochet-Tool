import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crochet_tool/core/supabase/supabase.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

const String betaDemoUserId = 'beta-demo-user';

enum AppUserMode {
  signedOut,
  demo,
  authenticated,
}

class AppUserContext {
  const AppUserContext._({
    required this.mode,
    required this.userId,
    this.label,
  });

  const AppUserContext.signedOut()
      : this._(
          mode: AppUserMode.signedOut,
          userId: null,
        );

  const AppUserContext.demo()
      : this._(
          mode: AppUserMode.demo,
          userId: betaDemoUserId,
          label: 'Demo Mode',
        );

  const AppUserContext.authenticated({
    required String userId,
    String? email,
  }) : this._(
          mode: AppUserMode.authenticated,
          userId: userId,
          label: email,
        );
  final AppUserMode mode;
  final String? userId;
  final String? label;

  bool get hasAccess => userId != null;
  bool get isDemoMode => mode == AppUserMode.demo;

  String get resolvedUserId {
    final value = userId;
    if (value == null) {
      throw StateError(
        'No active user context. Sign in or continue in demo mode before opening maker features.',
      );
    }
    return value;
  }
}

final demoModeEnabledProvider = StateProvider<bool>((ref) => kDebugMode);

final appUserContextProvider = Provider<AppUserContext>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user != null) {
    return AppUserContext.authenticated(
      userId: user.id,
      email: user.email,
    );
  }

  final demoModeEnabled = ref.watch(demoModeEnabledProvider);
  if (demoModeEnabled) {
    return const AppUserContext.demo();
  }

  return const AppUserContext.signedOut();
});

final activeUserIdProvider = Provider<String>(
  (ref) => ref.watch(appUserContextProvider).resolvedUserId,
);

final cloudAuthAvailableProvider = Provider<bool>(
  (ref) => supabaseBootstrapState.isInitialized && maybeSupabase != null,
);

final cloudAuthConfiguredProvider = Provider<bool>(
  (ref) => isSupabaseConfigured,
);

final supabaseBootstrapStateProvider = Provider<SupabaseBootstrapState>(
  (ref) => supabaseBootstrapState,
);
