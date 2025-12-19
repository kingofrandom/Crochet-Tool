import 'package:freezed_annotation/freezed_annotation.dart';

part 'pattern.freezed.dart';

@freezed
class Pattern with _$Pattern {
  const factory Pattern({
    required String id,
    required String userId,
    required String title,
    String? designer,
    String? difficulty, // 'beginner', 'intermediate', 'advanced'
    String? category, // 'amigurumi', 'blanket', 'garment', etc.
    String? patternUrl, // URL to pattern PDF or external link
    String? patternFilePath, // Local file path if downloaded
    String? photoUrl,
    String? notes,
    @Default(false) bool isPublic,
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _Pattern;

  factory Pattern.fromJson(Map<String, Object?> json) {
    return Pattern(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      designer: json['designer'] as String?,
      difficulty: json['difficulty'] as String?,
      category: json['category'] as String?,
      patternUrl: json['pattern_url'] as String?,
      patternFilePath: json['pattern_file_path'] as String?,
      photoUrl: json['photo_url'] as String?,
      notes: json['notes'] as String?,
      isPublic: (json['is_public'] as int? ?? 0) == 1,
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
