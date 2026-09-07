import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('falls back to beta demo identity when no auth user is available', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(demoModeEnabledProvider.notifier).state = true;

    expect(container.read(isBetaDemoModeProvider), isTrue);
    expect(container.read(effectiveUserIdProvider), betaDemoUserId);
  });
}
