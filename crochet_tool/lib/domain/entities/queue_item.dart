import 'package:freezed_annotation/freezed_annotation.dart';

part 'queue_item.freezed.dart';

@freezed
class QueueItem with _$QueueItem {
  const factory QueueItem({
    required String id,
    required String userId,
    required String itemType, // 'pattern', 'project'
    required String itemId, // ID of the pattern or project
    required String itemTitle,
    required int position, // Order in queue
    String? notes,
    required DateTime createdAt,
  }) = _QueueItem;

  factory QueueItem.fromJson(Map<String, Object?> json) {
    return QueueItem(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      itemType: json['item_type'] as String,
      itemId: json['item_id'] as String,
      itemTitle: json['item_title'] as String,
      position: json['position'] as int,
      notes: json['notes'] as String?,
      createdAt: _dateTimeFromJson(json['created_at']),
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
