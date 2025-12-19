import 'package:crochet_tool/domain/entities/file_upload.dart';
import 'package:powersync/powersync.dart';

class FileUploadRepository {
  final PowerSyncDatabase? _db;

  FileUploadRepository(this._db);

  bool get isAvailable => _db != null;

  /// Watch all pending/uploading file uploads for a user
  Stream<List<FileUpload>> watchPendingUploads(String userId) {
    if (_db == null) {
      return Stream.value([]);
    }
    return _db
        .watch(
            'SELECT * FROM file_uploads WHERE user_id = "$userId" AND status IN ("pending", "uploading") ORDER BY created_at ASC')
        .map((rows) => rows.map((row) => FileUpload.fromJson(row)).toList());
  }

  /// Add a new file upload to the queue
  Future<void> addFileUpload(FileUpload upload) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute(
      'INSERT INTO file_uploads (id, user_id, local_path, bucket, remote_path, file_type, status, entity_type, entity_id, error_message, progress, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      [
        upload.id,
        upload.userId,
        upload.localPath,
        upload.bucket,
        upload.remotePath,
        upload.fileType,
        upload.status,
        upload.entityType,
        upload.entityId,
        upload.errorMessage,
        upload.progress,
        upload.createdAt.toIso8601String(),
        upload.updatedAt?.toIso8601String(),
      ],
    );
  }

  /// Update file upload status
  Future<void> updateFileUpload(FileUpload upload) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    final now = DateTime.now().toIso8601String();
    await _db.execute(
      'UPDATE file_uploads SET status = ?, remote_path = ?, progress = ?, error_message = ?, updated_at = ? WHERE id = ?',
      [
        upload.status,
        upload.remotePath,
        upload.progress,
        upload.errorMessage,
        now,
        upload.id,
      ],
    );
  }

  /// Delete a file upload record
  Future<void> deleteFileUpload(String id) async {
    if (_db == null) {
      throw UnsupportedError('Database not available on web. Use mobile app.');
    }
    await _db.execute('DELETE FROM file_uploads WHERE id = ?', [id]);
  }
}
