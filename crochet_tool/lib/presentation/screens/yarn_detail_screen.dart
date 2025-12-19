import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/data/repositories/yarn_stash_repository.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

class YarnDetailScreen extends ConsumerWidget {
  final String yarnId;

  const YarnDetailScreen({
    super.key,
    required this.yarnId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? 'temp-user-id';
    final yarnStashAsync = ref.watch(yarnStashListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Yarn Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              context.push('/stash/$yarnId/edit');
            },
            tooltip: 'Edit',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () {
              _showDeleteDialog(context, ref, yarnId);
            },
            tooltip: 'Delete',
          ),
        ],
      ),
      body: yarnStashAsync.when(
        data: (yarnList) {
          final yarn = yarnList.where((y) => y.id == yarnId).firstOrNull;
          if (yarn == null) {
            return const Center(child: Text('Yarn not found'));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (yarn.photoUrl != null && yarn.photoUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: CachedNetworkImage(
                      imageUrl: yarn.photoUrl!,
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
                        child: const Icon(Icons.image_not_supported, size: 64),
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
                      child: Icon(Icons.image_not_supported, size: 64),
                    ),
                  ),
                const SizedBox(height: 24),
                _buildDetailRow(context, 'Brand', yarn.brand),
                _buildDetailRow(context, 'Colorway', yarn.colorway),
                if (yarn.dyeLot != null && yarn.dyeLot!.isNotEmpty)
                  _buildDetailRow(context, 'Dye Lot', yarn.dyeLot!),
                _buildDetailRow(context, 'Quantity', '${yarn.quantity} skeins'),
                _buildDetailRow(context, 'Weight', yarn.weight),
                if (yarn.purchaseLocation != null)
                  _buildDetailRow(
                      context, 'Purchase Location', yarn.purchaseLocation!),
                if (yarn.purchasePrice != null)
                  _buildDetailRow(context, 'Purchase Price',
                      '\$${yarn.purchasePrice!.toStringAsFixed(2)}'),
                if (yarn.yardage != null)
                  _buildDetailRow(context, 'Yardage', '${yarn.yardage} yards'),
                if (yarn.fiberContent != null)
                  _buildDetailRow(context, 'Fiber Content', yarn.fiberContent!),
                if (yarn.notes != null && yarn.notes!.isNotEmpty) ...[
                  const SizedBox(height: 16),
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
                        yarn.notes!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ],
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

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppTheme.textDarkCharcoal.withOpacity(0.7),
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref, String yarnId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Yarn'),
        content: const Text(
            'Are you sure you want to delete this yarn from your stash?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final db = ref.read(databaseProvider);
                if (db != null) {
                  final repo = YarnStashRepository(db);
                  await repo.deleteYarnStash(yarnId);
                }
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                  if (context.mounted) {
                    context.pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Yarn deleted'),
                        backgroundColor: AppTheme.primarySageGreen,
                      ),
                    );
                  }
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Error deleting yarn: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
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
}
