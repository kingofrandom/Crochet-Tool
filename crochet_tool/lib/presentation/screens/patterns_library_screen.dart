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
import 'package:crochet_tool/presentation/providers/ravelry_provider.dart';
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
            ? const Text('Patterns')
            : TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search patterns...',
                  border: InputBorder.none,
                ),
                style: Theme.of(context).textTheme.titleLarge,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
        actions: [
          if (_searchQuery.isEmpty)
            Container(
              margin: const EdgeInsets.only(right: AppTheme.spacingLG),
              decoration: BoxDecoration(
                color: AppTheme.surfacePurple,
                borderRadius: BorderRadius.circular(AppTheme.radiusMD),
              ),
              child: IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  setState(() {
                    _searchQuery = ' ';
                  });
                },
                color: AppTheme.primary,
              ),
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
        child: patternsAsync.when(
          data: (patterns) {
            // Filter patterns by search query
            final filteredPatterns = _searchQuery.isEmpty
                ? patterns
                : patterns.where((pattern) {
                    return pattern.title.toLowerCase().contains(_searchQuery) ||
                        (pattern.designer
                                ?.toLowerCase()
                                .contains(_searchQuery) ??
                            false) ||
                        (pattern.category
                                ?.toLowerCase()
                                .contains(_searchQuery) ??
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
                    const Icon(
                      Icons.pattern_outlined,
                      size: 80,
                      color: AppTheme.textMuted,
                    ),
                    const SizedBox(height: AppTheme.spacingXXL),
                    Text(
                      'No patterns yet',
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                color: AppTheme.textMuted,
                              ),
                    ),
                    const SizedBox(height: AppTheme.spacingSM),
                    Text(
                      'Your saved patterns will appear here',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTheme.textMuted,
                          ),
                    ),
                    const SizedBox(height: AppTheme.spacingXXXL),
                    ElevatedButton.icon(
                      onPressed: () => _showAddPatternDialog(context, ref),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Pattern'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppTheme.spacingXXXL,
                            vertical: AppTheme.spacingLG),
                      ),
                    ),
                  ],
                ),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(AppTheme.spacingLG),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: AppTheme.spacingMD,
                mainAxisSpacing: AppTheme.spacingMD,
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
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'patterns_library_fab',
        onPressed: () => _showAddPatternDialog(context, ref),
        backgroundColor: AppTheme.primary,
        child: const Icon(Icons.add, color: AppTheme.textOnPrimary),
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
    bool isImporting = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusLG),
          ),
          title: const Text('Add Pattern'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // URL Import Section
                Container(
                  padding: const EdgeInsets.all(AppTheme.spacingMD),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMD),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.link,
                              color: AppTheme.primary, size: 20),
                          const SizedBox(width: AppTheme.spacingSM),
                          Text(
                            'Import from URL',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingMD),
                      TextField(
                        controller: patternUrlController,
                        decoration: InputDecoration(
                          hintText: 'Paste Ravelry or pattern URL...',
                          prefixIcon: const Icon(Icons.link),
                          suffixIcon: patternUrlController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    patternUrlController.clear();
                                    setDialogState(() {});
                                  },
                                )
                              : null,
                        ),
                        keyboardType: TextInputType.url,
                        onChanged: (_) => setDialogState(() {}),
                      ),
                      const SizedBox(height: AppTheme.spacingSM),
                      OutlinedButton.icon(
                        onPressed: isImporting
                            ? null
                            : () async {
                                final url = patternUrlController.text.trim();
                                if (url.isEmpty) {
                                  ScaffoldMessenger.of(dialogContext)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text('Please enter a URL'),
                                      backgroundColor: AppTheme.error,
                                    ),
                                  );
                                  return;
                                }

                                setDialogState(() {
                                  isImporting = true;
                                });

                                try {
                                  final ravelryService =
                                      ref.read(ravelryServiceProvider);
                                  final patternData = await ravelryService
                                      .parsePatternUrl(url: url);

                                  if (patternData != null) {
                                    setDialogState(() {
                                      titleController.text =
                                          patternData.title ?? '';
                                      designerController.text =
                                          patternData.designer ?? '';
                                      if (patternData.difficulty != null) {
                                        selectedDifficulty =
                                            patternData.difficulty;
                                      }
                                      if (patternData.category != null) {
                                        selectedCategory = patternData.category;
                                      }
                                      if (patternData.notes != null) {
                                        notesController.text =
                                            patternData.notes ?? '';
                                      }
                                      if (patternData.imageUrl != null) {
                                        // Note: We can't directly set the image from URL
                                        // The user would need to download it separately
                                        // or we could enhance ImagePickerWidget to accept URLs
                                      }
                                      isImporting = false;
                                    });

                                    ScaffoldMessenger.of(dialogContext)
                                        .showSnackBar(
                                      SnackBar(
                                        content: Text(
                                            'Pattern imported: ${patternData.title ?? 'Unknown'}'),
                                        backgroundColor: AppTheme.success,
                                      ),
                                    );
                                  } else {
                                    setDialogState(() {
                                      isImporting = false;
                                    });
                                    ScaffoldMessenger.of(dialogContext)
                                        .showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                            'Failed to import pattern. You can still add it manually.'),
                                        backgroundColor: AppTheme.warning,
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  setDialogState(() {
                                    isImporting = false;
                                  });
                                  ScaffoldMessenger.of(dialogContext)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Text('Error: $e'),
                                      backgroundColor: AppTheme.error,
                                    ),
                                  );
                                }
                              },
                        icon: isImporting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.download, size: 18),
                        label: Text(isImporting ? 'Importing...' : 'Import'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLG),
                ImagePickerWidget(
                  onImageSelected: (imagePath) {
                    setDialogState(() {
                      selectedImagePath = imagePath;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.spacingLG),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Pattern Title *',
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: AppTheme.spacingLG),
                TextField(
                  controller: designerController,
                  decoration: const InputDecoration(
                    labelText: 'Designer (Optional)',
                  ),
                ),
                const SizedBox(height: AppTheme.spacingLG),
                DropdownButtonFormField<String>(
                  initialValue: selectedDifficulty,
                  decoration: const InputDecoration(
                    labelText: 'Difficulty (Optional)',
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: 'beginner', child: Text('Beginner')),
                    DropdownMenuItem(
                        value: 'intermediate', child: Text('Intermediate')),
                    DropdownMenuItem(
                        value: 'advanced', child: Text('Advanced')),
                  ],
                  onChanged: (value) {
                    setDialogState(() {
                      selectedDifficulty = value;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.spacingLG),
                DropdownButtonFormField<String>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category (Optional)',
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
                  onChanged: (value) {
                    setDialogState(() {
                      selectedCategory = value;
                    });
                  },
                ),
                const SizedBox(height: AppTheme.spacingLG),
                TextField(
                  controller: notesController,
                  decoration: const InputDecoration(
                    labelText: 'Notes (Optional)',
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: pattern.photoUrl != null && pattern.photoUrl!.isNotEmpty
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(AppTheme.radiusLG),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: pattern.photoUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (context, url) => Container(
                            color: AppTheme.surfaceVariant,
                            child: const Center(
                                child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppTheme.surfaceVariant,
                            child: const Icon(Icons.pattern_outlined,
                                color: AppTheme.textMuted),
                          ),
                        ),
                      )
                    : Container(
                        decoration: const BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(AppTheme.radiusLG),
                          ),
                        ),
                        child: const Center(
                          child: Icon(Icons.pattern_outlined,
                              size: 48, color: AppTheme.textMuted),
                        ),
                      ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pattern.title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (pattern.designer != null) ...[
                      const SizedBox(height: AppTheme.spacingXS),
                      Text(
                        pattern.designer!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (pattern.difficulty != null) ...[
                      const SizedBox(height: AppTheme.spacingXS),
                      Chip(
                        label: Text(
                          pattern.difficulty!.toUpperCase(),
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: AppTheme.surfacePurple,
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
      ),
    );
  }
}
