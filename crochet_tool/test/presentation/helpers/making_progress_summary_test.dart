import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/presentation/helpers/making_progress_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildMakingProgressSummary', () {
    test('prompts makers to start a counter when no saved place exists', () {
      final summary = buildMakingProgressSummary(
        const [],
        notes: 'Use 5.0mm hook; switched to tighter tension.',
      );

      expect(summary.title, 'No row saved yet');
      expect(summary.supportingText, contains('Use 5.0mm hook'));
      expect(summary.progress, isNull);
    });

    test('summarizes a bounded row counter with percentage progress', () {
      final summary = buildMakingProgressSummary([
        const Counter(
          id: 'counter-1',
          projectId: 'project-1',
          label: 'Rows',
          currentCount: 12,
          maxCount: 24,
        ),
      ]);

      expect(summary.title, 'Rows: 12 of 24');
      expect(summary.supportingText, contains('50% through this counter'));
      expect(summary.progress, 0.5);
    });

    test('mentions additional counters and truncates long notes', () {
      final summary = buildMakingProgressSummary(
        const [
          Counter(
            id: 'counter-1',
            projectId: 'project-1',
            label: 'Sleeve repeats',
            currentCount: 3,
          ),
          Counter(
            id: 'counter-2',
            projectId: 'project-1',
            label: 'Rows',
            currentCount: 8,
            maxCount: 10,
          ),
        ],
        notes:
            'Remember that the tester changed color every fourth round and needs to verify the written pattern matches the sample.',
      );

      expect(summary.title, 'Rows: 8 of 10');
      expect(summary.supportingText, contains('1 more counter saved'));
      expect(summary.supportingText, contains('...'));
      expect(summary.progress, 0.8);
    });

    test('keeps unfinished row-like counters ahead of completed totals', () {
      final summary = buildMakingProgressSummary([
        const Counter(
          id: 'counter-1',
          projectId: 'project-1',
          label: 'Motif total',
          currentCount: 10,
          maxCount: 10,
        ),
        const Counter(
          id: 'counter-2',
          projectId: 'project-1',
          label: 'Sleeve round',
          currentCount: 6,
        ),
      ]);

      expect(summary.title, 'Sleeve round: 6');
      expect(summary.supportingText,
          contains('Tap + when you finish the next row or round'));
      expect(summary.progress, isNull);
    });
  });
}
