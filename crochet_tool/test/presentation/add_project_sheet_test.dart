import 'package:crochet_tool/presentation/screens/add_project_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('new project flow defaults to a starter row counter',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: AddProjectSheet(),
        ),
      ),
    );

    expect(find.text('New Project'), findsOneWidget);
    expect(find.text('Start with a row/round counter'), findsOneWidget);
    expect(
      find.textContaining('where did I leave off'),
      findsOneWidget,
    );

    final starterCounterSwitch = tester.widget<SwitchListTile>(
      find.byType(SwitchListTile),
    );
    expect(starterCounterSwitch.value, isTrue);
  });
}
