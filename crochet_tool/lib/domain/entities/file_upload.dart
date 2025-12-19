import 'package:freezed_annotation/freezed_annotation.dart';

part 'file_upload.freezed.dart';

@freezed
class FileUpload with _$FileUpload {
  const factory FileUpload({
    required String id,
    required String userId,
    required String localPath,
    required String bucket,
    String? remotePath,
    required String fileType, // 'image', 'pdf', etc.
    required String status, // 'pending', 'uploading', 'completed', 'failed'
    String? entityType, // 'yarn', 'pattern', 'project'
    String? entityId,
    String? errorMessage,
    @Default(0) int progress, // 0-100
    required DateTime createdAt,
    DateTime? updatedAt,
  }) = _FileUpload;

  factory FileUpload.fromJson(Map<String, Object?> json) {
    return FileUpload(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      localPath: json['local_path'] as String,
      bucket: json['bucket'] as String,
      remotePath: json['remote_path'] as String?,
      fileType: json['file_type'] as String,
      status: json['status'] as String,
      entityType: json['entity_type'] as String?,
      entityId: json['entity_id'] as String?,
      errorMessage: json['error_message'] as String?,
      progress: json['progress'] as int? ?? 0,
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
