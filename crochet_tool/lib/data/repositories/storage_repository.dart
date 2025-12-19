import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageRepository {
  final SupabaseClient _supabaseClient;

  StorageRepository(this._supabaseClient);

  /// Upload an image file to Supabase Storage
  /// Returns the public URL of the uploaded file
  Future<String> uploadImage({
    required File file,
    required String bucket,
    required String path,
    String? userId,
  }) async {
    try {
      final fileExt = file.path.split('.').last;
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.$fileExt';
      final filePath = userId != null ? '$userId/$fileName' : fileName;

      await _supabaseClient.storage.from(bucket).upload(
            filePath,
            file,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final publicUrl =
          _supabaseClient.storage.from(bucket).getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Delete an image from Supabase Storage
  Future<void> deleteImage({
    required String bucket,
    required String path,
  }) async {
    try {
      await _supabaseClient.storage.from(bucket).remove([path]);
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }

  /// Get public URL for an image
  String getPublicUrl(String bucket, String path) {
    return _supabaseClient.storage.from(bucket).getPublicUrl(path);
  }
}
