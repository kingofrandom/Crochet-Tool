import 'dart:io';

import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/pattern.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/providers/pattern_provider.dart';
import 'package:crochet_tool/presentation/providers/storage_provider.dart';
import 'package:crochet_tool/presentation/widgets/image_picker_widget.dart';
import 'package:crochet_tool/presentation/widgets/upload_progress_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class PatternAddScreen extends ConsumerStatefulWidget {
  const PatternAddScreen({super.key});

  @override
  ConsumerState<PatternAddScreen> createState() => _PatternAddScreenState();
}

class _PatternAddScreenState extends ConsumerState<PatternAddScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _designerController = TextEditingController();
  final _notesController = TextEditingController();
  final _sourceController = TextEditingController();

  String? _selectedDifficulty;
  String? _selectedCategory;
  String? _selectedImagePath;
  bool _isLoading = false;
  bool _isUploading = false;
  int _uploadProgress = 0;

  @override
  void dispose() {
    _titleController.dispose();
    _designerController.dispose();
    _notesController.dispose();
    _sourceController.dispose();
    super.dispose();
  }

  Future<void> _savePattern() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(effectiveUserIdProvider);
      final patternId = const Uuid().v4();
      String? photoUrl;

      if (_selectedImagePath != null) {
        setState(() {
          _isUploading = true;
          _uploadProgress = 0;
        });

        final uploadService = ref.read(uploadServiceProvider);
        final file = File(_selectedImagePath!);
        photoUrl = await uploadService.uploadFileWithQueue(
          file: file,
          bucket: 'pattern-photos',
          userId: userId,
          entityType: 'pattern',
          entityId: patternId,
          imageQuality: 85,
          onProgress: (progress) {
            setState(() => _uploadProgress = progress);
          },
        );
      }

      final pattern = Pattern(
        id: patternId,
        userId: userId,
        title: _titleController.text.trim(),
        designer: _emptyToNull(_designerController.text),
        difficulty: _selectedDifficulty,
        category: _selectedCategory,
        patternUrl: _emptyToNull(_sourceController.text),
        photoUrl: photoUrl,
        notes: _emptyToNull(_notesController.text),
        createdAt: DateTime.now(),
      );

      final repo = ref.read(patternRepositoryProvider);
      if (!repo.isAvailable) {
        throw UnsupportedError(
          'Database not available on web. Use mobile app.',
        );
      }

      await repo.addPattern(pattern);

      if (!mounted) return;

      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pattern saved.'),
          backgroundColor: AppTheme.primarySageGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding pattern: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Pattern')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.spacingLG),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                  boxShadow: AppTheme.shadowLG,
                ),
                padding: const EdgeInsets.all(AppTheme.spacingLG),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.pattern_outlined,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: AppTheme.spacingMD),
                    Expanded(
                      child: Text(
                        'Manual pattern entry is enough for beta. Add the facts you know now; imports can wait until they are end-to-end stable.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.spacingLG),
              ImagePickerWidget(
                onImageSelected: (imagePath) {
                  setState(() {
                    _selectedImagePath = imagePath;
                    _uploadProgress = 0;
                  });
                },
              ),
              if (_isUploading)
                Padding(
                  padding: const EdgeInsets.only(top: AppTheme.spacingMD),
                  child: UploadProgressWidget(
                    progress: _uploadProgress,
                    message: 'Uploading image...',
                  ),
                ),
              const SizedBox(height: AppTheme.spacingLG),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Pattern title *',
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
              const SizedBox(height: AppTheme.spacingMD),
              TextFormField(
                controller: _designerController,
                decoration: const InputDecoration(
                  labelText: 'Designer',
                  hintText: 'Optional',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              DropdownButtonFormField<String>(
                initialValue: _selectedDifficulty,
                decoration: const InputDecoration(
                  labelText: 'Difficulty',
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
                onChanged: (value) => setState(() {
                  _selectedDifficulty = value;
                }),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Category',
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
                onChanged: (value) => setState(() {
                  _selectedCategory = value;
                }),
              ),
              const SizedBox(height: AppTheme.spacingMD),
              TextFormField(
                controller: _sourceController,
                decoration: const InputDecoration(
                  labelText: 'Source link',
                  hintText: 'Optional',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: AppTheme.spacingMD),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Optional',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                minLines: 3,
                maxLines: 5,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              ElevatedButton.icon(
                onPressed: (_isLoading || _isUploading) ? null : _savePattern,
                icon: _isLoading
                    ? const SizedBox.shrink()
                    : const Icon(Icons.save_outlined),
                label: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Save pattern'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String? _emptyToNull(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
