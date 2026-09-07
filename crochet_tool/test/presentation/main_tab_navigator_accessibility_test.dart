import 'package:crochet_tool/presentation/widgets/main_tab_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('add action sheet remains usable with large iOS text',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: Size(390, 844),
              textScaler: TextScaler.linear(3.0),
            ),
            child: MainTabNavigator(),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(find.text('Add to My Stitch Addiction'), findsOneWidget);
    expect(find.text('Start a WIP with just a title'), findsOneWidget);
    expect(find.text('Log a skein into stash'), findsOneWidget);
    expect(find.text('Save a manual pattern entry'), findsOneWidget);

    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
      reason: 'Large Dynamic Type can make the add menu taller than the '
          'available sheet area, so the sheet content must scroll.',
    );

    // The last choice must be reachable inside the viewport even when the
    // system text size is large. This catches the real-device failure where
    // Dynamic Type pushed the bottom actions below the bottom sheet edge.
    final lastChoiceBottom = tester
        .getBottomLeft(
          find.text('Save a manual pattern entry'),
        )
        .dy;
    expect(lastChoiceBottom, lessThanOrEqualTo(844));

    final dynamic exception = tester.takeException();
    expect(exception, isNull);
  });
}
