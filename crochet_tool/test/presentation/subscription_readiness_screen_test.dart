import 'package:crochet_tool/presentation/screens/subscription_readiness_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('subscription readiness screen guards beta monetization',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SubscriptionReadinessScreen(),
      ),
    );

    expect(find.text('Subscription readiness'), findsOneWidget);
    expect(
      find.text('Validate willingness to pay without interrupting makers'),
      findsOneWidget,
    );
    expect(find.text('Beta promise'), findsOneWidget);
    expect(find.text('Likely Pro value'), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();

    expect(find.text('RC gate'), findsOneWidget);
    expect(find.text('Revenue validation checklist'), findsOneWidget);
    expect(
      find.textContaining('Do not enable checkout, trials, app-store paywalls'),
      findsOneWidget,
    );
    expect(find.textContaining('where did I leave off'), findsOneWidget);
  });
}
