import 'package:crochet_tool/app.dart';
import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/domain/entities/yarn_stash.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'demo release entry opens the Projects tab without cloud configuration',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            demoModeEnabledProvider.overrideWith((ref) => true),
            projectListProvider(betaDemoUserId).overrideWith(
              (ref) => Stream.value(const <Project>[]),
            ),
            patternListProvider(betaDemoUserId).overrideWith(
              (ref) => Stream.value(const <Pattern>[]),
            ),
            yarnStashListProvider(betaDemoUserId).overrideWith(
              (ref) => Stream.value(const <YarnStash>[]),
            ),
          ],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('My Stitch Addiction Beta'), findsOneWidget);
      expect(find.text('Open projects'), findsOneWidget);
      expect(find.textContaining('Demo mode keeps this session local'),
          findsOneWidget);

      await tester.tap(find.text('Open projects'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AppBar, 'Projects'), findsOneWidget);
      expect(find.text('Ready when you are'), findsOneWidget);
      expect(find.text('Create project'), findsWidgets);
      expect(find.text('Quick add'), findsOneWidget);

      final dynamic exception = tester.takeException();
      expect(exception, isNull);
    },
  );
}
