import 'package:freezed_annotation/freezed_annotation.dart';

part 'yarn_stash.freezed.dart';
part 'yarn_stash.g.dart';

@freezed
class YarnStash with _$YarnStash {
  const factory YarnStash({
    required String id,
    required String userId,
    required String brand,
    required String colorway,
    String? dyeLot,
    required double quantity,
    required String weight,
    String? photoUrl,
    String? notes,
    String? purchaseLocation,
    double? purchasePrice,
    String? purchaseDate,
    double? yardage,
    String? fiberContent,
    String? createdAt,
    String? updatedAt,
  }) = _YarnStash;

  factory YarnStash.fromJson(Map<String, Object?> json) =>
      _$YarnStashFromJson(json);
}

