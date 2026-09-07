import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/presentation/providers/counter_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/screens/project_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'project detail shows an above-the-fold resume checklist for active makers',
    (WidgetTester tester) async {
      const projectId = 'project-1';
      final project = Project(
        id: projectId,
        userId: 'user-1',
        title: 'Harvest Cardigan',
        status: 'wip',
        startedAt: DateTime(2026, 6, 1),
        notes: 'Jun 9: Swatched gauge\n\nJun 10, 8:14 PM: Finished row 17',
        patternName: 'Harvest Cardigan Pattern',
        patternDesigner: 'Mira Maker',
      );
      const counters = [
        Counter(
          id: 'counter-1',
          projectId: projectId,
          label: 'Rows / rounds',
          currentCount: 17,
          maxCount: 42,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            projectProvider(projectId)
                .overrideWith((ref) => Stream.value(project)),
            countersProvider(projectId)
                .overrideWith((ref) => Stream.value(counters)),
          ],
          child: const MaterialApp(
            home: ProjectDetailScreen(projectId: projectId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Resume checklist'), findsOneWidget);
      expect(find.text('Counter: Rows / rounds — 17 of 42'), findsOneWidget);
      expect(find.text('Latest note: Jun 10, 8:14 PM'), findsOneWidget);
      expect(find.text('Pattern: Harvest Cardigan Pattern'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Increment row'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('resume-checklist-add-note-button')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'resume checklist prefers the unfinished row or round counter',
    (WidgetTester tester) async {
      const projectId = 'project-2';
      final project = Project(
        id: projectId,
        userId: 'user-1',
        title: 'Market Tote',
        status: 'wip',
        startedAt: DateTime(2026, 6, 1),
        notes: 'Jun 10, 9:00 PM: Body finished; handles next',
        patternName: 'Saturday Market Tote',
      );
      const counters = [
        Counter(
          id: 'counter-1',
          projectId: projectId,
          label: 'Body rows',
          currentCount: 34,
          maxCount: 34,
        ),
        Counter(
          id: 'counter-2',
          projectId: projectId,
          label: 'Handle rows',
          currentCount: 3,
          maxCount: 12,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            projectProvider(projectId)
                .overrideWith((ref) => Stream.value(project)),
            countersProvider(projectId)
                .overrideWith((ref) => Stream.value(counters)),
          ],
          child: const MaterialApp(
            home: ProjectDetailScreen(projectId: projectId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Counter: Handle rows — 3 of 12'), findsOneWidget);
      expect(find.text('Counter: Body rows — 34 of 34'), findsNothing);
    },
  );

  testWidgets(
    'resume checklist uses round-specific quick action copy',
    (WidgetTester tester) async {
      const projectId = 'project-3';
      final project = Project(
        id: projectId,
        userId: 'user-1',
        title: 'Campfire Cowl',
        status: 'wip',
        startedAt: DateTime(2026, 6, 1),
        notes: 'Jun 10, 9:15 PM: Next round starts with chain 2',
        patternName: 'Campfire Cowl Pattern',
      );
      const counters = [
        Counter(
          id: 'counter-1',
          projectId: projectId,
          label: 'Rounds',
          currentCount: 8,
          maxCount: 24,
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            projectProvider(projectId)
                .overrideWith((ref) => Stream.value(project)),
            countersProvider(projectId)
                .overrideWith((ref) => Stream.value(counters)),
          ],
          child: const MaterialApp(
            home: ProjectDetailScreen(projectId: projectId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Counter: Rounds — 8 of 24'), findsOneWidget);
      expect(
        find.widgetWithText(FilledButton, 'Increment round'),
        findsOneWidget,
      );
    },
  );
}
