import 'package:crochet_tool/presentation/helpers/beta_safe_error_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('betaSafeErrorMessage', () {
    test('hides backend configuration details from tester-facing copy', () {
      expect(
        betaSafeErrorMessage(
          StateError(
            'Supabase is unavailable. Provide SUPABASE_URL and SUPABASE_ANON_KEY.',
          ),
          fallback: 'Try demo mode.',
        ),
        'Try demo mode.',
      );
    });

    test('keeps non-technical auth messages readable', () {
      expect(
        betaSafeErrorMessage(
          UnsupportedError(
            'Invalid login credentials.',
          ),
          fallback: 'Try demo mode.',
        ),
        'Invalid login credentials.',
      );
    });
  });
}
