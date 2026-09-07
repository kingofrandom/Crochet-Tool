import 'package:powersync/powersync.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String demoUserId = 'beta-demo-user';
const String _demoSeededKey = 'yarn_barf_demo_seeded_v1';
const String _demoFixtureTimestamp = '2026-06-01T10:00:00.000';

const List<String> demoPatternIds = [
  'demo-pattern-market-tote',
  'demo-pattern-campfire-cardigan',
  'demo-pattern-mini-whale',
];

const List<String> demoYarnStashIds = [
  'demo-yarn-coastal-cotton',
  'demo-yarn-hearth-wool',
  'demo-yarn-sock-mini',
];

const List<String> demoProjectIds = [
  'demo-project-market-tote',
  'demo-project-saturday-market-tote',
];

const List<String> demoCounterIds = [
  'demo-counter-tote-round',
  'demo-counter-tote-handle',
  'demo-counter-saturday-body',
  'demo-counter-saturday-handle',
];

const List<String> _legacyDemoProjectIds = [
  'demo-project-cardigan',
  'demo-project-whale',
];

const List<String> _legacyDemoCounterIds = [
  'demo-counter-cardigan-body',
  'demo-counter-cardigan-sleeve',
];

const List<List<Object>> demoCounterSeedRows = [
  [
    'demo-counter-tote-round',
    'demo-project-market-tote',
    'Body rounds',
    18,
    34
  ],
  [
    'demo-counter-tote-handle',
    'demo-project-market-tote',
    'Handle rows',
    0,
    12
  ],
  [
    'demo-counter-saturday-body',
    'demo-project-saturday-market-tote',
    'Body rows',
    7,
    34,
  ],
  [
    'demo-counter-saturday-handle',
    'demo-project-saturday-market-tote',
    'Handle rows',
    0,
    12,
  ],
];

Future<void> seedDemoData(PowerSyncDatabase db) async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool(_demoSeededKey) ?? false) {
    return;
  }

  await _seedPatterns(db);
  await _seedYarnStash(db);
  await _seedProjects(db);
  await _seedCounters(db);

  await prefs.setBool(_demoSeededKey, true);
}

Future<void> resetAndSeedDemoData(PowerSyncDatabase db) async {
  final prefs = await SharedPreferences.getInstance();

  await _deleteRowsByIds(db, 'counters', demoCounterIds);
  await _deleteRowsByIds(db, 'counters', _legacyDemoCounterIds);
  await _deleteRowsByIds(db, 'projects', demoProjectIds);
  await _deleteRowsByIds(db, 'projects', _legacyDemoProjectIds);
  await _deleteRowsByIds(db, 'patterns', demoPatternIds);
  await _deleteRowsByIds(db, 'yarn_stash', demoYarnStashIds);

  await prefs.remove(_demoSeededKey);
  await _seedPatterns(db);
  await _seedYarnStash(db);
  await _seedProjects(db);
  await _seedCounters(db);
  await prefs.setBool(_demoSeededKey, true);
}

Future<void> _deleteRowsByIds(
  PowerSyncDatabase db,
  String table,
  List<String> ids,
) async {
  for (final id in ids) {
    await db.execute('DELETE FROM $table WHERE id = ?', [id]);
  }
}

