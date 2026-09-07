import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/data/repositories/counter_repository.dart';
import 'package:crochet_tool/data/repositories/project_repository.dart';
import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:uuid/uuid.dart';

class PatternDetailScreen extends ConsumerWidget {
  final String patternId;
  const PatternDetailScreen({super.key, required this.patternId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patternAsync = ref.watch(patternProvider(patternId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pattern Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.push('/patterns/$patternId/edit');
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showDeleteDialog(context, ref),
          ),
        ],
      ),
      body: patternAsync.when(
        data: (pattern) {
          if (pattern == null) {
            return const Center(child: Text('Pattern not found'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pattern Image
                if (pattern.photoUrl != null && pattern.photoUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: pattern.photoUrl!,
                      width: double.infinity,
                      height: 300,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        height: 300,
                        color: AppTheme.surfaceWarmCream,
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        height: 300,
                        color: AppTheme.surfaceWarmCream,
                        child: const Icon(Icons.pattern, size: 64),
                      ),
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    height: 300,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWarmCream,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Icon(Icons.pattern, size: 64),
                    ),
                  ),
                const SizedBox(height: 24),

                // Title
                Text(
                  pattern.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),

                // Details Grid
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (pattern.designer != null)
                      _DetailChip(
                        icon: Icons.person_outline,
                        label: 'Designer',
                        value: pattern.designer!,
                      ),
                    if (pattern.difficulty != null)
                      _DetailChip(
                        icon: Icons.speed_outlined,
                        label: 'Difficulty',
                        value: pattern.difficulty!.toUpperCase(),
                        color: AppTheme.primarySageGreen,
                      ),
                    if (pattern.category != null)
                      _DetailChip(
                        icon: Icons.category_outlined,
                        label: 'Category',
                        value: pattern.category!.toUpperCase(),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // Pattern URL
                if (pattern.patternUrl != null &&
                    pattern.patternUrl!.isNotEmpty)
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: const Icon(Icons.link),
                      title: const Text('Source link'),
                      subtitle: Text(
                        pattern.patternUrl!,
                      ),
                    ),
                  ),
                const SizedBox(height: 16),

                // Notes
                if (pattern.notes != null && pattern.notes!.isNotEmpty) ...[
                  Text(
                    'Notes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        pattern.notes!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Making Mode',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          pattern.patternFilePath?.isNotEmpty == true
                              ? 'This pattern has a local PDF attached and can seed a project with making mode ready.'
                              : 'This pattern is saved for beta use, but no local PDF is attached yet. You can still start a project and track notes/counters.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _startProject(context, ref, pattern),
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Start active project'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.go('/tabs?tab=4'),
                    icon: const Icon(Icons.more_horiz),
                    label: const Text('More beta utilities'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceWarmCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Delete Pattern'),
        content: const Text('Are you sure you want to delete this pattern?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final repo = ref.read(patternRepositoryProvider);
              if (repo.isAvailable) {
                repo.deletePattern(patternId);
              }
              Navigator.of(dialogContext).pop();
              if (context.mounted) {
                context.pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _startProject(
    BuildContext context,
    WidgetRef ref,
    Pattern pattern,
  ) async {
    final db = ref.read(databaseProvider);
    if (db == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Projects are only available in the mobile app beta.'),
        ),
      );
      return;
    }

    const uuid = Uuid();
    final projectId = uuid.v4();
    final project = Project(
      id: projectId,
      userId: ref.read(effectiveUserIdProvider),
      title: pattern.title,
      status: 'wip',
      patternPdfPath: pattern.patternFilePath,
      startedAt: DateTime.now(),
      patternName: pattern.title,
      patternDesigner: pattern.designer,
      difficulty: pattern.difficulty,
      notes: pattern.notes,
    );

    await ProjectRepository(db).addProject(project);
    await CounterRepository(db).addCounter(
      Counter(
        id: uuid.v4(),
        projectId: projectId,
        label: 'Rows / rounds',
        currentCount: 0,
      ),
    );

    if (!context.mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          pattern.patternFilePath?.isNotEmpty == true
              ? 'Project created with a row counter. Making mode is ready.'
              : 'Project created with a row counter. Add a PDF later if you want full making mode.',
        ),
        backgroundColor: AppTheme.primarySageGreen,
      ),
    );
    context.push('/projects/${project.id}');
  }
}

class _DetailChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? color;

  const _DetailChip({
    required this.icon,
    required this.label,
    required this.value,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 18, color: color ?? AppTheme.textDarkCharcoal),
      label: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppTheme.textDarkCharcoal.withValues(alpha: 0.6),
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color ?? AppTheme.textDarkCharcoal,
                ),
          ),
        ],
      ),
      backgroundColor:
          (color ?? AppTheme.primarySageGreen).withValues(alpha: 0.1),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }
}
