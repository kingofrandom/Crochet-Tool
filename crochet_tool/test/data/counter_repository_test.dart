import 'package:crochet_tool/data/repositories/counter_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CounterRepository.counterFromRow', () {
    test('maps PowerSync snake_case rows without Null cast failures', () {
      final counter = CounterRepository.counterFromRow({
        'id': 'counter-1',
        'project_id': 'project-1',
        'label': 'Rows / rounds',
        'current_count': 12,
        'max_count': null,
      });

      expect(counter.id, 'counter-1');
      expect(counter.projectId, 'project-1');
      expect(counter.label, 'Rows / rounds');
      expect(counter.currentCount, 12);
      expect(counter.maxCount, isNull);
    });

    test('uses a beta-safe label fallback for legacy rows', () {
      final counter = CounterRepository.counterFromRow({
        'id': 'counter-2',
        'project_id': 'project-1',
        'label': null,
        'current_count': null,
        'max_count': 24,
      });

      expect(counter.label, 'Counter');
      expect(counter.currentCount, 0);
      expect(counter.maxCount, 24);
    });
  });
}
