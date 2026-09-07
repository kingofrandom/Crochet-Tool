import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const approvedBundleId = 'com.yarnbarf.app';
  const unapprovedBundleId = 'com.mystitchaddiction.app';

  String read(String relativePath) => File(relativePath).readAsStringSync();

  test('public platform identifiers use the approved beta bundle ID', () {
    final files = <String, String>{
      'Android Gradle config': read('android/app/build.gradle.kts'),
      'Android MainActivity package': read(
        'android/app/src/main/kotlin/com/yarnbarf/app/MainActivity.kt',
      ),
      'iOS Xcode project': read('ios/Runner.xcodeproj/project.pbxproj'),
      'Beta RC checklist': read('BETA_RC_CHECKLIST.md'),
      'App Store asset handoff': read('marketing/app_store/ASSET_HANDOFF.md'),
      'App Store screenshot capture readme': read(
        'marketing/app_store/screenshots/CAPTURE_README.md',
      ),
      'App Store creative board source': read(
        'marketing/app_store/source/creative-board.html',
      ),
      'Final artwork design review': read(
        'marketing/app_store/THR-39-DESIGN-REVIEW.md',
      ),
    };

    for (final entry in files.entries) {
      expect(
        entry.value,
        contains(approvedBundleId),
        reason: '${entry.key} should reference the approved beta bundle ID.',
      );
      expect(
        entry.value,
        isNot(contains(unapprovedBundleId)),
        reason:
            '${entry.key} should not expose the unapproved bundle ID.',
      );
    }
  });
}
