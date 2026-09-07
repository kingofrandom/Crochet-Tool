import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crochet_tool/main.dart';

void main() {
  testWidgets('App boots to explicit beta welcome in demo mode',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: MyApp()));
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.text('My Stitch Addiction Beta'), findsOneWidget);
    expect(find.text('Open projects'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Browse patterns'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Browse patterns'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Open tester task guide'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Open tester task guide'), findsOneWidget);
    expect(find.text('Open feedback script'), findsOneWidget);
  });
}
