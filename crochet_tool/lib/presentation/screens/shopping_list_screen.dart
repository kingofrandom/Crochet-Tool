import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/shopping_item.dart';
import 'package:crochet_tool/presentation/providers/shopping_list_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

class ShoppingListScreen extends ConsumerStatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  ConsumerState<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends ConsumerState<ShoppingListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String? _selectedCategoryFilter;
  final Set<String> _selectedItems = <String>{};
  bool _isSelectionMode = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedItems.clear();
      }
    });
  }

  void _toggleItemSelection(String itemId) {
    setState(() {
      if (_selectedItems.contains(itemId)) {
        _selectedItems.remove(itemId);
      } else {
        _selectedItems.add(itemId);
      }
    });
  }

  void _deleteSelectedItems(WidgetRef ref) {
    if (_selectedItems.isEmpty) return;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceWarmCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Delete Items'),
        content: Text('Delete ${_selectedItems.length} item(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final repo = ref.read(shoppingListRepositoryProvider);
              if (repo.isAvailable) {
                for (final itemId in _selectedItems) {
                  repo.deleteShoppingItem(itemId);
                }
              }
              Navigator.of(dialogContext).pop();
              setState(() {
                _selectedItems.clear();
                _isSelectionMode = false;
              });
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

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final userId = currentUser?.id ?? 'temp-user-id';
    final shoppingListAsync = ref.watch(shoppingListProvider(userId));

    return Scaffold(
      appBar: AppBar(
        title: _searchQuery.isEmpty
            ? const Text('Shopping List')
            : TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search items...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
        actions: [
          if (_isSelectionMode) ...[
            if (_selectedItems.isNotEmpty)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deleteSelectedItems(ref),
                tooltip: 'Delete Selected',
              ),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _toggleSelectionMode,
              tooltip: 'Cancel Selection',
            ),
          ] else ...[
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
            IconButton(
              icon: const Icon(Icons.checklist),
              onPressed: _toggleSelectionMode,
              tooltip: 'Select Items',
            ),
          ],
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _selectedCategoryFilter = value == 'all' ? null : value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'all',
                child: Text('All Categories'),
              ),
              const PopupMenuItem(
                value: 'yarn',
                child: Text('Yarn'),
              ),
              const PopupMenuItem(
                value: 'hook',
                child: Text('Hook'),
              ),
              const PopupMenuItem(
                value: 'needle',
                child: Text('Needle'),
              ),
              const PopupMenuItem(
                value: 'accessory',
                child: Text('Accessory'),
              ),
              const PopupMenuItem(
                value: 'other',
                child: Text('Other'),
              ),
            ],
          ),
        ],
      ),
      body: shoppingListAsync.when(
        data: (items) {
          // Filter items by search query and category
          final filteredItems = items.where((item) {
            // Category filter
            if (_selectedCategoryFilter != null &&
                item.category != _selectedCategoryFilter) {
              return false;
            }
            // Search filter
            if (_searchQuery.isNotEmpty) {
              return item.itemName.toLowerCase().contains(_searchQuery) ||
                  (item.category.toLowerCase().contains(_searchQuery)) ||
                  (item.notes?.toLowerCase().contains(_searchQuery) ?? false) ||
                  (item.quantity?.toLowerCase().contains(_searchQuery) ??
                      false);
            }
            return true;
          }).toList();

          if (filteredItems.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: AppTheme.textDarkCharcoal.withOpacity(0.5),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No items in your shopping list',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textDarkCharcoal.withOpacity(0.7),
                        ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Track materials you need to purchase for your projects',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            );
          }

          final activeItems =
              filteredItems.where((item) => !item.isCompleted).toList();
          final completedItems =
              filteredItems.where((item) => item.isCompleted).toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (activeItems.isNotEmpty) ...[
                Text(
                  'To Buy',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),
                ...activeItems.map((item) => _ShoppingItemCard(
                      item: item,
                      isSelected: _selectedItems.contains(item.id),
                      isSelectionMode: _isSelectionMode,
                      onToggle: () => _toggleItem(ref, item),
                      onEdit: () => _showEditDialog(context, ref, item),
                      onDelete: () => _deleteItem(ref, item.id),
                      onSelect: _isSelectionMode
                          ? () => _toggleItemSelection(item.id)
                          : null,
                    )),
                const SizedBox(height: 24),
              ],
              if (completedItems.isNotEmpty) ...[
                Text(
                  'Completed',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                      ),
                ),
                const SizedBox(height: 12),
                ...completedItems.map((item) => _ShoppingItemCard(
                      item: item,
                      isSelected: _selectedItems.contains(item.id),
                      isSelectionMode: _isSelectionMode,
                      onToggle: () => _toggleItem(ref, item),
                      onEdit: () => _showEditDialog(context, ref, item),
                      onDelete: () => _deleteItem(ref, item.id),
                      onSelect: _isSelectionMode
                          ? () => _toggleItemSelection(item.id)
                          : null,
                    )),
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
        heroTag: 'shopping_list_fab',
        onPressed: () => _showAddDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _toggleItem(WidgetRef ref, ShoppingItem item) {
    final repo = ref.read(shoppingListRepositoryProvider);
    if (!repo.isAvailable) return;
    repo.toggleCompletion(item.id, !item.isCompleted);
  }

  void _deleteItem(WidgetRef ref, String itemId) {
    final repo = ref.read(shoppingListRepositoryProvider);
    if (!repo.isAvailable) return;
    repo.deleteShoppingItem(itemId);
  }

  void _showAddDialog(BuildContext context, WidgetRef ref) {
    final itemNameController = TextEditingController();
    final quantityController = TextEditingController();
    final notesController = TextEditingController();
    String selectedCategory = 'yarn';

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceWarmCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Add Shopping Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemNameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  border: OutlineInputBorder(),
                ),
                autofocus: true,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'yarn', child: Text('Yarn')),
                  DropdownMenuItem(value: 'hook', child: Text('Hook')),
                  DropdownMenuItem(value: 'needle', child: Text('Needle')),
                  DropdownMenuItem(
                      value: 'accessory', child: Text('Accessory')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) => selectedCategory = value!,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity (Optional)',
                  border: OutlineInputBorder(),
                ),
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
            onPressed: () {
              if (itemNameController.text.trim().isEmpty) {
                return;
              }
              final currentUser = ref.read(currentUserProvider);
              final userId = currentUser?.id ?? 'temp-user-id';
              final newItem = ShoppingItem(
                id: const Uuid().v4(),
                userId: userId,
                itemName: itemNameController.text.trim(),
                category: selectedCategory,
                quantity: quantityController.text.trim().isEmpty
                    ? null
                    : quantityController.text.trim(),
                notes: notesController.text.trim().isEmpty
                    ? null
                    : notesController.text.trim(),
                createdAt: DateTime.now(),
              );
              final repo = ref.read(shoppingListRepositoryProvider);
              if (repo.isAvailable) {
                repo.addShoppingItem(newItem);
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, ShoppingItem item) {
    final itemNameController = TextEditingController(text: item.itemName);
    final quantityController = TextEditingController(text: item.quantity ?? '');
    final notesController = TextEditingController(text: item.notes ?? '');
    String selectedCategory = item.category;

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppTheme.surfaceWarmCream,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Edit Shopping Item'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: itemNameController,
                decoration: const InputDecoration(
                  labelText: 'Item Name *',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'yarn', child: Text('Yarn')),
                  DropdownMenuItem(value: 'hook', child: Text('Hook')),
                  DropdownMenuItem(value: 'needle', child: Text('Needle')),
                  DropdownMenuItem(
                      value: 'accessory', child: Text('Accessory')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) => selectedCategory = value!,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: quantityController,
                decoration: const InputDecoration(
                  labelText: 'Quantity (Optional)',
                  border: OutlineInputBorder(),
                ),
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
            onPressed: () {
              if (itemNameController.text.trim().isEmpty) {
                return;
              }
              final updatedItem = item.copyWith(
                itemName: itemNameController.text.trim(),
                category: selectedCategory,
                quantity: quantityController.text.trim().isEmpty
                    ? null
                    : quantityController.text.trim(),
                notes: notesController.text.trim().isEmpty
                    ? null
                    : notesController.text.trim(),
              );
              final repo = ref.read(shoppingListRepositoryProvider);
              if (repo.isAvailable) {
                repo.updateShoppingItem(updatedItem);
              }
              Navigator.of(dialogContext).pop();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _ShoppingItemCard extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool isSelected;
  final bool isSelectionMode;
  final VoidCallback? onSelect;

  const _ShoppingItemCard({
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
    this.isSelected = false,
    this.isSelectionMode = false,
    this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: isSelectionMode
            ? Checkbox(
                value: isSelected,
                onChanged: (_) => onSelect?.call(),
              )
            : Checkbox(
                value: item.isCompleted,
                onChanged: (_) => onToggle(),
              ),
        title: Text(
          item.itemName,
          style: TextStyle(
            decoration: item.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: item.isCompleted
                ? AppTheme.textDarkCharcoal.withOpacity(0.5)
                : AppTheme.textDarkCharcoal,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.quantity != null) Text('Quantity: ${item.quantity}'),
            if (item.notes != null) Text(item.notes!),
            Text(
              item.category.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppTheme.primarySageGreen,
                  ),
            ),
          ],
        ),
        trailing: isSelectionMode
            ? null
            : PopupMenuButton(
                itemBuilder: (context) => [
                  PopupMenuItem(
                    onTap: onEdit,
                    child: const Text('Edit'),
                  ),
                  PopupMenuItem(
                    onTap: onDelete,
                    child: const Text('Delete'),
                  ),
                ],
              ),
        selected: isSelectionMode && isSelected,
        selectedTileColor: isSelectionMode && isSelected
            ? AppTheme.primarySageGreen.withOpacity(0.1)
            : null,
      ),
    );
  }
}