Future<void> _seedPatterns(PowerSyncDatabase db) async {
  const now = _demoFixtureTimestamp;
  final rows = [
    [
      'demo-pattern-market-tote',
      demoUserId,
      'Saturday Market Tote',
      'My Stitch Addiction Demo',
      'beginner',
      'bag',
      null,
      null,
      null,
      'Fast cotton tote with a simple repeat. Good first demo pattern because it turns stash yarn into a practical finished object.',
      0,
      now,
      now,
    ],
    [
      'demo-pattern-campfire-cardigan',
      demoUserId,
      'Campfire Cardigan',
      'My Stitch Addiction Demo',
      'intermediate',
      'garment',
      null,
      null,
      null,
      'Chunky wearable project with sleeve and body counters. Shows why project notes matter when work pauses between sessions.',
      0,
      now,
      now,
    ],
    [
      'demo-pattern-mini-whale',
      demoUserId,
      'Pocket Whale',
      'My Stitch Addiction Demo',
      'beginner',
      'amigurumi',
      null,
      null,
      null,
      'Small amigurumi pattern for showing quick project setup and leftover yarn matching.',
      0,
      now,
      now,
    ],
  ];

  for (final row in rows) {
    await db.execute(
      'INSERT OR REPLACE INTO patterns (id, user_id, title, designer, difficulty, category, pattern_url, pattern_file_path, photo_url, notes, is_public, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      row,
    );
  }
}

Future<void> _seedYarnStash(PowerSyncDatabase db) async {
  const now = _demoFixtureTimestamp;
  final rows = [
    [
      'demo-yarn-coastal-cotton',
      demoUserId,
      'Coastal Cotton DK',
      'Sea Glass',
      'A17',
      3.0,
      'DK',
      null,
      'Reserved for the Saturday Market Tote. Soft enough for handles, sturdy enough for daily use.',
      'Local yarn shop',
      28.50,
      '2026-05-11',
      690.0,
      '100% cotton',
      now,
      now,
    ],
    [
      'demo-yarn-hearth-wool',
      demoUserId,
      'Hearth Wool Bulky',
      'Rust Ember',
      'B42',
      5.0,
      'Bulky',
      null,
      'Candidate yarn for the Campfire Cardigan. Check gauge before committing sleeves.',
      'Stash',
      null,
      null,
      545.0,
      '80% wool, 20% alpaca',
      now,
      now,
    ],
    [
      'demo-yarn-sock-mini',
      demoUserId,
      'Sock Mini',
      'Blueberry',
      null,
      1.0,
      'Fingering',
      null,
      'Leftover mini skein, enough for eyes/fins on small amigurumi.',
      'Fiber festival',
      6.00,
      '2026-04-20',
      92.0,
      '75% wool, 25% nylon',
      now,
      now,
    ],
  ];

  for (final row in rows) {
    await db.execute(
      'INSERT OR REPLACE INTO yarn_stash (id, user_id, brand, colorway, dye_lot, quantity, weight, photo_url, notes, purchase_location, purchase_price, purchase_date, yardage, fiber_content, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      row,
    );
  }
}

Future<void> _seedProjects(PowerSyncDatabase db) async {
  final rows = [
    [
      'demo-project-market-tote',
      demoUserId,
      'Sea Glass Market Tote',
      'wip',
      null,
      DateTime(2026, 5, 18).toIso8601String(),
      'Body is done through round 18. Next step: switch to handle setup and keep tension loose.',
      null,
      'Saturday Market Tote',
      'My Stitch Addiction Demo',
      'beginner',
    ],
    [
      'demo-project-saturday-market-tote',
      demoUserId,
      'Saturday Market Tote',
      'wip',
      null,
      DateTime(2026, 5, 20).toIso8601String(),
      'Second tote for the screenshot set. Body is started and handles are queued after the base grows.',
      null,
      'Saturday Market Tote',
      'My Stitch Addiction Demo',
      'beginner',
    ],
  ];

  for (final row in rows) {
    await db.execute(
      'INSERT OR REPLACE INTO projects (id, user_id, title, status, pattern_pdf_path, started_at, notes, completed_at, pattern_name, pattern_designer, difficulty) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      row,
    );
  }
}

Future<void> _seedCounters(PowerSyncDatabase db) async {
  for (final row in demoCounterSeedRows) {
    await db.execute(
      'INSERT OR REPLACE INTO counters (id, project_id, label, current_count, max_count) VALUES (?, ?, ?, ?, ?)',
      row,
    );
  }
}
