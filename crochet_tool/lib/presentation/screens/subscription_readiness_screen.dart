import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

class SubscriptionReadinessScreen extends StatelessWidget {
  const SubscriptionReadinessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription readiness'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        children: const [
          _SubscriptionHeroCard(),
          SizedBox(height: AppTheme.spacingLG),
          _SectionCard(
            icon: Icons.verified_user_outlined,
            title: 'Beta promise',
            body:
                'My Stitch Addiction should earn trust before it asks makers to pay. The beta stays focused on saving patterns, starting projects, tracking rows, logging stash, and finding the next step quickly.',
          ),
          SizedBox(height: AppTheme.spacingMD),
          _SectionCard(
            icon: Icons.workspace_premium_outlined,
            title: 'Likely Pro value',
            body:
                'Subscription value should come from deeper project history, unlimited stash and pattern organization, advanced making tools, offline access, and calm beta-tested workflows — not ads, scraping, or designer-risky shortcuts.',
          ),
          SizedBox(height: AppTheme.spacingMD),
          _SectionCard(
            icon: Icons.pause_circle_outline,
            title: 'RC gate',
            body:
                'Do not enable checkout, trials, app-store paywalls, or hard usage limits until the solo-maker loop is stable and testers say they would pay to keep using it.',
          ),
          SizedBox(height: AppTheme.spacingLG),
          _ValidationChecklistCard(),
        ],
      ),
    );
  }
}

class _SubscriptionHeroCard extends StatelessWidget {
  const _SubscriptionHeroCard();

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
            const Icon(Icons.favorite_border,
                color: AppTheme.primary, size: 32),
            const SizedBox(height: AppTheme.spacingMD),
            Text(
              'Validate willingness to pay without interrupting makers',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingSM),
            Text(
              'This is an internal beta guardrail, not a live paywall. It keeps Product, Growth, and Engineering aligned on what must be true before monetization ships.',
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppTheme.primary),
            const SizedBox(width: AppTheme.spacingMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondary,
                          height: 1.35,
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

class _ValidationChecklistCard extends StatelessWidget {
  const _ValidationChecklistCard();

  @override
  Widget build(BuildContext context) {
    const items = [
      'Tester creates a project and returns to it at least twice in one week.',
      'Tester uses a counter or note to answer “where did I leave off?”',
      'Tester logs enough stash or pattern data to say the app is worth keeping.',
      'Tester can name one Pro feature they would pay for after the free beta.',
    ];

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
              'Revenue validation checklist',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingMD),
            for (final item in items) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppTheme.success,
                    size: 20,
                  ),
                  const SizedBox(width: AppTheme.spacingSM),
                  Expanded(child: Text(item)),
                ],
              ),
              if (item != items.last)
                const SizedBox(height: AppTheme.spacingSM),
            ],
          ],
        ),
      ),
    );
  }
}
