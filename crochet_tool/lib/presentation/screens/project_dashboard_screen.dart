import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';

class ProjectDashboardScreen extends ConsumerStatefulWidget {
  const ProjectDashboardScreen({super.key});

  @override
  ConsumerState<ProjectDashboardScreen> createState() =>
      _ProjectDashboardScreenState();
}

class _ProjectDashboardScreenState
    extends ConsumerState<ProjectDashboardScreen> {
  String _selectedFilter = 'all';

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(effectiveUserIdProvider);
    final projectsAsync = ref.watch(projectListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppTheme.spacingLG),
            child: IconButton.filledTonal(
              onPressed: () => context.push('/projects/add'),
              icon: const Icon(Icons.add),
              tooltip: 'New project',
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
        child: projectsAsync.when(
          data: (projects) {
            if (projects.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(AppTheme.spacingLG),
                children: [
                  const _ProjectsHeroCard(
                    wipCount: 0,
                    finishedCount: 0,
                    pausedCount: 0,
                  ),
                  const SizedBox(height: AppTheme.spacingXXL),
                  _ProjectsEmptyState(
                    onCreateProject: () => context.push('/projects/add'),
                    onBrowsePatterns: () => context.go('/tabs?tab=1'),
                  ),
                ],
              );
            }

            final filteredProjects = _applyFilter(projects);
            final wipCount =
                projects.where((project) => project.status == 'wip').length;
            final finishedCount = projects
                .where((project) => project.status == 'finished')
                .length;
            final pausedCount = projects
                .where((project) => project.status == 'hibernating')
                .length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.spacingLG,
                AppTheme.spacingLG,
                AppTheme.spacingLG,
                AppTheme.spacingXXXL,
              ),
              children: [
                _ProjectsHeroCard(
                  wipCount: wipCount,
                  finishedCount: finishedCount,
                  pausedCount: pausedCount,
                ),
                const SizedBox(height: AppTheme.spacingXL),
                Wrap(
                  spacing: AppTheme.spacingSM,
                  runSpacing: AppTheme.spacingSM,
                  children: [
                    _FilterChip(
                      label: 'All',
                      selected: _selectedFilter == 'all',
                      onTap: () => setState(() => _selectedFilter = 'all'),
                    ),
                    _FilterChip(
                      label: 'Active',
                      selected: _selectedFilter == 'wip',
                      onTap: () => setState(() => _selectedFilter = 'wip'),
                    ),
                    _FilterChip(
                      label: 'Paused',
                      selected: _selectedFilter == 'hibernating',
                      onTap: () =>
                          setState(() => _selectedFilter = 'hibernating'),
                    ),
                    _FilterChip(
                      label: 'Finished',
                      selected: _selectedFilter == 'finished',
                      onTap: () => setState(() => _selectedFilter = 'finished'),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingLG),
                if (filteredProjects.isEmpty)
                  const _NoProjectsForFilterState()
                else
                  ...filteredProjects.map(
                    (project) => Padding(
                      padding:
                          const EdgeInsets.only(bottom: AppTheme.spacingMD),
                      child: _ProjectCard(
                        project: project,
                        onTap: () => context.push('/projects/${project.id}'),
                      ),
                    ),
                  ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.spacingLG),
              child: Text('Error: $error'),
            ),
          ),
        ),
      ),
    );
  }

  List<dynamic> _applyFilter(List<dynamic> projects) {
    if (_selectedFilter == 'all') {
      return projects;
    }

    return projects
        .where((project) => project.status == _selectedFilter)
        .toList();
  }
}

class _ProjectsHeroCard extends StatelessWidget {
  final int wipCount;
  final int finishedCount;
  final int pausedCount;

  const _ProjectsHeroCard({
    required this.wipCount,
    required this.finishedCount,
    required this.pausedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: AppTheme.shadowLG,
      ),
      padding: const EdgeInsets.all(AppTheme.spacingXXL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Keep one clear list of what you are making.',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'Active projects stay easy to reopen, paused work stays out of the way, and finished pieces are still there when you want to reference them.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingLG),
          Wrap(
            spacing: AppTheme.spacingMD,
            runSpacing: AppTheme.spacingMD,
            children: [
              _CountPill(label: 'Active', count: wipCount),
              _CountPill(label: 'Paused', count: pausedCount),
              _CountPill(label: 'Finished', count: finishedCount),
            ],
          ),
        ],
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  final String label;
  final int count;

  const _CountPill({
    required this.label,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingLG,
        vertical: AppTheme.spacingMD,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
      ),
      child: Text(
        '$count $label',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: selected ? AppTheme.textPrimary : AppTheme.textSecondary,
            fontWeight: FontWeight.w600,
          ),
      selectedColor: AppTheme.primaryLight,
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
      ),
      side: const BorderSide(color: AppTheme.border),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingSM,
        vertical: AppTheme.spacingSM,
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final dynamic project;
  final VoidCallback onTap;

  const _ProjectCard({
    required this.project,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusText = switch (project.status) {
      'wip' => 'Active',
      'hibernating' => 'Paused',
      'finished' => 'Finished',
      _ => project.status,
    };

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
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppTheme.surfacePurple,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: const Icon(
                Icons.work_outline,
                color: AppTheme.primary,
                size: 28,
              ),
            ),
            const SizedBox(width: AppTheme.spacingLG),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: AppTheme.spacingXS),
                  if (project.patternName != null &&
                      project.patternName!.isNotEmpty)
                    Text(
                      project.patternName!,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    )
                  else
                    Text(
                      'Started ${_formatDate(project.startedAt)}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  if (project.notes != null && project.notes!.isNotEmpty) ...[
                    const SizedBox(height: AppTheme.spacingSM),
                    Text(
                      project.notes!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppTheme.spacingMD),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingMD,
                    vertical: AppTheme.spacingSM,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor(project.status).withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                  ),
                  child: Text(
                    statusText,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLG),
                const Icon(
                  Icons.chevron_right,
                  color: AppTheme.textMuted,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static Color _statusColor(String status) {
    return switch (status) {
      'wip' => AppTheme.secondary,
      'hibernating' => AppTheme.warning,
      'finished' => AppTheme.success,
      _ => AppTheme.textMuted,
    };
  }

  static String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}

class _ProjectsEmptyState extends StatelessWidget {
  final VoidCallback onCreateProject;
  final VoidCallback onBrowsePatterns;

  const _ProjectsEmptyState({
    required this.onCreateProject,
    required this.onBrowsePatterns,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusXL),
        boxShadow: AppTheme.shadowLG,
      ),
      padding: const EdgeInsets.all(AppTheme.spacingXXL),
      child: Column(
        children: [
          const Icon(
            Icons.work_outline,
            size: 56,
            color: AppTheme.primary,
          ),
          const SizedBox(height: AppTheme.spacingLG),
          Text(
            'No projects yet',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          Text(
            'Start with one active project. You can add yarn, notes, and counters as you go.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                ),
          ),
          const SizedBox(height: AppTheme.spacingLG),
          ElevatedButton(
            onPressed: onCreateProject,
            child: const Text('Create project'),
          ),
          const SizedBox(height: AppTheme.spacingSM),
          OutlinedButton(
            onPressed: onBrowsePatterns,
            child: const Text('Browse patterns first'),
          ),
        ],
      ),
    );
  }
}

class _NoProjectsForFilterState extends StatelessWidget {
  const _NoProjectsForFilterState();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        boxShadow: AppTheme.shadowLG,
      ),
      padding: const EdgeInsets.all(AppTheme.spacingXXL),
      child: Text(
        'No projects match this filter yet.',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondary,
            ),
      ),
    );
  }
}
