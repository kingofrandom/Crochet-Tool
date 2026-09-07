import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/data/repositories/counter_repository.dart';
import 'package:crochet_tool/data/repositories/project_repository.dart';
import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/presentation/providers/auth_provider.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';

class AddProjectSheet extends ConsumerStatefulWidget {
  const AddProjectSheet({
    super.key,
    this.initialTitle,
    this.initialPatternName,
    this.initialPatternDesigner,
  });

  final String? initialTitle;
  final String? initialPatternName;
  final String? initialPatternDesigner;

  @override
  ConsumerState<AddProjectSheet> createState() => _AddProjectSheetState();
}

class _AddProjectSheetState extends ConsumerState<AddProjectSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _patternNameController = TextEditingController();
  final _patternDesignerController = TextEditingController();
  String _selectedStatus = 'wip';
  String? _selectedDifficulty;
  bool _createStarterCounter = true;
  bool _isLoading = false;

  static const _statusOptions = [
    ('wip', 'Active'),
    ('hibernating', 'Paused'),
    ('finished', 'Finished'),
  ];

  static const _difficultyOptions = [
    ('beginner', 'Beginner'),
    ('intermediate', 'Intermediate'),
    ('advanced', 'Advanced'),
  ];

  @override
  void initState() {
    super.initState();
    _titleController.text =
        widget.initialTitle ?? widget.initialPatternName ?? '';
    _patternNameController.text = widget.initialPatternName ?? '';
    _patternDesignerController.text = widget.initialPatternDesigner ?? '';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _patternNameController.dispose();
    _patternDesignerController.dispose();
    super.dispose();
  }

  Future<void> _saveProject() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = ref.read(effectiveUserIdProvider);
      const uuid = Uuid();
      final projectId = uuid.v4();
      final project = Project(
        id: projectId,
        userId: userId,
        title: _titleController.text.trim(),
        status: _selectedStatus,
        patternPdfPath: null,
        startedAt: DateTime.now(),
        notes: _emptyToNull(_notesController.text),
        completedAt: _selectedStatus == 'finished' ? DateTime.now() : null,
        patternName: _emptyToNull(_patternNameController.text),
        patternDesigner: _emptyToNull(_patternDesignerController.text),
        difficulty: _selectedDifficulty,
      );

      final db = ref.read(databaseProvider);
      if (db == null) {
        throw UnsupportedError(
            'Database not available on web. Use mobile app.');
      }
      final repository = ProjectRepository(db);
      await repository.addProject(project);
      if (_createStarterCounter && _selectedStatus == 'wip') {
        await CounterRepository(db).addCounter(
          Counter(
            id: uuid.v4(),
            projectId: projectId,
            label: 'Rows / rounds',
            currentCount: 0,
          ),
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Project created!'),
            backgroundColor: AppTheme.primarySageGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating project: $e'),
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
        title: const Text('New Project'),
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
                      Icons.work_outline,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: AppTheme.spacingMD),
                    Expanded(
                      child: Text(
                        widget.initialPatternName == null
                            ? 'Name the thing on your hook first. Pattern, yarn, hook, notes, photos, and counters can be added later.'
                            : 'This project will start from ${widget.initialPatternName}. You can add counters, yarn, hook, and notes after it is created.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Project Title *',
                  hintText: 'e.g., Cozy Winter Scarf',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a project title';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  helperText: 'New projects default to Active.',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                items: _statusOptions.map((option) {
                  return DropdownMenuItem(
                    value: option.$1,
                    child: Text(option.$2),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedStatus = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _notesController,
                decoration: const InputDecoration(
                  labelText: 'Notes',
                  hintText:
                      'Hook size, next step, or changes you want to remember',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                minLines: 3,
                maxLines: 5,
              ),
              const SizedBox(height: 12),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _createStarterCounter,
                onChanged: _selectedStatus == 'wip'
                    ? (value) {
                        setState(() => _createStarterCounter = value);
                      }
                    : null,
                title: const Text('Start with a row/round counter'),
                subtitle: const Text(
                  'Recommended for beta: every active project should answer “where did I leave off?” on day one.',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _patternNameController,
                decoration: const InputDecoration(
                  labelText: 'Linked pattern name',
                  hintText: 'Optional - add later is fine',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _patternDesignerController,
                decoration: const InputDecoration(
                  labelText: 'Pattern designer',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String?>(
                initialValue: _selectedDifficulty,
                decoration: const InputDecoration(
                  labelText: 'Difficulty',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Not set'),
                  ),
                  ..._difficultyOptions.map(
                    (option) => DropdownMenuItem<String?>(
                      value: option.$1,
                      child: Text(option.$2),
                    ),
                  ),
                ],
                onChanged: (value) {
                  setState(() => _selectedDifficulty = value);
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _saveProject,
                icon: _isLoading
                    ? const SizedBox.shrink()
                    : const Icon(Icons.play_circle_outline),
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
                    : const Text('Create active project'),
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
