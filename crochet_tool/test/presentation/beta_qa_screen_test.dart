import 'package:crochet_tool/presentation/screens/beta_qa_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('beta QA guide keeps tester scope on maker loop',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 4200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const MaterialApp(
        home: BetaQaScreen(),
      ),
    );

    expect(find.text('Validate the maker loop'), findsOneWidget);
    expect(find.text('Create one real project'), findsOneWidget);
    expect(find.text('Log three stash items'), findsOneWidget);
    expect(find.text('Save or open a pattern'), findsOneWidget);
    expect(find.text('Use making progress while crafting'), findsOneWidget);
    expect(find.text('Demo screenshot flow'), findsOneWidget);
    expect(find.text('1. First-run beta promise'), findsOneWidget);
    expect(find.text('2. Project resume moment'), findsOneWidget);
    expect(find.text('3. Making progress'), findsOneWidget);
    expect(find.text('4. Stash confidence'), findsOneWidget);
    expect(find.text('5. Feedback loop'), findsOneWidget);
    expect(find.textContaining('would you pay for Pro'), findsOneWidget);
    expect(find.textContaining('Do not promise marketplace'), findsOneWidget);
    expect(find.text('Demo screenshot flow'), findsOneWidget);
    expect(find.text('1. First-run beta promise'), findsOneWidget);
    expect(find.text('2. Project resume moment'), findsOneWidget);
    expect(find.text('3. Making progress'), findsOneWidget);
    expect(find.text('4. Stash confidence'), findsOneWidget);
    expect(find.textContaining('Do not show secrets'), findsOneWidget);
    expect(find.text('Pass/fail signals'), findsOneWidget);
    expect(find.text('Activation'), findsOneWidget);
    expect(find.text('Resume value'), findsOneWidget);
    expect(find.text('Replacement pull'), findsOneWidget);
    expect(find.text('Pro signal'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Stop and fix before recruiting more testers'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Stop and fix before recruiting more testers'),
      findsOneWidget,
    );
    expect(find.textContaining('social feed'), findsOneWidget);
  });
}
