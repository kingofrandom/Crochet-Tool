import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class BetaFeedbackScreen extends StatelessWidget {
  const BetaFeedbackScreen({super.key});

  static const checkInQuestions = <_FeedbackQuestion>[
    _FeedbackQuestion(
      prompt: 'What project did you track today?',
      helper:
          'Listen for a real WIP, not a hypothetical pattern browsing session.',
    ),
    _FeedbackQuestion(
      prompt: 'Where did My Stitch Addiction help you pick back up?',
      helper:
          'Look for counters, notes, project status, or pattern context doing useful memory work.',
    ),
    _FeedbackQuestion(
      prompt: 'What felt slow while your hands were busy?',
      helper:
          'Capture friction in adding notes, incrementing counters, finding projects, or adding stash.',
    ),
    _FeedbackQuestion(
      prompt: 'What would you miss if the beta disappeared tomorrow?',
      helper:
          'Strong answers indicate retention; weak answers show what must improve before RC.',
    ),
    _FeedbackQuestion(
      prompt: 'What Pro feature would you pay for after the free beta?',
      helper:
          'Keep this tied to projects, stash, patterns, progress history, and offline making tools.',
    ),
    _FeedbackQuestion(
      prompt:
          'Which screen should we screenshot to explain the beta in one glance?',
      helper:
          'Capture the tester’s recommended screenshot moment: beta welcome, project detail, making mode/counter, pattern detail, or stash list.',
    ),
  ];

  static const decisionSignals = <_SignalGroup>[
    _SignalGroup(
      label: 'Green-light signal',
      icon: Icons.thumb_up_alt_outlined,
      color: AppTheme.success,
      bullets: [
        'Tester returns to the same project later without coaching.',
        'Tester uses a counter or note to answer “where did I leave off?”',
        'Tester names a paid reason connected to unlimited tracking, history, or offline tools.',
      ],
    ),
    _SignalGroup(
      label: 'Fix-before-RC signal',
      icon: Icons.build_circle_outlined,
      color: AppTheme.warning,
      bullets: [
        'Tester cannot find the next project or pattern quickly.',
        'Counter or note capture feels too fiddly during actual making.',
        'Tester still needs screenshots, paper notes, or a separate row counter for the same WIP.',
      ],
    ),
    _SignalGroup(
      label: 'Do-not-expand signal',
      icon: Icons.do_not_disturb_on_outlined,
      color: AppTheme.error,
      bullets: [
        'Tester asks for marketplace, social, AI, or broad sync before the solo-maker loop works.',
        'Tester would only pay for community features not included in this beta.',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beta feedback capture'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        children: [
          const _HeroCard(),
          const SizedBox(height: AppTheme.spacingLG),
          Text(
            'Five-minute check-in and screenshot prompt',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          for (final question in checkInQuestions) ...[
            _QuestionCard(question: question),
            const SizedBox(height: AppTheme.spacingMD),
          ],
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'How to score the conversation',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          for (final signal in decisionSignals) ...[
            _SignalCard(signal: signal),
            const SizedBox(height: AppTheme.spacingMD),
          ],
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'Demo screenshot flow',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          const _ScreenshotFlowCard(),
        ],
      ),
    );
  }
}

class _FeedbackQuestion {
  const _FeedbackQuestion({required this.prompt, required this.helper});

  final String prompt;
  final String helper;
}

class _SignalGroup {
  const _SignalGroup({
    required this.label,
    required this.icon,
    required this.color,
    required this.bullets,
  });

  final String label;
  final IconData icon;
  final Color color;
  final List<String> bullets;
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppTheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.record_voice_over_outlined,
                color: AppTheme.primary, size: 32),
            const SizedBox(height: AppTheme.spacingMD),
            Text(
              'Validate retention before adding roadmap weight',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingSM),
            Text(
              'Use this script after a tester has tried projects, stash, patterns, counters, and notes. Keep the conversation grounded in the current beta promise.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.4,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.question});

  final _FeedbackQuestion question;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              question.prompt,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingXS),
            Text(
              question.helper,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                    height: 1.35,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignalCard extends StatelessWidget {
  const _SignalCard({required this.signal});

  final _SignalGroup signal;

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
            Row(
              children: [
                Icon(signal.icon, color: signal.color),
                const SizedBox(width: AppTheme.spacingSM),
                Expanded(
                  child: Text(
                    signal.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingMD),
            for (final bullet in signal.bullets) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(Icons.circle, size: 8, color: signal.color),
                  ),
                  const SizedBox(width: AppTheme.spacingSM),
                  Expanded(child: Text(bullet)),
                ],
              ),
              if (bullet != signal.bullets.last)
                const SizedBox(height: AppTheme.spacingSM),
            ],
          ],
        ),
      ),
    );
  }
}

class _ScreenshotFlowCard extends StatelessWidget {
  const _ScreenshotFlowCard();

  static const steps = [
    'Open the beta welcome screen and capture the “Track a project” positioning.',
    'Open a seeded or tester-created project and capture project status, notes, and counters.',
    'Open the pattern detail/making view and capture readable instructions or row progress.',
    'Open stash and capture a real yarn entry with brand, weight, quantity, and color.',
    'Do not capture secrets, account emails, backend URLs, signing data, or personal tester details.',
  ];

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: AppTheme.primary.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Capture only the solo-maker loop',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingMD),
            for (final step in steps) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppTheme.primary,
                    size: 18,
                  ),
                  const SizedBox(width: AppTheme.spacingSM),
                  Expanded(
                    child: Text(
                      step,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                            height: 1.35,
                          ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingSM),
            ],
          ],
        ),
      ),
    );
  }
}
