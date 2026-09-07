import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/data/repositories/yarn_stash_repository.dart';
import 'package:crochet_tool/domain/entities/yarn_stash.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:crochet_tool/presentation/widgets/image_picker_widget.dart';
import 'package:crochet_tool/presentation/providers/storage_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/widgets/upload_progress_widget.dart';

class AddYarnSheet extends ConsumerStatefulWidget {
  const AddYarnSheet({super.key});

  @override
  ConsumerState<AddYarnSheet> createState() => _AddYarnSheetState();
}

class _AddYarnSheetState extends ConsumerState<AddYarnSheet> {
  final _formKey = GlobalKey<FormState>();
  final _brandController = TextEditingController();
  final _colorwayController = TextEditingController();
  final _dyeLotController = TextEditingController();
  final _quantityController = TextEditingController();
  final _weightController = TextEditingController();

  String _selectedWeight = 'Worsted';
  bool _isLoading = false;
  String? _selectedImagePath;
  String? _uploadedImageUrl;
  int _uploadProgress = 0;
  bool _isUploading = false;

  final List<String> _weightOptions = [
    'Lace',
    'Fingering',
    'Sport',
    'DK',
    'Worsted',
    'Aran',
    'Bulky',
    'Super Bulky',
  ];

  @override
  void initState() {
    super.initState();
    _quantityController.text = '1';
  }

  @override
  void dispose() {
    _brandController.dispose();
    _colorwayController.dispose();
    _dyeLotController.dispose();
    _quantityController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _saveYarn() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(effectiveUserIdProvider);
      final yarnId = const Uuid().v4();

      // Upload image if selected
      String? photoUrl = _uploadedImageUrl;
      if (_selectedImagePath != null && photoUrl == null) {
        try {
          setState(() {
            _isUploading = true;
            _uploadProgress = 0;
          });

          final uploadService = ref.read(uploadServiceProvider);

          final file = File(_selectedImagePath!);
          photoUrl = await uploadService.uploadFileWithQueue(
            file: file,
            bucket: 'yarn-photos',
            userId: userId,
            entityType: 'yarn',
            entityId: yarnId,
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
          // Continue without image if upload fails
          debugPrint('Image upload failed: $e');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Image upload failed: $e'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        } finally {
          setState(() {
            _isUploading = false;
          });
        }
      }

      final now = DateTime.now().toIso8601String();
      final yarn = YarnStash(
        id: yarnId,
        userId: userId,
        brand: _brandController.text.trim(),
        colorway: _colorwayController.text.trim(),
        dyeLot: _dyeLotController.text.trim().isEmpty
            ? null
            : _dyeLotController.text.trim(),
        quantity: double.tryParse(_quantityController.text) ?? 0.0,
        weight: _selectedWeight,
        photoUrl: photoUrl,
        notes: null,
        purchaseLocation: null,
        purchasePrice: null,
        purchaseDate: null,
        yardage: null,
        fiberContent: null,
        createdAt: now,
        updatedAt: now,
      );

      final db = ref.read(databaseProvider);
      if (db == null) {
        throw UnsupportedError(
            'Database not available on web. Use mobile app.');
      }
      final repository = YarnStashRepository(db);
      await repository.addYarnStash(yarn);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yarn added to stash!'),
            backgroundColor: AppTheme.primarySageGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding yarn: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _adjustQuantity(double delta) {
    final current = double.tryParse(_quantityController.text) ?? 1;
    final next = (current + delta).clamp(0.25, 999).toDouble();
    _quantityController.text = next == next.roundToDouble()
        ? next.toInt().toString()
        : next.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Yarn to Stash'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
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
                      Icons.inventory_2_outlined,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: AppTheme.spacingMD),
                    Expanded(
                      child: Text(
                        'Quick capture is enough for beta: add a photo if helpful, then brand/name, weight, and quantity. Colorway and dye lot can wait.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ImagePickerWidget(
                onImageSelected: (imagePath) {
                  setState(() {
                    _selectedImagePath = imagePath;
                    _uploadedImageUrl = null;
                    _uploadProgress = 0;
                  });
                },
                initialImageUrl: _uploadedImageUrl,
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
                controller: _brandController,
                decoration: const InputDecoration(
                  labelText: 'Yarn name or brand *',
                  hintText: 'e.g., Red Heart Super Saver',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a brand';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _colorwayController,
                decoration: const InputDecoration(
                  labelText: 'Colorway',
                  hintText: 'Optional, e.g., Cherry Red',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, constraints) {
                  final useStackedControls =
                      MediaQuery.textScalerOf(context).scale(1) >= 1.6 ||
                          constraints.maxWidth < 420;
                  final quantityControls = Row(
                    children: [
                      IconButton.filledTonal(
                        onPressed: () => setState(() => _adjustQuantity(-1)),
                        icon: const Icon(Icons.remove),
                        tooltip: 'Decrease quantity',
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          decoration: const InputDecoration(
                            labelText: 'Quantity *',
                            hintText: 'Number of skeins',
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(12)),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Required';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Enter a number';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(
                        onPressed: () => setState(() => _adjustQuantity(1)),
                        icon: const Icon(Icons.add),
                        tooltip: 'Increase quantity',
                      ),
                    ],
                  );
                  final weightDropdown = DropdownButtonFormField<String>(
                    initialValue: _selectedWeight,
                    decoration: const InputDecoration(
                      labelText: 'Weight *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    items: _weightOptions.map((weight) {
                      return DropdownMenuItem(
                        value: weight,
                        child: Text(weight),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedWeight = value);
                      }
                    },
                  );

                  if (useStackedControls) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        quantityControls,
                        const SizedBox(height: 16),
                        weightDropdown,
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(flex: 3, child: quantityControls),
                      const SizedBox(width: 16),
                      Expanded(flex: 2, child: weightDropdown),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('More details'),
                children: [
                  TextFormField(
                    controller: _dyeLotController,
                    decoration: const InputDecoration(
                      labelText: 'Dye Lot',
                      hintText: 'Optional',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveYarn,
                icon: _isLoading
                    ? const SizedBox.shrink()
                    : const Icon(Icons.add),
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
                    : const Text('Add to stash'),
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
