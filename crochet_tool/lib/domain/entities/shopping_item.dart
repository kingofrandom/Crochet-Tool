import 'package:freezed_annotation/freezed_annotation.dart';

part 'shopping_item.freezed.dart';

@freezed
class ShoppingItem with _$ShoppingItem {
  const factory ShoppingItem({
    required String id,
    required String userId,
    required String itemName,
    required String category, // 'yarn', 'hook', 'needle', 'accessory', 'other'
    String? quantity,
    String? notes,
    @Default(false) bool isCompleted,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _ShoppingItem;

  factory ShoppingItem.fromJson(Map<String, Object?> json) {
    return ShoppingItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      itemName: json['item_name'] as String,
      category: json['category'] as String,
      quantity: json['quantity'] as String?,
      notes: json['notes'] as String?,
      isCompleted: (json['is_completed'] as int? ?? 0) == 1,
      createdAt: _dateTimeFromJson(json['created_at']),
      updatedAt: json['updated_at'] != null
          ? _dateTimeFromJson(json['updated_at'])
          : null,
    );
  }
}

DateTime _dateTimeFromJson(dynamic value) {
  if (value is String) {
    return DateTime.parse(value);
  }
  if (value is DateTime) {
    return value;
  }
  return DateTime.now();
}
