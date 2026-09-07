import 'package:crochet_tool/presentation/screens/beta_feedback_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('beta feedback script validates retention and Pro intent',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: BetaFeedbackScreen(),
      ),
    );

    expect(find.text('Validate retention before adding roadmap weight'),
        findsOneWidget);
    expect(find.text('Five-minute check-in and screenshot prompt'),
        findsOneWidget);
    expect(find.text('What project did you track today?'), findsOneWidget);
    expect(find.text('Where did My Stitch Addiction help you pick back up?'),
        findsOneWidget);
    expect(find.text('What felt slow while your hands were busy?'),
        findsOneWidget);
    expect(find.text('What would you miss if the beta disappeared tomorrow?'),
        findsOneWidget);
    expect(find.text('What Pro feature would you pay for after the free beta?'),
        findsOneWidget);
    expect(
      find.text(
          'Which screen should we screenshot to explain the beta in one glance?'),
      findsOneWidget,
    );
    expect(find.text('Green-light signal'), findsOneWidget);
    expect(find.text('Fix-before-RC signal'), findsOneWidget);
    expect(find.text('Do-not-expand signal'), findsOneWidget);
    expect(find.textContaining('marketplace, social, AI, or broad sync'),
        findsOneWidget);
    expect(find.text('Demo screenshot flow'), findsOneWidget);
    expect(find.text('Capture only the solo-maker loop'), findsOneWidget);
    expect(find.textContaining('Do not capture secrets'), findsOneWidget);
  });
}
