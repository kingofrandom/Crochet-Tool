# File Storage Recommendation for Crochet Studio

## Overview
This document outlines the recommended approach for storing files, photos, and documents in the Crochet Studio app, maintaining the offline-first architecture.

## Recommended Architecture

### 1. **Storage Backend: Supabase Storage**
- ✅ Already partially implemented
- ✅ Scalable and reliable
- ✅ Integrated with Supabase Auth
- ✅ CDN for fast delivery
- ✅ Automatic image optimization available

### 2. **Storage Buckets Organization**

```
yarn-photos/          - Yarn stash photos
  └── {userId}/
      └── {timestamp}_{uuid}.jpg

pattern-photos/       - Pattern cover images
  └── {userId}/
      └── {timestamp}_{uuid}.jpg

project-photos/       - Project progress photos
  └── {userId}/
      └── {projectId}/
          └── {timestamp}_{uuid}.jpg

pattern-pdfs/         - Pattern PDF files
  └── {userId}/
      └── {patternId}/
          └── {filename}.pdf

project-files/        - Project-related files
  └── {userId}/
      └── {projectId}/
          └── {filename}
```

### 3. **Offline-First Strategy**

**Current Flow:**
1. User selects file → Stored locally temporarily
2. File path stored in PowerSync database
3. Upload to Supabase Storage when online
4. Update database with Supabase URL
5. Cache image locally for offline viewing

**Enhanced Flow:**
1. User selects file → Compress/validate locally
2. Store file metadata in PowerSync (local_path, status: 'pending')
3. Queue upload if offline
4. Upload with progress tracking when online
5. Update database with Supabase URL
6. Cache for offline access

### 4. **File Types to Support**

- **Images**: JPG, PNG, WebP (for photos)
- **PDFs**: PDF files (for patterns)
- **Future**: Videos (for project progress)

### 5. **Key Features to Implement**

#### A. Enhanced StorageRepository
- ✅ Support multiple file types
- ✅ Progress tracking callbacks
- ✅ Image compression before upload
- ✅ File size validation
- ✅ Retry logic for failed uploads
- ✅ Batch upload support

#### B. Offline Upload Queue
- Store pending uploads in PowerSync
- Automatic retry when connection restored
- Background sync service

#### C. Local Caching
- Use `cached_network_image` (already in use)
- Pre-cache important images
- Cache size management

#### D. File Picker Enhancements
- Support PDF file selection
- Multiple file selection
- File type filtering

## Implementation Priority

### Phase 1: Core Enhancements (High Priority)
1. ✅ Enhanced StorageRepository with progress tracking
2. ✅ Image compression before upload
3. ✅ PDF file support
4. ✅ Better error handling

### Phase 2: Advanced Features (Medium Priority)
1. Offline upload queue
2. Multiple photos per project
3. File size limits and validation
4. Upload progress indicators

### Phase 3: Optimization (Lower Priority)
1. Image optimization on Supabase
2. Automatic thumbnail generation
3. Background sync service
4. Cache management

## Technical Considerations

### Image Compression
- Use `flutter_image_compress` package
- Compress before upload to save bandwidth
- Maintain quality for display

### File Size Limits
- Images: Max 10MB per file
- PDFs: Max 50MB per file
- Total storage per user: Configurable

### Security
- User-scoped buckets (already implemented)
- Row Level Security (RLS) on Supabase
- File type validation
- Virus scanning (Supabase handles this)

### Performance
- Lazy loading for image lists
- Thumbnail generation for large images
- Progressive image loading
- CDN caching (Supabase provides this)

## Dependencies Needed

```yaml
dependencies:
  # Already have:
  image_picker: ^1.0.7
  cached_network_image: ^3.3.1
  
  # Need to add:
  file_picker: ^6.1.1        # For PDF and file selection
  flutter_image_compress: ^2.1.0  # For image compression
  path_provider: ^2.1.2      # Already have
```

## Database Schema Updates

### Add file_uploads table (optional, for offline queue):
```sql
CREATE TABLE file_uploads (
  id UUID PRIMARY KEY,
  user_id UUID NOT NULL,
  local_path TEXT NOT NULL,
  bucket TEXT NOT NULL,
  remote_path TEXT,
  file_type TEXT NOT NULL, -- 'image', 'pdf', etc.
  status TEXT NOT NULL, -- 'pending', 'uploading', 'completed', 'failed'
  entity_type TEXT, -- 'yarn', 'pattern', 'project'
  entity_id UUID,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW()
);
```

## Next Steps

1. Enhance StorageRepository with new features
2. Add file_picker for PDF support
3. Implement image compression
4. Add upload progress tracking
5. Create offline upload queue (optional)

