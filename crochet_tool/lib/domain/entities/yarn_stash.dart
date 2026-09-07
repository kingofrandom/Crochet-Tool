// Freezed reads JsonKey annotations from constructor parameters.
// The analyzer flags that generated-model pattern without this ignore.
// ignore_for_file: invalid_annotation_target

import 'package:freezed_annotation/freezed_annotation.dart';

part 'yarn_stash.freezed.dart';
part 'yarn_stash.g.dart';

@freezed
class YarnStash with _$YarnStash {
  const factory YarnStash({
    required String id,
    @JsonKey(name: 'user_id') required String userId,
    required String brand,
    required String colorway,
    @JsonKey(name: 'dye_lot') String? dyeLot,
    required double quantity,
    required String weight,
    @JsonKey(name: 'photo_url') String? photoUrl,
    String? notes,
    @JsonKey(name: 'purchase_location') String? purchaseLocation,
    @JsonKey(name: 'purchase_price') double? purchasePrice,
    @JsonKey(name: 'purchase_date') String? purchaseDate,
    double? yardage,
    @JsonKey(name: 'fiber_content') String? fiberContent,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,
  }) = _YarnStash;

  factory YarnStash.fromJson(Map<String, Object?> json) =>
      _$YarnStashFromJson(json);
}
