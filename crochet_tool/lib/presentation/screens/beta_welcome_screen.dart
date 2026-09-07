import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/user_context_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class BetaWelcomeScreen extends ConsumerWidget {
  const BetaWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userContext = ref.watch(appUserContextProvider);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.background,
              AppTheme.backgroundGradientStart,
              AppTheme.backgroundGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(AppTheme.spacingXXL),
            children: [
              Text(
                'My Stitch Addiction Beta',
                style: Theme.of(context).textTheme.displayLarge,
              ),
              const SizedBox(height: AppTheme.spacingSM),
              Text(
                userContext.isDemoMode
                    ? 'Demo mode keeps this session local so you can test the maker loop safely.'
                    : 'You are in. Start with one useful step and get back to making quickly.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
              ),
              const SizedBox(height: AppTheme.spacingXXL),
              _PrimaryActionCard(
                title: 'Track a project',
                body:
                    'Start the beta where retention lives: active work, counters, and progress.',
                buttonLabel: 'Open projects',
                onPressed: () => context.go('/tabs?tab=0'),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              _SecondaryActionCard(
                icon: Icons.fact_check_outlined,
                title: 'Beta checklist',
                body:
                    'See tester tasks, feedback prompts, and the demo screenshot flow for this RC.',
                onTap: () => context.go('/beta-guide'),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              Text(
                'Or start somewhere else',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.spacingMD),
              _SecondaryActionCard(
                icon: Icons.inventory_2_outlined,
                title: 'Add stash',
                body:
                    'Log the yarn you already own before you start a pattern.',
                onTap: () => context.go('/tabs?tab=3'),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              _SecondaryActionCard(
                icon: Icons.pattern_outlined,
                title: 'Browse patterns',
                body: 'Review saved patterns and decide what to make next.',
                onTap: () => context.go('/tabs?tab=1'),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              Text(
                'Beta release-candidate flow',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppTheme.spacingMD),
              _SecondaryActionCard(
                icon: Icons.photo_camera_outlined,
                title: 'Capture demo screenshots',
                body:
                    'Use demo mode to show the welcome screen, project dashboard, pattern detail/making mode, and stash list without exposing real tester data.',
                onTap: () => context.go('/tabs?tab=0'),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              _SecondaryActionCard(
                icon: Icons.fact_check_outlined,
                title: 'Open tester task guide',
                body:
                    'Run the four beta tasks: create a project, log stash, open a pattern, and resume progress.',
                onTap: () => context.go('/beta-guide'),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              _SecondaryActionCard(
                icon: Icons.chat_bubble_outline,
                title: 'Open feedback script',
                body:
                    'Capture whether My Stitch Addiction helped a maker remember what to do next.',
                onTap: () => context.go('/beta-feedback'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrimaryActionCard extends StatelessWidget {
  const _PrimaryActionCard({
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String body;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.cardGradientStart,
            AppTheme.cardGradientEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: AppTheme.shadowMD,
      ),
      padding: const EdgeInsets.all(AppTheme.spacingXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingXL),
          ElevatedButton(
            onPressed: onPressed,
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}

class _SecondaryActionCard extends StatelessWidget {
  const _SecondaryActionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusXL),
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        decoration: BoxDecoration(
          color: AppTheme.surfaceGlassStrong,
          borderRadius: BorderRadius.circular(AppTheme.radiusXL),
          border: Border.all(
            color: AppTheme.borderLight,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primary),
            const SizedBox(width: AppTheme.spacingMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  Text(
                    body,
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
