import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/widgets/upload_progress_widget.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Enhanced image picker with upload progress support
class EnhancedImagePickerWidget extends StatefulWidget {
  final Function(String?) onImageSelected;
  final Function(int)? onUploadProgress;
  final String? initialImageUrl;
  final bool showProgress;

  const EnhancedImagePickerWidget({
    super.key,
    required this.onImageSelected,
    this.onUploadProgress,
    this.initialImageUrl,
    this.showProgress = true,
  });

  @override
  State<EnhancedImagePickerWidget> createState() =>
      _EnhancedImagePickerWidgetState();
}

class _EnhancedImagePickerWidgetState extends State<EnhancedImagePickerWidget> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  int _uploadProgress = 0;
  bool _isUploading = false;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _uploadProgress = 0;
        });
        widget.onImageSelected(image.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Method to update progress from parent widget
  void updateProgress(int progress) {
    setState(() {
      _uploadProgress = progress;
      _isUploading = progress > 0 && progress < 100;
    });
    widget.onUploadProgress?.call(progress);
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            if (_selectedImage != null || widget.initialImageUrl != null)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Remove Image',
                    style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _selectedImage = null;
                    _uploadProgress = 0;
                  });
                  widget.onImageSelected(null);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = _selectedImage != null || widget.initialImageUrl != null;

    return Column(
      children: [
        GestureDetector(
          onTap: _isUploading ? null : _showImageSourceDialog,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.surfaceWarmCream,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.textDarkCharcoal.withValues(alpha: 0.2),
              ),
            ),
            child: hasImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _selectedImage != null
                            ? Image.file(
                                _selectedImage!,
                                fit: BoxFit.cover,
                              )
                            : widget.initialImageUrl != null
                                ? CachedNetworkImage(
                                    imageUrl: widget.initialImageUrl!,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: AppTheme.surfaceWarmCream,
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        const Center(
                                      child: Icon(Icons.error),
                                    ),
                                  )
                                : const SizedBox(),
                      ),
                      if (!_isUploading)
                        Positioned(
                          top: 8,
                          right: 8,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.edit, color: Colors.white),
                              onPressed: _showImageSourceDialog,
                            ),
                          ),
                        ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate,
                        size: 48,
                        color: AppTheme.textDarkCharcoal.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to add photo',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textDarkCharcoal
                                  .withValues(alpha: 0.7),
                            ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_isUploading && widget.showProgress)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: UploadProgressWidget(
              progress: _uploadProgress,
              message: 'Uploading image...',
            ),
          ),
      ],
    );
  }
}
