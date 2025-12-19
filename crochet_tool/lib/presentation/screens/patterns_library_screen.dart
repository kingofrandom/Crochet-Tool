import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/widgets/image_picker_widget.dart';
import 'package:crochet_tool/presentation/providers/storage_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class PatternsLibraryScreen extends ConsumerStatefulWidget {
  const PatternsLibraryScreen({super.key});

  @override
  ConsumerState<PatternsLibraryScreen> createState() =>
      _PatternsLibraryScreenState();
}

class _PatternsLibraryScreenState extends ConsumerState<PatternsLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? 'temp-user-id';
    final patternsAsync = ref.watch(patternListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: _searchQuery.isEmpty
            ? const Text('My Patterns')
            : TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search patterns...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
        actions: [
          if (_searchQuery.isEmpty)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () {
                setState(() {
                  _searchQuery = ' ';
                });
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
            ),
        ],
      ),
      body: patternsAsync.when(
        data: (patterns) {
          // Filter patterns by search query
          final filteredPatterns = _searchQuery.isEmpty
              ? patterns
              : patterns.where((pattern) {
                  return pattern.title.toLowerCase().contains(_searchQuery) ||
                      (pattern.designer?.toLowerCase().contains(_searchQuery) ??
                          false) ||
                      (pattern.category?.toLowerCase().contains(_searchQuery) ??
                          false) ||
                      (pattern.difficulty
                              ?.toLowerCase()
                              .contains(_searchQuery) ??
                          false) ||
                      (pattern.notes?.toLowerCase().contains(_searchQuery) ??
                          false);
                }).toList();

          if (filteredPatterns.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pattern,
                    size: 80,
                    color: AppTheme.textDarkCharcoal.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No patterns yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textDarkCharcoal.withOpacity(0.7),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your saved patterns will appear here',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                        ),
                  ),
                  const SizedBox(height: 32),
                  ElevatedButton.icon(
                    onPressed: () => _showAddPatternDialog(context, ref),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Pattern'),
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

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.75,
            ),
            itemCount: filteredPatterns.length,
            itemBuilder: (context, index) {
              final pattern = filteredPatterns[index];
              return _PatternCard(
                pattern: pattern,
                onTap: () {
                  context.push('/patterns/${pattern.id}');
                },
                onDelete: () => _deletePattern(ref, pattern.id),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'patterns_library_fab',
        onPressed: () => _showAddPatternDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _deletePattern(WidgetRef ref, String patternId) {
    final repo = ref.read(patternRepositoryProvider);
    if (!repo.isAvailable) return;
    repo.deletePattern(patternId);
  }

  void _showAddPatternDialog(BuildContext context, WidgetRef ref) {
    final titleController = TextEditingController();
    final designerController = TextEditingController();
    final notesController = TextEditingController();
    final patternUrlController = TextEditingController();
    String? selectedDifficulty;
    String? selectedCategory;
    String? selectedImagePath;
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surfaceWarmCream,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          title: const Text('Add Pattern'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ImagePickerWidget(
                  onImageSelected: (imagePath) {
                    setDialogState(() {
                      selectedImagePath = imagePath;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Pattern Title *',
                    border: OutlineInputBorder(),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: designerController,
                  decoration: const InputDecoration(
                    labelText: 'Designer (Optional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedDifficulty,
                  decoration: const InputDecoration(
                    labelText: 'Difficulty (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'beginner', child: Text('Beginner')),
                    DropdownMenuItem(
                        value: 'intermediate', child: Text('Intermediate')),
                    DropdownMenuItem(
                        value: 'advanced', child: Text('Advanced')),
                  ],
                  onChanged: (value) => selectedDifficulty = value,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'amigurumi', child: Text('Amigurumi')),
                    DropdownMenuItem(value: 'blanket', child: Text('Blanket')),
                    DropdownMenuItem(value: 'garment', child: Text('Garment')),
                    DropdownMenuItem(
                        value: 'accessory', child: Text('Accessory')),
                    DropdownMenuItem(value: 'home', child: Text('Home Decor')),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: (value) => selectedCategory = value,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: patternUrlController,
                  decoration: const InputDecoration(
                    labelText: 'Pattern URL (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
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
              onPressed: isUploading
                  ? null
                  : () async {
                      if (titleController.text.trim().isEmpty) {
                        return;
                      }
                      setDialogState(() {
                        isUploading = true;
                      });

                      String? photoUrl;
                      if (selectedImagePath != null) {
                        try {
                          final uploadService = ref.read(uploadServiceProvider);
                          final currentUser = ref.read(currentUserProvider);
                          final userId = currentUser?.id ?? 'temp-user-id';
                          final patternId = const Uuid().v4();

                          final file = File(selectedImagePath!);
                          photoUrl = await uploadService.uploadFileWithQueue(
                            file: file,
                            bucket: 'pattern-photos',
                            userId: userId,
                            entityType: 'pattern',
                            entityId: patternId,
                            imageQuality: 85,
                          );

                          // If null, file was queued for later upload (offline)
                          if (photoUrl == null && dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Image will be uploaded when connection is restored'),
                                backgroundColor: AppTheme.primarySageGreen,
                              ),
                            );
                          }
                        } catch (e) {
                          if (dialogContext.mounted) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Error uploading image: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                          setDialogState(() {
                            isUploading = false;
                          });
                          return;
                        }
                      }

                      final currentUser = ref.read(currentUserProvider);
                      final userId = currentUser?.id ?? 'temp-user-id';
                      final newPattern = Pattern(
                        id: const Uuid().v4(),
                        userId: userId,
                        title: titleController.text.trim(),
                        designer: designerController.text.trim().isEmpty
                            ? null
                            : designerController.text.trim(),
                        difficulty: selectedDifficulty,
                        category: selectedCategory,
                        patternUrl: patternUrlController.text.trim().isEmpty
                            ? null
                            : patternUrlController.text.trim(),
                        photoUrl: photoUrl,
                        notes: notesController.text.trim().isEmpty
                            ? null
                            : notesController.text.trim(),
                        createdAt: DateTime.now(),
                      );
                      final repo = ref.read(patternRepositoryProvider);
                      if (repo.isAvailable) {
                        await repo.addPattern(newPattern);
                      }
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    },
              child: isUploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PatternCard extends StatelessWidget {
  final Pattern pattern;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _PatternCard({
    required this.pattern,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: pattern.photoUrl != null && pattern.photoUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: pattern.photoUrl!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) => Container(
                          color: AppTheme.surfaceWarmCream,
                          child:
                              const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: AppTheme.surfaceWarmCream,
                          child: const Icon(Icons.pattern),
                        ),
                      ),
                    )
                  : Container(
                      color: AppTheme.surfaceWarmCream,
                      child: const Center(
                        child: Icon(Icons.pattern, size: 48),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pattern.title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (pattern.designer != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      pattern.designer!,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  if (pattern.difficulty != null) ...[
                    const SizedBox(height: 4),
                    Chip(
                      label: Text(
                        pattern.difficulty!.toUpperCase(),
                        style: const TextStyle(fontSize: 10),
                      ),
                      backgroundColor:
                          AppTheme.primarySageGreen.withOpacity(0.2),
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
