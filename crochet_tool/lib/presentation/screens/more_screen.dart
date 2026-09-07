import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        children: [
          Text(
            'Beta utilities',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'These tools stay out of the main beta promise so projects, patterns, and stash remain the fastest paths.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          _MoreActionTile(
            icon: Icons.fact_check_outlined,
            title: 'Beta test guide',
            subtitle:
                'Run the stash, project, pattern, and making-progress tasks with testers.',
            onTap: () => context.push('/beta-guide'),
          ),
          const SizedBox(height: AppTheme.spacingMD),
          _MoreActionTile(
            icon: Icons.record_voice_over_outlined,
            title: 'Beta feedback capture',
            subtitle:
                'Use a focused interview script to validate retention and Pro intent.',
            onTap: () => context.push('/beta-feedback'),
          ),
          const SizedBox(height: AppTheme.spacingMD),
          _MoreActionTile(
            icon: Icons.workspace_premium_outlined,
            title: 'Subscription readiness',
            subtitle: 'Validate Pro value without enabling a beta paywall yet.',
            onTap: () => context.push('/subscription-readiness'),
          ),
          const SizedBox(height: AppTheme.spacingMD),
          _MoreActionTile(
            icon: Icons.queue_outlined,
            title: 'Queue',
            subtitle: 'Review patterns or projects saved for later.',
            onTap: () => context.push('/queue'),
          ),
          const SizedBox(height: AppTheme.spacingMD),
          _MoreActionTile(
            icon: Icons.shopping_bag_outlined,
            title: 'Shopping List',
            subtitle: 'Keep supply planning secondary to the maker loop.',
            onTap: () => context.push('/shopping-list'),
          ),
          const SizedBox(height: AppTheme.spacingMD),
          _MoreActionTile(
            icon: Icons.lock_outline,
            title: 'Import Pattern',
            subtitle:
                'Gated for beta until URL and Ravelry import are reliable.',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Pattern import is gated for the beta. Add patterns manually for now.',
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppTheme.spacingMD),
          const _BetaScopeCard(),
        ],
      ),
    );
  }
}

class _MoreActionTile extends StatelessWidget {
  const _MoreActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: ListTile(
        minVerticalPadding: AppTheme.spacingMD,
        leading: Icon(icon, color: AppTheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class _BetaScopeCard extends StatelessWidget {
  const _BetaScopeCard();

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
                const Icon(Icons.tune_outlined, color: AppTheme.primary),
                const SizedBox(width: AppTheme.spacingSM),
                Text(
                  'Beta scope',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.spacingSM),
            Text(
              'The internal beta is focused on stash, projects, saved patterns, and making progress.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
