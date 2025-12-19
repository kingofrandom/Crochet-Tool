import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:go_router/go_router.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

class StashListScreen extends ConsumerWidget {
  const StashListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? 'temp-user-id';
    final yarnStashAsync = ref.watch(yarnStashListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Yarn Stash'),
      ),
      body: yarnStashAsync.when(
        data: (yarnList) {
          if (yarnList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64,
                    color: AppTheme.textDarkCharcoal.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No yarn in your stash yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.textDarkCharcoal.withOpacity(0.7),
                        ),
                  ),
                ],
              ),
            );
          }

          return MasonryGridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            padding: const EdgeInsets.all(8),
            itemCount: yarnList.length,
            itemBuilder: (context, index) {
              final yarn = yarnList[index];
              return _YarnStashCard(
                yarn: yarn,
                onTap: () {
                  context.push('/stash/${yarn.id}');
                },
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
        heroTag: 'stash_list_fab',
        onPressed: () => context.push('/stash/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _YarnStashCard extends StatelessWidget {
  final dynamic yarn; // TODO: Use YarnStash type after code generation
  final VoidCallback? onTap;

  const _YarnStashCard({required this.yarn, this.onTap});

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
              if (yarn.photoUrl != null)
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppTheme.radiusLG),
                  ),
                  child: CachedNetworkImage(
                    imageUrl: yarn.photoUrl,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 200,
                      color: AppTheme.surfaceVariant,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 200,
                      color: AppTheme.surfaceVariant,
                      child: const Icon(Icons.error, color: AppTheme.textMuted),
                    ),
                  ),
                )
              else
                Container(
                  height: 200,
                  decoration: const BoxDecoration(
                    color: AppTheme.surfaceVariant,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(AppTheme.radiusLG),
                    ),
                  ),
                  child: const Icon(
                    Icons.image_not_supported,
                    color: AppTheme.textMuted,
                    size: 48,
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(AppTheme.spacingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      yarn.brand ?? 'Unknown Brand',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      yarn.colorway ?? 'No colorway',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      '${yarn.quantity} skeins • ${yarn.weight}',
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
