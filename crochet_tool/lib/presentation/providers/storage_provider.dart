import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crochet_tool/core/supabase/supabase.dart';
import 'package:crochet_tool/data/repositories/enhanced_storage_repository.dart';
import 'package:crochet_tool/data/repositories/file_upload_repository.dart';
import 'package:crochet_tool/data/services/upload_service.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'storage_provider.g.dart';

@riverpod
EnhancedStorageRepository enhancedStorageRepository(
    EnhancedStorageRepositoryRef ref) {
  try {
    return EnhancedStorageRepository(supabase);
  } catch (e) {
    // If supabase not initialized, this will throw when used
    // But at least the provider won't crash on creation
    rethrow;
  }
}

@riverpod
FileUploadRepository fileUploadRepository(FileUploadRepositoryRef ref) {
  return FileUploadRepository(ref.watch(databaseProvider));
}

@riverpod
UploadService uploadService(UploadServiceRef ref) {
  return UploadService(
    ref.watch(enhancedStorageRepositoryProvider),
    ref.watch(fileUploadRepositoryProvider),
    Connectivity(),
  );
}
