import 'package:crochet_tool/core/demo/demo_seed_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('RC demo seed fixture', () {
    test('keeps screenshot fixture ids deterministic', () {
      expect(demoProjectIds, [
        'demo-project-market-tote',
        'demo-project-saturday-market-tote',
      ]);
      expect(demoPatternIds, hasLength(3));
      expect(demoYarnStashIds, hasLength(3));
    });

    test('exposes resettable counter rows for screenshot progress', () {
      expect(demoCounterIds, [
        'demo-counter-tote-round',
        'demo-counter-tote-handle',
        'demo-counter-saturday-body',
        'demo-counter-saturday-handle',
      ]);
      expect(
          demoCounterSeedRows,
          contains(equals([
            'demo-counter-tote-round',
            'demo-project-market-tote',
            'Body rounds',
            18,
            34,
          ])));
      expect(
          demoCounterSeedRows,
          contains(equals([
            'demo-counter-tote-handle',
            'demo-project-market-tote',
            'Handle rows',
            0,
            12,
          ])));
    });
  });
}
