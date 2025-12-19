import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/queue_item.dart';
import 'package:crochet_tool/presentation/providers/queue_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

class QueueScreen extends ConsumerStatefulWidget {
  const QueueScreen({super.key});

  @override
  ConsumerState<QueueScreen> createState() => _QueueScreenState();
}

class _QueueScreenState extends ConsumerState<QueueScreen> {
  String? _selectedTypeFilter; // 'all', 'pattern', 'project'

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? 'temp-user-id';
    final queueAsync = ref.watch(queueProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Queue'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedTypeFilter = value == 'all' ? null : value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('All Items'),
              ),
              const PopupMenuItem(
                value: 'pattern',
                child: Text('Patterns'),
              ),
              const PopupMenuItem(
                value: 'project',
                child: Text('Projects'),
              ),
            ],
          ),
        ],
      ),
      body: queueAsync.when(
        data: (items) {
          // Filter by type if selected
          final filteredItems = _selectedTypeFilter == null
              ? items
              : items
                  .where((item) => item.itemType == _selectedTypeFilter)
                  .toList();

          if (filteredItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.queue_music_outlined,
                    size: 80,
                    color: AppTheme.textDarkCharcoal.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Your queue is empty',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textDarkCharcoal.withOpacity(0.7),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Queue patterns and projects you want to work on next',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _showAddToQueueDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Add to Queue'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 32, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          return ReorderableListView(
            padding: const EdgeInsets.all(16),
            onReorder: (oldIndex, newIndex) {
              if (oldIndex < newIndex) {
                newIndex -= 1;
              }
              final reorderedItems = List<QueueItem>.from(filteredItems);
              final item = reorderedItems.removeAt(oldIndex);
              reorderedItems.insert(newIndex, item);

              // Update positions - need to update all items to maintain order
              final repo = ref.read(queueRepositoryProvider);
              if (repo.isAvailable) {
                repo.reorderQueue(reorderedItems);
              }
            },
            children: filteredItems
                .map((item) => _QueueItemCard(
                      key: ValueKey(item.id),
                      item: item,
                      onTap: () {
                        if (item.itemType == 'project') {
                          context.push('/projects/${item.itemId}');
                        } else if (item.itemType == 'pattern') {
                          context.push('/patterns/${item.itemId}');
                        }
                      },
                      onDelete: () => _deleteItem(ref, item.id),
                    ))
                .toList(),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'queue_fab',
        onPressed: () => _showAddToQueueDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _deleteItem(WidgetRef ref, String itemId) {
    final repo = ref.read(queueRepositoryProvider);
    if (!repo.isAvailable) return;
    repo.deleteQueueItem(itemId);
  }

  void _showAddToQueueDialog(BuildContext context, WidgetRef ref) {
    String selectedType = 'project';
    String? selectedItemId;
    String? selectedItemTitle;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: AppTheme.surfaceWarmCream,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Add to Queue'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  decoration: const InputDecoration(
                    labelText: 'Type',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'project', child: Text('Project')),
                    DropdownMenuItem(value: 'pattern', child: Text('Pattern')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      selectedType = value!;
                      selectedItemId = null;
                      selectedItemTitle = null;
                    });
                  },
                ),
                const SizedBox(height: 16),
                if (selectedType == 'project')
                  FutureBuilder(
                    future:
                        ref.read(projectListProvider('temp-user-id').future),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }
                      final projects = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Select Project',
                          border: OutlineInputBorder(),
                        ),
                        items: projects.map((project) {
                          return DropdownMenuItem(
                            value: project.id,
                            child: Text(project.title),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedItemId = value;
                            selectedItemTitle =
                                projects.firstWhere((p) => p.id == value).title;
                          });
                        },
                      );
                    },
                  )
                else
                  FutureBuilder(
                    future:
                        ref.read(patternListProvider('temp-user-id').future),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const CircularProgressIndicator();
                      }
                      final patterns = snapshot.data!;
                      return DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Select Pattern',
                          border: OutlineInputBorder(),
                        ),
                        items: patterns.map((pattern) {
                          return DropdownMenuItem(
                            value: pattern.id,
                            child: Text(pattern.title),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedItemId = value;
                            selectedItemTitle =
                                patterns.firstWhere((p) => p.id == value).title;
                          });
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: selectedItemId == null
                  ? null
                  : () async {
                      final currentUser = ref.read(currentUserProvider);
                      final userId = currentUser?.id ?? 'temp-user-id';
                      final repo = ref.read(queueRepositoryProvider);
                      if (!repo.isAvailable) {
                        Navigator.of(dialogContext).pop();
                        return;
                      }
                      final nextPosition = await repo.getNextPosition(userId);
                      final newItem = QueueItem(
                        id: const Uuid().v4(),
                        userId: userId,
                        itemType: selectedType,
                        itemId: selectedItemId!,
                        itemTitle: selectedItemTitle ?? 'Untitled',
                        position: nextPosition,
                        createdAt: DateTime.now(),
                      );
                      repo.addQueueItem(newItem);
                      Navigator.of(dialogContext).pop();
                    },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _QueueItemCard extends StatelessWidget {
  final QueueItem item;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _QueueItemCard({
    required Key key,
    required this.item,
    required this.onTap,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.primarySageGreen.withOpacity(0.2),
          child: Text(
            '${item.position + 1}',
            style: const TextStyle(
              color: AppTheme.primarySageGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(item.itemTitle),
        subtitle: Text(
          item.itemType.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppTheme.textDarkCharcoal.withOpacity(0.6),
              ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline),
          onPressed: onDelete,
        ),
        onTap: onTap,
      ),
    );
  }
}
