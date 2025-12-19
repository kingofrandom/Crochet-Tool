import 'dart:io';
import 'package:crochet_tool/data/repositories/enhanced_storage_repository.dart';
import 'package:crochet_tool/data/repositories/file_upload_repository.dart';
import 'package:crochet_tool/domain/entities/file_upload.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';

/// Service for managing file uploads with offline queue support
class UploadService {
  final EnhancedStorageRepository _storageRepo;
  final FileUploadRepository _uploadRepo;
  final Connectivity _connectivity;

  UploadService(
    this._storageRepo,
    this._uploadRepo,
    this._connectivity,
  );

  /// Upload file with offline queue support
  /// If offline, queues the upload for later
  Future<String?> uploadFileWithQueue({
    required File file,
    required String bucket,
    required String userId,
    String? entityType,
    String? entityId,
    String? customPath,
    int imageQuality = 85,
    Function(int progress)? onProgress,
  }) async {
    final uploadId = const Uuid().v4();
    final fileType = _getFileType(file.path);

    // Check connectivity
    final connectivityResults = await _connectivity.checkConnectivity();
    final isOnline = !connectivityResults.contains(ConnectivityResult.none);

    if (!isOnline) {
      // Queue for later upload
      final upload = FileUpload(
        id: uploadId,
        userId: userId,
        localPath: file.path,
        bucket: bucket,
        fileType: fileType,
        status: 'pending',
        entityType: entityType,
        entityId: entityId,
        createdAt: DateTime.now(),
      );

      await _uploadRepo.addFileUpload(upload);
      return null; // Will be uploaded later
    }

    // Upload immediately
    try {
      // Update status to uploading
      final upload = FileUpload(
        id: uploadId,
        userId: userId,
        localPath: file.path,
        bucket: bucket,
        fileType: fileType,
        status: 'uploading',
        entityType: entityType,
        entityId: entityId,
        progress: 0,
        createdAt: DateTime.now(),
      );
      await _uploadRepo.addFileUpload(upload);

      // Track progress
      int lastProgress = 0;
      void progressCallback(int bytesSent, int totalBytes) {
        final progress = ((bytesSent / totalBytes) * 100).round();
        if (progress != lastProgress) {
          lastProgress = progress;
          onProgress?.call(progress);
          // Update progress in database
          _uploadRepo.updateFileUpload(upload.copyWith(progress: progress));
        }
      }

      // Upload file
      String? remoteUrl;
      if (fileType == 'pdf') {
        remoteUrl = await _storageRepo.uploadPdf(
          file: file,
          bucket: bucket,
          customPath: customPath,
          userId: userId,
          onProgress: progressCallback,
        );
      } else {
        remoteUrl = await _storageRepo.uploadImage(
          file: file,
          bucket: bucket,
          customPath: customPath,
          userId: userId,
          quality: imageQuality,
          onProgress: progressCallback,
        );
      }

      // Mark as completed
      await _uploadRepo.updateFileUpload(
        upload.copyWith(
          status: 'completed',
          remotePath: remoteUrl,
          progress: 100,
          updatedAt: DateTime.now(),
        ),
      );

      return remoteUrl;
    } catch (e) {
      // Mark as failed
      final upload = FileUpload(
        id: uploadId,
        userId: userId,
        localPath: file.path,
        bucket: bucket,
        fileType: fileType,
        status: 'failed',
        entityType: entityType,
        entityId: entityId,
        errorMessage: e.toString(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _uploadRepo.updateFileUpload(upload);
      rethrow;
    }
  }

  /// Process pending uploads (call when connection restored)
  Future<void> processPendingUploads(String userId) async {
    final pendingUploads = await _uploadRepo
        .watchPendingUploads(userId)
        .first
        .timeout(const Duration(seconds: 5));

    for (final upload in pendingUploads) {
      if (upload.status == 'pending' || upload.status == 'failed') {
        try {
          final file = File(upload.localPath);
          if (!await file.exists()) {
            // File no longer exists, remove from queue
            await _uploadRepo.deleteFileUpload(upload.id);
            continue;
          }

          // Update to uploading
          await _uploadRepo.updateFileUpload(
            upload.copyWith(status: 'uploading', progress: 0),
          );

          // Upload file
          String? remoteUrl;
          if (upload.fileType == 'pdf') {
            remoteUrl = await _storageRepo.uploadPdf(
              file: file,
              bucket: upload.bucket,
              userId: userId,
            );
          } else {
            remoteUrl = await _storageRepo.uploadImage(
              file: file,
              bucket: upload.bucket,
              userId: userId,
            );
          }

          // Mark as completed
          await _uploadRepo.updateFileUpload(
            upload.copyWith(
              status: 'completed',
              remotePath: remoteUrl,
              progress: 100,
              updatedAt: DateTime.now(),
            ),
          );
        } catch (e) {
          // Mark as failed
          await _uploadRepo.updateFileUpload(
            upload.copyWith(
              status: 'failed',
              errorMessage: e.toString(),
              updatedAt: DateTime.now(),
            ),
          );
        }
      }
    }
  }

  String _getFileType(String filePath) {
    final ext = filePath.split('.').last.toLowerCase();
    if (ext == 'pdf') return 'pdf';
    if (['jpg', 'jpeg', 'png', 'webp', 'gif'].contains(ext)) {
      return 'image';
    }
    return 'other';
  }
}
