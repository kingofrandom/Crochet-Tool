import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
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
    final userId = ref.watch(effectiveUserIdProvider);
    final patternsAsync = ref.watch(patternListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patterns'),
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

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.spacingLG,
                    AppTheme.spacingLG,
                    AppTheme.spacingLG,
                    AppTheme.spacingSM,
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by title, designer, category...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            ),
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value.toLowerCase());
                    },
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingLG,
                    ),
                    scrollDirection: Axis.horizontal,
                    children: const [
                      _FilterChip(label: 'Beginner'),
                      _FilterChip(label: 'Intermediate'),
                      _FilterChip(label: 'Blankets'),
                      _FilterChip(label: 'Amigurumi'),
                      _FilterChip(label: 'Saved PDFs'),
                    ],
                  ),
                ),
                Expanded(
                  child: filteredPatterns.isEmpty
                      ? _PatternsEmptyState(
                          hasSearch: _searchQuery.isNotEmpty,
                          onAddPattern: () => context.push('/patterns/add'),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            AppTheme.spacingLG,
                            AppTheme.spacingMD,
                            AppTheme.spacingLG,
                            96,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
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
                        ),
                ),
              ],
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
        onPressed: () => context.push('/patterns/add'),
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

class _FilterChip extends StatelessWidget {
  final String label;

  const _FilterChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppTheme.spacingSM),
      child: Chip(
        label: Text(label),
        backgroundColor: AppTheme.surfacePurple,
        side: BorderSide.none,
      ),
    );
  }
}

class _PatternsEmptyState extends StatelessWidget {
  final bool hasSearch;
  final VoidCallback onAddPattern;

  const _PatternsEmptyState({
    required this.hasSearch,
    required this.onAddPattern,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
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
              hasSearch ? 'No matching patterns' : 'No patterns yet',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: AppTheme.textMuted,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppTheme.spacingSM),
            Text(
              hasSearch
                  ? 'Try another title, designer, category, or difficulty.'
                  : 'Manual pattern entries give beta testers something real to start from.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textMuted,
                  ),
              textAlign: TextAlign.center,
            ),
            if (!hasSearch) ...[
              const SizedBox(height: AppTheme.spacingXXXL),
              ElevatedButton.icon(
                onPressed: onAddPattern,
                icon: const Icon(Icons.add),
                label: const Text('Add pattern'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
