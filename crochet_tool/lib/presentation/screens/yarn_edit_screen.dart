import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/data/repositories/yarn_stash_repository.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:crochet_tool/presentation/providers/yarn_stash_provider.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';

// Temporary helper - will be replaced with proper auth
const String tempUserId = 'temp-user-id';

class YarnEditScreen extends ConsumerStatefulWidget {
  final String yarnId;

  const YarnEditScreen({
    super.key,
    required this.yarnId,
  });

  @override
  ConsumerState<YarnEditScreen> createState() => _YarnEditScreenState();
}

class _YarnEditScreenState extends ConsumerState<YarnEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _brandController;
  late final TextEditingController _colorwayController;
  late final TextEditingController _dyeLotController;
  late final TextEditingController _quantityController;
  late final TextEditingController _notesController;
  late final TextEditingController _purchaseLocationController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _yardageController;
  late final TextEditingController _fiberContentController;
  
  String _selectedWeight = 'Worsted';
  bool _isLoading = false;
  String? _selectedImagePath;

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
    _brandController = TextEditingController();
    _colorwayController = TextEditingController();
    _dyeLotController = TextEditingController();
    _quantityController = TextEditingController();
    _notesController = TextEditingController();
    _purchaseLocationController = TextEditingController();
    _purchasePriceController = TextEditingController();
    _yardageController = TextEditingController();
    _fiberContentController = TextEditingController();
    // Load yarn data asynchronously
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadYarnData());
  }

  Future<void> _loadYarnData() async {
    final userId = ref.read(currentUserProvider)?.id ?? tempUserId;
    final yarnStashList = await ref.read(yarnStashListProvider(userId).future);
    final yarn = yarnStashList.firstWhere((y) => y.id == widget.yarnId);
    
    setState(() {
      _brandController.text = yarn.brand;
      _colorwayController.text = yarn.colorway;
      _dyeLotController.text = yarn.dyeLot ?? '';
      _quantityController.text = yarn.quantity.toString();
      _notesController.text = yarn.notes ?? '';
      _purchaseLocationController.text = yarn.purchaseLocation ?? '';
      _purchasePriceController.text = yarn.purchasePrice?.toString() ?? '';
      _yardageController.text = yarn.yardage?.toString() ?? '';
      _fiberContentController.text = yarn.fiberContent ?? '';
      _selectedWeight = yarn.weight;
      _selectedImagePath = yarn.photoUrl;
    });
  }

  @override
  void dispose() {
    _brandController.dispose();
    _colorwayController.dispose();
    _dyeLotController.dispose();
    _quantityController.dispose();
    _notesController.dispose();
    _purchaseLocationController.dispose();
    _purchasePriceController.dispose();
    _yardageController.dispose();
    _fiberContentController.dispose();
    super.dispose();
  }

  Future<void> _saveYarn() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(currentUserProvider)?.id ?? tempUserId;
      final yarnStashList = await ref.read(yarnStashListProvider(userId).future);
      final existingYarn = yarnStashList.firstWhere((y) => y.id == widget.yarnId);
      
      final updatedYarn = existingYarn.copyWith(
        brand: _brandController.text.trim(),
        colorway: _colorwayController.text.trim(),
        dyeLot: _dyeLotController.text.trim().isEmpty 
            ? null 
            : _dyeLotController.text.trim(),
        quantity: double.tryParse(_quantityController.text) ?? 0.0,
        weight: _selectedWeight,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        purchaseLocation: _purchaseLocationController.text.trim().isEmpty 
            ? null 
            : _purchaseLocationController.text.trim(),
        purchasePrice: _purchasePriceController.text.trim().isEmpty
            ? null
            : double.tryParse(_purchasePriceController.text),
        yardage: _yardageController.text.trim().isEmpty
            ? null
            : double.tryParse(_yardageController.text),
        fiberContent: _fiberContentController.text.trim().isEmpty
            ? null
            : _fiberContentController.text.trim(),
        updatedAt: DateTime.now().toIso8601String(),
      );

      final db = ref.read(databaseProvider);
      if (db == null) {
        throw UnsupportedError('Database not available on web. Use mobile app.');
      }
      final repository = YarnStashRepository(db);
      await repository.updateYarnStash(updatedYarn);

      if (mounted) {
        context.pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yarn updated!'),
            backgroundColor: AppTheme.primarySageGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating yarn: $e'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Yarn'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Photo - will be loaded from yarn data
              if (_selectedImagePath != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Image.network(
                    _selectedImagePath!,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),
              
              TextFormField(
                controller: _brandController,
                decoration: const InputDecoration(
                  labelText: 'Brand *',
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
                  labelText: 'Colorway *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a colorway';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dyeLotController,
                decoration: const InputDecoration(
                  labelText: 'Dye Lot (optional)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _quantityController,
                      decoration: const InputDecoration(
                        labelText: 'Quantity *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(12)),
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
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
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
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yardageController,
                decoration: const InputDecoration(
                  labelText: 'Yardage (optional)',
                  hintText: 'Total yards/meters',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fiberContentController,
                decoration: const InputDecoration(
                  labelText: 'Fiber Content (optional)',
                  hintText: 'e.g., 100% Wool, 80% Acrylic 20% Wool',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purchaseLocationController,
                decoration: const InputDecoration(
                  labelText: 'Purchase Location (optional)',
                  hintText: 'Where you bought it',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _purchasePriceController,
                decoration: const InputDecoration(
                  labelText: 'Purchase Price (optional)',
                  hintText: 'Price paid',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Personal notes about this yarn',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isLoading ? null : _saveYarn,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('Save Changes'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


