import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class BetaQaScreen extends StatelessWidget {
  const BetaQaScreen({super.key});

  static const testerTasks = <_BetaTask>[
    _BetaTask(
      title: 'Create one real project',
      detail:
          'Add a current work-in-progress with its title, hook/needle, status, and any notes you would want tomorrow.',
    ),
    _BetaTask(
      title: 'Log three stash items',
      detail:
          'Capture yarn name, brand or dyer, weight, colorway, quantity, and location for yarn you actually own.',
    ),
    _BetaTask(
      title: 'Save or open a pattern',
      detail:
          'Add a manual pattern entry or open a saved pattern, then decide whether it has enough context to start making.',
    ),
    _BetaTask(
      title: 'Use making progress while crafting',
      detail:
          'Increment a row/round counter, add a note, leave the app, and come back to see if you can resume confidently.',
    ),
  ];

  static const screenshotFlow = <_BetaTask>[
    _BetaTask(
      title: '1. First-run beta promise',
      detail:
          'Capture the My Stitch Addiction Beta welcome screen with the project-first CTA visible. This proves the app opens on the narrow beta promise, not marketplace or community scope.',
    ),
    _BetaTask(
      title: '2. Project resume moment',
      detail:
          'Open a seeded or real project with notes/counters visible. Show that a tester can answer “where did I leave off?” from the screen.',
    ),
    _BetaTask(
      title: '3. Making progress',
      detail:
          'Capture a counter or progress state after one increment so the store/tester screenshot shows the app being used while crafting.',
    ),
    _BetaTask(
      title: '4. Stash confidence',
      detail:
          'Capture the stash list/detail with brand, weight, colorway, quantity, and location visible. Avoid personal addresses or private notes.',
    ),
    _BetaTask(
      title: '5. Feedback loop',
      detail:
          'Capture the Beta feedback screen only for internal tester instructions; do not use it as a public App Store screenshot.',
    ),
  ];

  static const interviewPrompts = <String>[
    'Where did the app help you avoid losing track of a project?',
    'Which capture step felt too slow while your hands were busy?',
    'What would need to be better before this replaced your current notes, counter, or spreadsheet?',
    'If this stayed focused on stash, projects, patterns, and progress, would you pay for Pro? Why or why not?',
  ];

  static const successSignals = <_Signal>[
    _Signal(
      label: 'Activation',
      detail:
          'Tester creates at least one project, one stash item, and one pattern entry without coaching.',
    ),
    _Signal(
      label: 'Resume value',
      detail:
          'Tester can reopen a project later and answer “where did I leave off?” from counters or notes.',
    ),
    _Signal(
      label: 'Replacement pull',
      detail:
          'Tester says what this could replace: paper notes, a generic counter, screenshots, or a spreadsheet.',
    ),
    _Signal(
      label: 'Pro signal',
      detail:
          'Tester names a concrete paid reason tied to unlimited projects/stash, better progress history, or offline pattern tools.',
    ),
  ];

  static const stopSignals = <String>[
    'Tester asks for marketplace, social feed, AI generation, or sync before the maker loop is useful.',
    'Tester cannot complete the four core tasks in one sitting without founder help.',
    'Tester keeps using another notes/counter tool because capture or resume is too slow.',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beta test guide'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        children: [
          Text(
            'Validate the maker loop',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'Ask testers to use My Stitch Addiction for the real solo-maker jobs in this beta: stash, projects, patterns, and making progress. Do not promise marketplace, community, AI, or broad sync features in this round.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          Text(
            'Tester tasks',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          for (final task in testerTasks) ...[
            _TaskCard(task: task),
            const SizedBox(height: AppTheme.spacingMD),
          ],
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'Demo screenshot flow',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'Use seeded demo data or sanitized real projects. Do not show secrets, private tester contact info, paid pattern PDFs, Apple signing details, or production connection strings.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          for (final task in screenshotFlow) ...[
            _TaskCard(task: task),
            const SizedBox(height: AppTheme.spacingMD),
          ],
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'Interview prompts',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          for (final prompt in interviewPrompts) ...[
            _PromptTile(prompt: prompt),
            const SizedBox(height: AppTheme.spacingSM),
          ],
          const SizedBox(height: AppTheme.spacingLG),
          Text(
            'Pass/fail signals',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          for (final signal in successSignals) ...[
            _SignalTile(signal: signal),
            const SizedBox(height: AppTheme.spacingSM),
          ],
          const SizedBox(height: AppTheme.spacingMD),
          const _StopSignalsCard(signals: stopSignals),
        ],
      ),
    );
  }
}

class _BetaTask {
  const _BetaTask({required this.title, required this.detail});

  final String title;
  final String detail;
}

class _Signal {
  const _Signal({required this.label, required this.detail});

  final String label;
  final String detail;
}

class _TaskCard extends StatelessWidget {
  const _TaskCard({required this.task});

  final _BetaTask task;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppTheme.surfaceGlassStrong,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle_outline, color: AppTheme.primary),
            const SizedBox(width: AppTheme.spacingMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  Text(
                    task.detail,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromptTile extends StatelessWidget {
  const _PromptTile({required this.prompt});

  final String prompt;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMD),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Text(prompt),
    );
  }
}

class _SignalTile extends StatelessWidget {
  const _SignalTile({required this.signal});

  final _Signal signal;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMD),
      decoration: BoxDecoration(
        color: AppTheme.surfaceGlassStrong,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.analytics_outlined, color: AppTheme.primary),
          const SizedBox(width: AppTheme.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  signal.label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppTheme.spacingXS),
                Text(
                  signal.detail,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StopSignalsCard extends StatelessWidget {
  const _StopSignalsCard({required this.signals});

  final List<String> signals;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppTheme.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Stop and fix before recruiting more testers',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingSM),
            for (final signal in signals) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•'),
                  const SizedBox(width: AppTheme.spacingSM),
                  Expanded(
                    child: Text(
                      signal,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingXS),
            ],
          ],
        ),
      ),
    );
  }
}
