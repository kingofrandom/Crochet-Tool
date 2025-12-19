import 'package:crochet_tool/data/repositories/shopping_list_repository.dart';
import 'package:crochet_tool/domain/entities/shopping_item.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'shopping_list_provider.g.dart';

@riverpod
ShoppingListRepository shoppingListRepository(ShoppingListRepositoryRef ref) {
  return ShoppingListRepository(ref.watch(databaseProvider));
}

@riverpod
Stream<List<ShoppingItem>> shoppingList(ShoppingListRef ref, String userId) {
  final repo = ref.watch(shoppingListRepositoryProvider);
  if (!repo.isAvailable) {
    return Stream.value([]);
  }
  return repo.watchShoppingList(userId);
}

