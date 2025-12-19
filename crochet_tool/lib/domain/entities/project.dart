import 'package:freezed_annotation/freezed_annotation.dart';

part 'project.freezed.dart';

@freezed
class Project with _$Project {
  const factory Project({
    required String id,
    required String userId,
    required String title,
    required String status, // 'wip', 'finished', 'hibernating'
    String? patternPdfPath,
    required DateTime startedAt,
    String? notes,
    DateTime? completedAt,
    String? patternName,
    String? patternDesigner,
    String? difficulty, // 'beginner', 'intermediate', 'advanced'
  }) = _Project;

  factory Project.fromJson(Map<String, Object?> json) {
    final startedAtValue = json['started_at'];
    final completedAtValue = json['completed_at'];
    return Project(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String,
      status: json['status'] as String,
      patternPdfPath: json['pattern_pdf_path'] as String?,
      startedAt: _dateTimeFromJson(startedAtValue),
      notes: json['notes'] as String?,
      completedAt: completedAtValue != null ? _dateTimeFromJson(completedAtValue) : null,
      patternName: json['pattern_name'] as String?,
      patternDesigner: json['pattern_designer'] as String?,
      difficulty: json['difficulty'] as String?,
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
