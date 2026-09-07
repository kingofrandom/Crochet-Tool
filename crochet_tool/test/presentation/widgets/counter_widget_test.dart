import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/presentation/widgets/counter_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CounterWidget', () {
    testWidgets('treats a zero max count as an unbounded counter',
        (tester) async {
      var incremented = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CounterWidget(
              counter: const Counter(
                id: 'counter-1',
                projectId: 'project-1',
                label: 'Rows',
                currentCount: 4,
                maxCount: 0,
              ),
              onIncrement: () => incremented = true,
              onDecrement: () {},
            ),
          ),
        ),
      );

      expect(find.text('Count'), findsOneWidget);
      expect(find.text('4 of 0 rows'), findsNothing);
      expect(find.text('∞'), findsNothing);

      await tester.tap(find.text('Next'));
      expect(incremented, isTrue);
    });

    testWidgets('adds making-friendly semantics to controls and count',
        (tester) async {
      final semanticsHandle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CounterWidget(
              counter: const Counter(
                id: 'counter-1',
                projectId: 'project-1',
                label: 'Sleeve rounds',
                currentCount: 7,
                maxCount: 12,
              ),
              onIncrement: () {},
              onDecrement: () {},
            ),
          ),
        ),
      );

      expect(
        find.bySemanticsLabel(RegExp(r'Sleeve rounds\s+counter, 7 of 12')),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Decrease Sleeve rounds'), findsOneWidget);
      expect(find.bySemanticsLabel('Increase Sleeve rounds'), findsOneWidget);

      semanticsHandle.dispose();
    });
  });
}
