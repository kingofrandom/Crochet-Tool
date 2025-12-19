import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/providers/counter_provider.dart';
import 'package:crochet_tool/presentation/widgets/counter_widget.dart';
import 'package:crochet_tool/domain/entities/counter.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({
    super.key,
    required this.projectId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectProvider(projectId));
    final countersAsync = ref.watch(countersProvider(projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details'),
      ),
      body: projectAsync.when(
        data: (project) {
          if (project == null) {
            return const Center(child: Text('Project not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Project Header
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                project.title,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                            ),
                            _StatusChip(status: project.status),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Started: ${_formatDate(project.startedAt)}',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color:
                                    AppTheme.textDarkCharcoal.withOpacity(0.7),
                              ),
                        ),
                        if (project.patternPdfPath != null) ...[
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: () {
                              context.push('/pdf/${project.id}');
                            },
                            icon: const Icon(Icons.picture_as_pdf),
                            label: const Text('Open PDF Pattern'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.secondaryTerracotta,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Counters Section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Counters',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    IconButton(
                      onPressed: () {
                        // TODO: Show add counter dialog
                        _showAddCounterDialog(context, ref, projectId);
                      },
                      icon: const Icon(Icons.add),
                      tooltip: 'Add Counter',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Counters List
                countersAsync.when(
                  data: (counters) {
                    if (counters.isEmpty) {
                      return Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(
                            child: Column(
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  size: 48,
                                  color: AppTheme.textDarkCharcoal
                                      .withOpacity(0.5),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No counters yet',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        color: AppTheme.textDarkCharcoal
                                            .withOpacity(0.7),
                                      ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap + to add a counter',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: AppTheme.textDarkCharcoal
                                            .withOpacity(0.6),
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: counters
                          .map((counter) => Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: CounterWidget(
                                  counter: counter,
                                  onIncrement: () async {
                                    final repo =
                                        ref.read(counterRepositoryProvider);
                                    if (repo == null) return;
                                    await repo.updateCounterCount(
                                      counter.id,
                                      counter.currentCount + 1,
                                    );
                                  },
                                  onDecrement: () async {
                                    if (counter.currentCount > 0) {
                                      final repo =
                                          ref.read(counterRepositoryProvider);
                                      if (repo == null) return;
                                      await repo.updateCounterCount(
                                        counter.id,
                                        counter.currentCount - 1,
                                      );
                                    }
                                  },
                                ),
                              ))
                          .toList(),
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (error, stack) => Center(
                    child: Text('Error loading counters: $error'),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  void _showAddCounterDialog(
    BuildContext context,
    WidgetRef ref,
    String projectId,
  ) {
    final labelController = TextEditingController();
    final maxCountController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Counter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelController,
              decoration: const InputDecoration(
                labelText: 'Label',
                hintText: 'e.g., Main Body, Sleeve',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: maxCountController,
              decoration: const InputDecoration(
                labelText: 'Max Count (optional)',
                hintText: 'For repeats',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (labelController.text.trim().isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a label'),
                    duration: Duration(seconds: 2),
                  ),
                );
                return;
              }

              try {
                final counter = Counter(
                  id: const Uuid().v4(),
                  projectId: projectId,
                  label: labelController.text.trim(),
                  currentCount: 0,
                  maxCount: maxCountController.text.trim().isEmpty
                      ? null
                      : int.tryParse(maxCountController.text.trim()),
                );

                final repo = ref.read(counterRepositoryProvider);
                if (repo == null) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Database not available on web. Use mobile app.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                await repo.addCounter(counter);

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Counter added!'),
                      backgroundColor: AppTheme.primarySageGreen,
                    ),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Error adding counter: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'wip':
        return 'In Progress';
      case 'finished':
        return 'Finished';
      case 'hibernating':
        return 'Hibernating';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getStatusColor(status).withOpacity(0.3),
        ),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: _getStatusColor(status),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}
