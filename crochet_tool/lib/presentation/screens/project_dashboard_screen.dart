import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

class ProjectDashboardScreen extends ConsumerWidget {
  const ProjectDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? 'temp-user-id';
    final projectsAsync = ref.watch(projectListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Projects'),
      ),
      body: projectsAsync.when(
        data: (projects) {
          if (projects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.work_outline,
                    size: 64,
                    color: AppTheme.textDarkCharcoal.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No projects yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textDarkCharcoal.withOpacity(0.7),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start a new project to track your progress',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                        ),
                  ),
                ],
              ),
            );
          }

          // Group projects by status
          final wipProjects = projects.where((p) => p.status == 'wip').toList();
          final finishedProjects =
              projects.where((p) => p.status == 'finished').toList();
          final hibernatingProjects =
              projects.where((p) => p.status == 'hibernating').toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (wipProjects.isNotEmpty) ...[
                _SectionHeader(title: 'In Progress (${wipProjects.length})'),
                const SizedBox(height: 8),
                ...wipProjects.map((project) => _ProjectCard(project: project)),
                const SizedBox(height: 24),
              ],
              if (hibernatingProjects.isNotEmpty) ...[
                _SectionHeader(
                    title: 'Hibernating (${hibernatingProjects.length})'),
                const SizedBox(height: 8),
                ...hibernatingProjects
                    .map((project) => _ProjectCard(project: project)),
                const SizedBox(height: 24),
              ],
              if (finishedProjects.isNotEmpty) ...[
                _SectionHeader(title: 'Finished (${finishedProjects.length})'),
                const SizedBox(height: 8),
                ...finishedProjects
                    .map((project) => _ProjectCard(project: project)),
              ],
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'project_dashboard_fab',
        onPressed: () => context.push('/projects/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.primarySageGreen,
          ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final dynamic project; // TODO: Use Project type after code generation

  const _ProjectCard({required this.project});

  String _getStatusEmoji(String status) {
    switch (status) {
      case 'wip':
        return '🔄';
      case 'finished':
        return '✅';
      case 'hibernating':
        return '💤';
      default:
        return '📋';
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'wip':
        return AppTheme.primarySageGreen;
      case 'finished':
        return Colors.green;
      case 'hibernating':
        return AppTheme.secondaryTerracotta;
      default:
        return AppTheme.textDarkCharcoal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () {
          // TODO: Navigate to project detail
          context.push('/projects/${project.id}');
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getStatusColor(project.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    _getStatusEmoji(project.status),
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.title ?? 'Untitled Project',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Started: ${_formatDate(project.startedAt)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                          ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppTheme.textDarkCharcoal.withOpacity(0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }
}
