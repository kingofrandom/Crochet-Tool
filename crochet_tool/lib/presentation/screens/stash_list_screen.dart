import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

class StashListScreen extends ConsumerWidget {
  const StashListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(effectiveUserIdProvider);
    final yarnStashAsync = ref.watch(yarnStashListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Yarn Stash'),
      ),
      body: yarnStashAsync.when(
        data: (yarnList) {
          if (yarnList.isEmpty) {
            return _StashEmptyState(
              onAddYarn: () => context.push('/stash/add'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.spacingLG,
              AppTheme.spacingLG,
              AppTheme.spacingLG,
              96,
            ),
            itemCount: yarnList.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppTheme.spacingMD),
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

class _StashEmptyState extends StatelessWidget {
  final VoidCallback onAddYarn;

  const _StashEmptyState({required this.onAddYarn});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppTheme.spacingLG),
      children: [
        const SizedBox(height: AppTheme.spacingXXXL),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(AppTheme.radiusXL),
            boxShadow: AppTheme.shadowLG,
          ),
          padding: const EdgeInsets.all(AppTheme.spacingXXL),
          child: Column(
            children: [
              const Icon(
                Icons.inventory_2_outlined,
                size: 56,
                color: AppTheme.primary,
              ),
              const SizedBox(height: AppTheme.spacingLG),
              Text(
                'Start with one skein',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingSM),
              Text(
                'Capture the brand, color, weight, and quantity now. Details like dye lot and photos can come later.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingLG),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: onAddYarn,
                  icon: const Icon(Icons.add),
                  label: const Text('Add your first skein'),
                ),
              ),
            ],
          ),
        ),
      ],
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
          padding: const EdgeInsets.all(AppTheme.spacingMD),
          child: Row(
            children: [
              _YarnThumbnail(photoUrl: yarn.photoUrl),
              const SizedBox(width: AppTheme.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      yarn.brand ?? 'Unknown yarn',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTheme.spacingXS),
                    Text(
                      _displayColorway(yarn.colorway),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: yarn.colorway == null ||
                                    yarn.colorway.toString().trim().isEmpty
                                ? AppTheme.textMuted
                                : AppTheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTheme.spacingSM),
                    Wrap(
                      spacing: AppTheme.spacingSM,
                      runSpacing: AppTheme.spacingXS,
                      children: [
                        _MetaPill(label: _formatQuantity(yarn.quantity)),
                        _MetaPill(label: yarn.weight ?? 'Weight not set'),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingSM),
              const Icon(Icons.chevron_right, color: AppTheme.textMuted),
            ],
          ),
        ),
      ),
    );
  }
}

class _YarnThumbnail extends StatelessWidget {
  final String? photoUrl;

  const _YarnThumbnail({required this.photoUrl});

  @override
  Widget build(BuildContext context) {
    if (photoUrl != null && photoUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
        child: CachedNetworkImage(
          imageUrl: photoUrl!,
          width: 64,
          height: 64,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            width: 64,
            height: 64,
            color: AppTheme.surfaceVariant,
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
          errorWidget: (context, url, error) => _placeholder(),
        ),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(AppTheme.radiusMD),
      ),
      child: const Icon(
        Icons.inventory_2_outlined,
        color: AppTheme.textMuted,
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;

  const _MetaPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

String _displayColorway(dynamic colorway) {
  final value = colorway?.toString().trim() ?? '';
  return value.isEmpty ? 'Colorway not set' : value;
}

String _formatQuantity(dynamic quantity) {
  final value = quantity is num ? quantity.toDouble() : 0.0;
  final display = value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
  return '$display skein${value == 1 ? '' : 's'}';
}
