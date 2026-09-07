import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(effectiveUserIdProvider);
    final projectsAsync = ref.watch(projectListProvider(userId));
    final patternsAsync = ref.watch(patternListProvider(userId));
    final yarnStashAsync = ref.watch(yarnStashListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
      ),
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
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(projectListProvider(userId));
            ref.invalidate(patternListProvider(userId));
            ref.invalidate(yarnStashListProvider(userId));
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingLG,
              AppTheme.spacingLG,
              AppTheme.spacingLG,
              140,
            ),
            children: [
              projectsAsync.when(
                data: (projects) {
                  final activeProjects = projects
                      .where((project) => project.status == 'wip')
                      .toList();
                  final activeProject =
                      activeProjects.isEmpty ? null : activeProjects.first;
                  return _FocusCard(
                    activeProject: activeProject,
                  );
                },
                loading: () => const _LoadingCard(),
                error: (error, stack) => _InlineMessageCard(
                  title: 'Projects are not available right now',
                  body: '$error',
                ),
              ),
              const SizedBox(height: AppTheme.spacingXXL),
              Text(
                'At a glance',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingLG),
              LayoutBuilder(
                builder: (context, constraints) {
                  final useSingleColumn =
                      MediaQuery.textScalerOf(context).scale(1) >= 2.0 ||
                          constraints.maxWidth < 360;
                  final cards = [
                    _OverviewCard(
                      label: 'WIPs',
                      value: projectsAsync.when(
                        data: (projects) => projects
                            .where((project) => project.status == 'wip')
                            .length
                            .toString(),
                        loading: () => '...',
                        error: (_, __) => '0',
                      ),
                      icon: Icons.checkroom_outlined,
                      color: AppTheme.secondary,
                      onTap: () => context.go('/tabs?tab=0'),
                    ),
                    _OverviewCard(
                      label: 'Patterns',
                      value: patternsAsync.when(
                        data: (patterns) => patterns.length.toString(),
                        loading: () => '...',
                        error: (_, __) => '0',
                      ),
                      icon: Icons.pattern_outlined,
                      color: AppTheme.primary,
                      onTap: () => context.go('/tabs?tab=1'),
                    ),
                    _OverviewCard(
                      label: 'Stash',
                      value: yarnStashAsync.when(
                        data: (yarn) => yarn.length.toString(),
                        loading: () => '...',
                        error: (_, __) => '0',
                      ),
                      icon: Icons.inventory_2_outlined,
                      color: AppTheme.info,
                      onTap: () => context.go('/tabs?tab=3'),
                    ),
                  ];

                  if (useSingleColumn) {
                    return Column(
                      children: [
                        for (final card in cards) ...[
                          SizedBox(width: double.infinity, child: card),
                          if (card != cards.last)
                            const SizedBox(height: AppTheme.spacingMD),
                        ],
                      ],
                    );
                  }

                  return Row(
                    children: [
                      for (final card in cards) ...[
                        Expanded(child: card),
                        if (card != cards.last)
                          const SizedBox(width: AppTheme.spacingMD),
                      ],
                    ],
                  );
                },
              ),
              const SizedBox(height: AppTheme.spacingXXL),
              Text(
                'Quick add',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: AppTheme.spacingLG),
              Wrap(
                spacing: AppTheme.spacingMD,
                runSpacing: AppTheme.spacingMD,
                children: [
                  _QuickActionButton(
                    icon: Icons.add_circle_outline,
                    label: 'New project',
                    description: 'Start tracking a WIP in one minute.',
                    highlighted: true,
                    onTap: () => context.push('/projects/add'),
                  ),
                  _QuickActionButton(
                    icon: Icons.inventory_2_outlined,
                    label: 'Add yarn',
                    description: 'Capture enough stash info for later.',
                    onTap: () => context.push('/stash/add'),
                  ),
                  _QuickActionButton(
                    icon: Icons.pattern_outlined,
                    label: 'Browse patterns',
                    description: 'Filter saved patterns fast.',
                    onTap: () => context.go('/tabs?tab=1'),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingXXL),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent projects',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  TextButton(
                    onPressed: () => context.push('/projects'),
                    child: const Text('See all'),
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.spacingMD),
              projectsAsync.when(
                data: (projects) {
                  if (projects.isEmpty) {
                    return _InlineMessageCard(
                      title: 'No projects yet',
                      body:
                          'Create your first project so My Stitch Addiction can remember where you left off.',
                      actionLabel: 'Create project',
                      onAction: () => context.push('/projects/add'),
                    );
                  }

                  return Column(
                    children: projects
                        .take(3)
                        .map(
                          (project) => Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppTheme.spacingMD,
                            ),
                            child: _RecentProjectCard(
                              title: project.title,
                              subtitle: _projectSubtitle(project),
                              status: project.status,
                              onTap: () =>
                                  context.push('/projects/${project.id}'),
                            ),
                          ),
                        )
                        .toList(),
                  );
                },
                loading: () => const _LoadingCard(),
                error: (error, stack) => _InlineMessageCard(
                  title: 'Recent projects could not load',
                  body: '$error',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _projectSubtitle(dynamic project) {
    if (project.patternName != null && project.patternName!.isNotEmpty) {
      return project.patternName!;
    }
    return project.status == 'wip'
        ? 'Ready to keep making'
        : 'Saved in projects';
  }
}

class _FocusCard extends StatelessWidget {
  final dynamic activeProject;

  const _FocusCard({required this.activeProject});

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
            activeProject == null
                ? 'Ready when you are'
                : 'Pick up where you left off',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            activeProject == null
                ? 'Start one project and keep the screen calm while you make.'
                : activeProject.title,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          if (activeProject?.patternName != null &&
              activeProject.patternName!.isNotEmpty) ...[
            const SizedBox(height: AppTheme.spacingSM),
            Text(
              activeProject.patternName!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
          const SizedBox(height: AppTheme.spacingLG),
          Wrap(
            spacing: AppTheme.spacingMD,
            runSpacing: AppTheme.spacingMD,
            children: [
              ElevatedButton.icon(
                onPressed: () {
                  if (activeProject == null) {
                    context.push('/projects/add');
                    return;
                  }
                  context.push('/projects/${activeProject.id}');
                },
                icon:
                    Icon(activeProject == null ? Icons.add : Icons.play_arrow),
                label: Text(activeProject == null
                    ? 'Create project'
                    : 'Continue making'),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/tabs?tab=1'),
                icon: const Icon(Icons.pattern_outlined),
                label: Text(activeProject == null
                    ? 'Browse patterns'
                    : 'Open patterns'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _OverviewCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.shadowLG,
        ),
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingSM),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppTheme.radiusSM),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(height: AppTheme.spacingMD),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingXS),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String description;
  final bool highlighted;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.description,
    this.highlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardDecoration = highlighted
        ? BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFFFFBFF),
                Color(0xFFF3E6FA),
              ],
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            border: Border.all(color: AppTheme.primary, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withValues(alpha: 0.28),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          )
        : BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            boxShadow: AppTheme.shadowLG,
          );
    final iconBackground = highlighted
        ? AppTheme.primary.withValues(alpha: 0.24)
        : AppTheme.surfacePurple;
    final iconColor = highlighted ? AppTheme.primaryDark : AppTheme.primary;

    return SizedBox(
      width: MediaQuery.of(context).size.width > 480
          ? 220
          : MediaQuery.of(context).size.width - (AppTheme.spacingLG * 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: Container(
          decoration: cardDecoration,
          padding: const EdgeInsets.all(AppTheme.spacingLG),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingSM),
                decoration: BoxDecoration(
                  color: iconBackground,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Icon(icon, color: iconColor),
              ),
              const SizedBox(width: AppTheme.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentProjectCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String status;
  final VoidCallback onTap;

  const _RecentProjectCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.shadowLG,
        ),
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.surfacePurple,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: Icon(
                status == 'finished'
                    ? Icons.check_circle_outline
                    : Icons.work_outline,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(width: AppTheme.spacingLG),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
            _StatusPill(status: status),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    final label = switch (status) {
      'wip' => 'WIP',
      'finished' => 'Finished',
      'hibernating' => 'Paused',
      _ => status,
    };

    final color = switch (status) {
      'wip' => AppTheme.secondary,
      'finished' => AppTheme.success,
      'hibernating' => AppTheme.warning,
      _ => AppTheme.textMuted,
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMD,
        vertical: AppTheme.spacingSM,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _InlineMessageCard extends StatelessWidget {
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _InlineMessageCard({
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.shadowLG,
      ),
      padding: const EdgeInsets.all(AppTheme.spacingXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            body,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: AppTheme.spacingLG),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.shadowLG,
      ),
      alignment: Alignment.center,
      child: const CircularProgressIndicator(),
    );
  }
}
