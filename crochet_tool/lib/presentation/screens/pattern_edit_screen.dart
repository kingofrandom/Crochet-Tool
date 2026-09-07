import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/widgets/image_picker_widget.dart';
import 'package:crochet_tool/presentation/providers/storage_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/widgets/upload_progress_widget.dart';

class PatternEditScreen extends ConsumerStatefulWidget {
  final String patternId;
  const PatternEditScreen({super.key, required this.patternId});

  @override
  ConsumerState<PatternEditScreen> createState() => _PatternEditScreenState();
}

class _PatternEditScreenState extends ConsumerState<PatternEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _designerController;
  late TextEditingController _notesController;
  late TextEditingController _patternUrlController;

  String? _selectedDifficulty;
  String? _selectedCategory;
  String? _selectedImagePath;
  String? _currentPhotoUrl;
  bool _isLoading = false;
  bool _isUploading = false;
  int _uploadProgress = 0;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _designerController = TextEditingController();
    _notesController = TextEditingController();
    _patternUrlController = TextEditingController();
    _loadPatternData();
  }

  Future<void> _loadPatternData() async {
    final patternAsync =
        await ref.read(patternProvider(widget.patternId).future);
    if (patternAsync != null) {
      setState(() {
        _titleController.text = patternAsync.title;
        _designerController.text = patternAsync.designer ?? '';
        _notesController.text = patternAsync.notes ?? '';
        _patternUrlController.text = patternAsync.patternUrl ?? '';
        _selectedDifficulty = patternAsync.difficulty;
        _selectedCategory = patternAsync.category;
        _currentPhotoUrl = patternAsync.photoUrl;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _designerController.dispose();
    _notesController.dispose();
    _patternUrlController.dispose();
    super.dispose();
  }

  Future<void> _savePattern() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final patternAsync =
          await ref.read(patternProvider(widget.patternId).future);
      if (patternAsync == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pattern not found')),
          );
        }
        return;
      }

      String? photoUrl = _currentPhotoUrl;

      // Upload new image if selected
      if (_selectedImagePath != null) {
        setState(() {
          _isUploading = true;
          _uploadProgress = 0;
        });
        try {
          final uploadService = ref.read(uploadServiceProvider);
          final userId = ref.read(effectiveUserIdProvider);

          final file = File(_selectedImagePath!);
          photoUrl = await uploadService.uploadFileWithQueue(
            file: file,
            bucket: 'pattern-photos',
            userId: userId,
            entityType: 'pattern',
            entityId: widget.patternId,
            imageQuality: 85,
            onProgress: (progress) {
              setState(() {
                _uploadProgress = progress;
              });
            },
          );

          // If null, file was queued for later upload (offline)
          if (photoUrl == null) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                      'Image will be uploaded when connection is restored'),
                  backgroundColor: AppTheme.primarySageGreen,
                ),
              );
            }
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Photo upload is unavailable in this beta build. Saved pattern changes without the new photo.',
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          photoUrl = _currentPhotoUrl;
        } finally {
          setState(() {
            _isUploading = false;
          });
        }
      }

      final updatedPattern = patternAsync.copyWith(
        title: _titleController.text.trim(),
        designer: _designerController.text.trim().isEmpty
            ? null
            : _designerController.text.trim(),
        difficulty: _selectedDifficulty,
        category: _selectedCategory,
        patternUrl: _patternUrlController.text.trim().isEmpty
            ? null
            : _patternUrlController.text.trim(),
        photoUrl: photoUrl,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(patternRepositoryProvider);
      if (!repo.isAvailable) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Database not available')),
          );
        }
        return;
      }

      await repo.updatePattern(updatedPattern);

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pattern updated!'),
            backgroundColor: AppTheme.primarySageGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating pattern: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Pattern'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ImagePickerWidget(
                onImageSelected: (imagePath) {
                  setState(() {
                    _selectedImagePath = imagePath;
                    _uploadProgress = 0;
                    if (imagePath == null) {
                      _currentPhotoUrl = null;
                    }
                  });
                },
                initialImageUrl: _currentPhotoUrl,
              ),
              if (_isUploading)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: UploadProgressWidget(
                    progress: _uploadProgress,
                    message: 'Uploading image...',
                  ),
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Pattern Title *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a pattern title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _designerController,
                decoration: const InputDecoration(
                  labelText: 'Designer (Optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedDifficulty,
                decoration: const InputDecoration(
                  labelText: 'Difficulty (Optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: 'beginner', child: Text('Beginner')),
                  DropdownMenuItem(
                      value: 'intermediate', child: Text('Intermediate')),
                  DropdownMenuItem(value: 'advanced', child: Text('Advanced')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedDifficulty = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category (Optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                items: const [
                  DropdownMenuItem(
                      value: 'amigurumi', child: Text('Amigurumi')),
                  DropdownMenuItem(value: 'bag', child: Text('Bag')),
                  DropdownMenuItem(value: 'blanket', child: Text('Blanket')),
                  DropdownMenuItem(value: 'garment', child: Text('Garment')),
                  DropdownMenuItem(
                      value: 'accessory', child: Text('Accessory')),
                  DropdownMenuItem(value: 'home', child: Text('Home Decor')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _patternUrlController,
                decoration: const InputDecoration(
                  labelText: 'Pattern URL (Optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: (_isLoading || _isUploading) ? null : _savePattern,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                child: (_isLoading || _isUploading)
                    ? const CircularProgressIndicator(
                        color: AppTheme.surfaceWarmCream,
                      )
                    : const Text(
                        'Save Changes',
                        style: TextStyle(fontSize: 18),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
