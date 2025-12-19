import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Get userId from auth provider, fallback to temp for demo
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? 'temp-user-id';
    final projectsAsync = ref.watch(projectListProvider(userId));
    final yarnStashAsync = ref.watch(yarnStashListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: AppTheme.spacingLG),
            decoration: BoxDecoration(
              color: AppTheme.surfacePurple,
              borderRadius: BorderRadius.circular(AppTheme.radiusMD),
            ),
            child: IconButton(
              icon: const Icon(Icons.queue_music_outlined),
              tooltip: 'My Queue',
              onPressed: () => context.push('/queue'),
              color: AppTheme.primary,
            ),
          ),
        ],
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
            // Trigger refresh of providers
            ref.invalidate(projectListProvider(userId));
            ref.invalidate(yarnStashListProvider(userId));
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppTheme.spacingLG),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Welcome Section with Gradient Card
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppTheme.cardGradientStart,
                        AppTheme.cardGradientEnd,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    boxShadow: AppTheme.shadowMD,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.spacingXL),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back!',
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: AppTheme.spacingSM),
                        Text(
                          'Ready to continue your crochet journey?',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppTheme.textSecondary,
                                  ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXXL),

                // Quick Stats
                Text(
                  'Overview',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppTheme.spacingLG),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.inventory_2_outlined,
                        label: 'Yarn Stash',
                        value: yarnStashAsync.when(
                          data: (list) => list.length.toString(),
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        color: AppTheme.primary,
                        onTap: () => context.go('/tabs?tab=4'), // Stash tab
                      ),
                    ),
                    const SizedBox(width: AppTheme.spacingMD),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.work_outline,
                        label: 'Projects',
                        value: projectsAsync.when(
                          data: (list) => list.length.toString(),
                          loading: () => '...',
                          error: (_, __) => '0',
                        ),
                        color: AppTheme.secondary,
                        onTap: () => context.push('/projects'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingXXL),

                // Recent Projects Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Projects',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextButton(
                      onPressed: () => context.push('/projects'),
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingMD),
                projectsAsync.when(
                  data: (projects) {
                    if (projects.isEmpty) {
                      return _EmptyStateCard(
                        icon: Icons.work_outline,
                        message: 'No projects yet',
                        actionLabel: 'Create Project',
                        onAction: () => context.push('/projects/add'),
                      );
                    }
                    final recentProjects = projects.take(3).toList();
                    return Column(
                      children: recentProjects
                          .map((project) => _ProjectCard(
                                project: project,
                                onTap: () =>
                                    context.push('/projects/${project.id}'),
                              ))
                          .toList(),
                    );
                  },
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, stack) => Center(
                    child: Text('Error: $error'),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXXL),

                // Quick Actions
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppTheme.spacingLG),
                Wrap(
                  spacing: AppTheme.spacingMD,
                  runSpacing: AppTheme.spacingMD,
                  children: [
                    _QuickActionButton(
                      icon: Icons.auto_awesome_outlined,
                      label: 'Generate Pattern',
                      onTap: () => context.go('/tabs?tab=1'), // Generator tab
                    ),
                    _QuickActionButton(
                      icon: Icons.add_shopping_cart_outlined,
                      label: 'Shopping List',
                      onTap: () => context.go('/tabs?tab=3'), // Shopping tab
                    ),
                    _QuickActionButton(
                      icon: Icons.pattern_outlined,
                      label: 'My Patterns',
                      onTap: () => context.go('/tabs?tab=2'), // Patterns tab
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: InkWell(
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
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSM),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              Text(
                value,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: color,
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
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final dynamic project; // TODO: Use Project type
  final VoidCallback onTap;

  const _ProjectCard({required this.project, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: AppTheme.spacingMD),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: InkWell(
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
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.surfacePurple,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                ),
                child: const Icon(
                  Icons.work_outline,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: AppTheme.spacingLG),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title ?? 'Untitled Project',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      project.status ?? 'Unknown',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  const _EmptyStateCard({
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          boxShadow: AppTheme.shadowLG,
        ),
        padding: const EdgeInsets.all(AppTheme.spacingXXL),
        child: Column(
          children: [
            Icon(
              icon,
              size: 64,
              color: AppTheme.textMuted,
            ),
            const SizedBox(height: AppTheme.spacingMD),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: AppTheme.spacingLG),
            OutlinedButton(
              onPressed: onAction,
              child: Text(actionLabel),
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
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
            boxShadow: AppTheme.shadowMD,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingXL,
            vertical: AppTheme.spacingLG,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: AppTheme.primary, size: 20),
              const SizedBox(width: AppTheme.spacingSM),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
