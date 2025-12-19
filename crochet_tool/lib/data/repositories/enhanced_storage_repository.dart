import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as path;

/// Upload callback type for progress tracking
typedef UploadProgressCallback = void Function(int bytesSent, int totalBytes);

/// Enhanced Storage Repository with compression, progress tracking, and multiple file types
class EnhancedStorageRepository {
  final SupabaseClient _supabaseClient;

  EnhancedStorageRepository(this._supabaseClient);

  /// Maximum file sizes
  static const int maxImageSize = 10 * 1024 * 1024; // 10MB
  static const int maxPdfSize = 50 * 1024 * 1024; // 50MB

  /// Compress image before upload
  Future<File?> _compressImage(File imageFile, {int quality = 85}) async {
    try {
      final filePath = imageFile.absolute.path;
      final lastIndex = filePath.lastIndexOf(RegExp(r'.jp'));
      final splitted = filePath.substring(0, lastIndex);
      final outPath = '${splitted}_compressed.jpg';

      final result = await FlutterImageCompress.compressAndGetFile(
        filePath,
        outPath,
        quality: quality,
        minWidth: 1920,
        minHeight: 1920,
      );

      if (result != null) {
        return File(result.path);
      }
      return null;
    } catch (e) {
      // If compression fails, return original file
      return imageFile;
    }
  }

  /// Validate file size
  void _validateFileSize(File file, String fileType) {
    final fileSize = file.lengthSync();
    final maxSize = fileType == 'pdf' ? maxPdfSize : maxImageSize;

    if (fileSize > maxSize) {
      throw Exception(
          'File size (${(fileSize / 1024 / 1024).toStringAsFixed(2)}MB) exceeds maximum allowed size (${(maxSize / 1024 / 1024).toStringAsFixed(0)}MB)');
    }
  }

  /// Get file type from extension
  String _getFileType(String filePath) {
    final ext = path.extension(filePath).toLowerCase();
    if (ext == '.pdf') return 'pdf';
    if (['.jpg', '.jpeg', '.png', '.webp', '.gif'].contains(ext)) {
      return 'image';
    }
    return 'other';
  }

  /// Upload an image file with compression
  /// Returns the public URL of the uploaded file
  Future<String> uploadImage({
    required File file,
    required String bucket,
    String? customPath,
    String? userId,
    int quality = 85,
    UploadProgressCallback? onProgress,
  }) async {
    try {
      // Validate file size
      _validateFileSize(file, 'image');

      // Compress image
      final compressedFile = await _compressImage(file, quality: quality);
      final fileToUpload = compressedFile ?? file;

      // Generate file path
      final fileExt = path.extension(fileToUpload.path).toLowerCase();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}$fileExt';
      final filePath =
          customPath ?? (userId != null ? '$userId/$fileName' : fileName);

      // Upload with progress tracking if callback provided
      if (onProgress != null) {
        // Supabase doesn't natively support progress, but we can simulate it
        // For now, we'll upload and call progress at start and end
        onProgress(0, fileToUpload.lengthSync());
        await _supabaseClient.storage.from(bucket).upload(
              filePath,
              fileToUpload,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );
        onProgress(fileToUpload.lengthSync(), fileToUpload.lengthSync());
      } else {
        await _supabaseClient.storage.from(bucket).upload(
              filePath,
              fileToUpload,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );
      }

      // Clean up compressed file if different from original
      if (compressedFile != null && compressedFile.path != file.path) {
        try {
          await compressedFile.delete();
        } catch (_) {
          // Ignore cleanup errors
        }
      }

      final publicUrl =
          _supabaseClient.storage.from(bucket).getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Upload a PDF file
  /// Returns the public URL of the uploaded file
  Future<String> uploadPdf({
    required File file,
    required String bucket,
    String? customPath,
    String? userId,
    UploadProgressCallback? onProgress,
  }) async {
    try {
      // Validate file size
      _validateFileSize(file, 'pdf');

      // Generate file path
      final fileName = path.basename(file.path);
      final filePath =
          customPath ?? (userId != null ? '$userId/$fileName' : fileName);

      // Upload
      if (onProgress != null) {
        onProgress(0, file.lengthSync());
        await _supabaseClient.storage.from(bucket).upload(
              filePath,
              file,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );
        onProgress(file.lengthSync(), file.lengthSync());
      } else {
        await _supabaseClient.storage.from(bucket).upload(
              filePath,
              file,
              fileOptions: const FileOptions(
                cacheControl: '3600',
                upsert: false,
              ),
            );
      }

      final publicUrl =
          _supabaseClient.storage.from(bucket).getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload PDF: $e');
    }
  }

  /// Upload any file type (auto-detects type)
  Future<String> uploadFile({
    required File file,
    required String bucket,
    String? customPath,
    String? userId,
    int imageQuality = 85,
    UploadProgressCallback? onProgress,
  }) async {
    final fileType = _getFileType(file.path);

    if (fileType == 'pdf') {
      return uploadPdf(
        file: file,
        bucket: bucket,
        customPath: customPath,
        userId: userId,
        onProgress: onProgress,
      );
    } else if (fileType == 'image') {
      return uploadImage(
        file: file,
        bucket: bucket,
        customPath: customPath,
        userId: userId,
        quality: imageQuality,
        onProgress: onProgress,
      );
    } else {
      throw Exception('Unsupported file type: ${path.extension(file.path)}');
    }
  }

  /// Delete a file from Supabase Storage
  Future<void> deleteFile({
    required String bucket,
    required String filePath,
  }) async {
    try {
      await _supabaseClient.storage.from(bucket).remove([filePath]);
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  /// Get public URL for a file
  String getPublicUrl(String bucket, String filePath) {
    return _supabaseClient.storage.from(bucket).getPublicUrl(filePath);
  }

  /// Download file to local storage (for offline access)
  Future<File> downloadFile({
    required String bucket,
    required String filePath,
    required String localPath,
  }) async {
    try {
      final bytes =
          await _supabaseClient.storage.from(bucket).download(filePath);
      final file = File(localPath);
      await file.writeAsBytes(bytes);
      return file;
    } catch (e) {
      throw Exception('Failed to download file: $e');
    }
  }

  /// Check if file exists
  Future<bool> fileExists({
    required String bucket,
    required String filePath,
  }) async {
    try {
      await _supabaseClient.storage.from(bucket).download(filePath);
      return true;
    } catch (_) {
      return false;
    }
  }
}
