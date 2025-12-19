# Enhanced Storage Implementation Guide

## Overview
The enhanced storage system provides:
- ✅ Image compression before upload
- ✅ PDF file support
- ✅ Upload progress tracking
- ✅ Offline upload queue
- ✅ Automatic retry on connection restore
- ✅ File size validation

## Architecture

### Components

1. **EnhancedStorageRepository** - Handles file uploads with compression
2. **FileUploadRepository** - Manages upload queue in PowerSync
3. **UploadService** - Orchestrates uploads with offline support
4. **Storage Providers** - Riverpod providers for dependency injection

### Storage Buckets

- `yarn-photos/` - Yarn stash photos
- `pattern-photos/` - Pattern cover images  
- `pattern-pdfs/` - Pattern PDF files
- `project-photos/` - Project progress photos
- `project-files/` - Other project files

## Usage Examples

### Basic Image Upload

```dart
import 'package:crochet_tool/presentation/providers/storage_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

// In your widget
final uploadService = ref.read(uploadServiceProvider);
final currentUser = ref.read(currentUserProvider);
final userId = currentUser?.id ?? 'temp-user-id';

try {
  final url = await uploadService.uploadFileWithQueue(
    file: File(imagePath),
    bucket: 'yarn-photos',
    userId: userId,
    entityType: 'yarn',
    entityId: yarnId,
    imageQuality: 85,
    onProgress: (progress) {
      // Update UI with progress
      setState(() => _uploadProgress = progress);
    },
  );
  
  if (url != null) {
    // Upload completed immediately
    print('File uploaded: $url');
  } else {
    // Queued for later (offline)
    print('File queued for upload');
  }
} catch (e) {
  print('Upload failed: $e');
}
```

### PDF Upload

```dart
final url = await uploadService.uploadFileWithQueue(
  file: File(pdfPath),
  bucket: 'pattern-pdfs',
  userId: userId,
  entityType: 'pattern',
  entityId: patternId,
);
```

### Using PDF Picker Widget

```dart
import 'package:crochet_tool/presentation/widgets/pdf_picker_widget.dart';

PdfPickerWidget(
  onFileSelected: (file) {
    if (file != null) {
      // Handle PDF file
      _uploadPdf(file);
    }
  },
  currentFileUrl: pattern.patternUrl,
)
```

### Using Upload Progress Widget

```dart
import 'package:crochet_tool/presentation/widgets/upload_progress_widget.dart';

if (_isUploading) {
  UploadProgressWidget(
    progress: _uploadProgress,
    message: 'Uploading image...',
  )
}
```

### Processing Pending Uploads

Call this when connection is restored:

```dart
final uploadService = ref.read(uploadServiceProvider);
final currentUser = ref.read(currentUserProvider);
final userId = currentUser?.id ?? 'temp-user-id';

await uploadService.processPendingUploads(userId);
```

## Migration from Old StorageRepository

### Before:
```dart
final storageRepo = StorageRepository(supabase);
final url = await storageRepo.uploadImage(
  file: file,
  bucket: 'yarn-photos',
  path: 'yarn_${uuid}.jpg',
  userId: userId,
);
```

### After:
```dart
final uploadService = ref.read(uploadServiceProvider);
final url = await uploadService.uploadFileWithQueue(
  file: file,
  bucket: 'yarn-photos',
  userId: userId,
  entityType: 'yarn',
  entityId: yarnId,
);
```

## Features

### Image Compression
- Automatically compresses images before upload
- Configurable quality (default: 85%)
- Max dimensions: 1920x1920
- Reduces bandwidth and storage costs

### File Size Limits
- Images: Max 10MB
- PDFs: Max 50MB
- Validation before upload

### Offline Support
- Files queued when offline
- Automatic retry when connection restored
- Progress tracking maintained

### Error Handling
- Detailed error messages
- Failed uploads marked in queue
- Retry capability

## Database Schema

The `file_uploads` table tracks all uploads:

```sql
CREATE TABLE file_uploads (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL,
  local_path TEXT NOT NULL,
  bucket TEXT NOT NULL,
  remote_path TEXT,
  file_type TEXT NOT NULL,
  status TEXT NOT NULL, -- 'pending', 'uploading', 'completed', 'failed'
  entity_type TEXT,
  entity_id TEXT,
  error_message TEXT,
  progress INTEGER DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT
);
```

## Next Steps

1. Update existing screens to use `UploadService`
2. Add connection monitoring to auto-process pending uploads
3. Add upload status indicators in UI
4. Implement batch upload for multiple files

