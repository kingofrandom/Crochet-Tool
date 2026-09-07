import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/data/repositories/project_repository.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/presentation/providers/database_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ProjectEditScreen extends ConsumerStatefulWidget {
  const ProjectEditScreen({
    super.key,
    required this.projectId,
  });

  final String projectId;

  @override
  ConsumerState<ProjectEditScreen> createState() => _ProjectEditScreenState();
}

class _ProjectEditScreenState extends ConsumerState<ProjectEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _patternNameController = TextEditingController();
  final _patternDesignerController = TextEditingController();
  String _selectedStatus = 'wip';
  String? _selectedDifficulty;
  bool _isLoaded = false;
  bool _isSaving = false;

  static const _statuses = [
    ('wip', 'In Progress'),
    ('hibernating', 'Hibernating'),
    ('finished', 'Finished'),
  ];

  static const _difficulties = [
    ('beginner', 'Beginner'),
    ('intermediate', 'Intermediate'),
    ('advanced', 'Advanced'),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _patternNameController.dispose();
    _patternDesignerController.dispose();
    super.dispose();
  }

  void _loadProject(Project project) {
    if (_isLoaded) return;
    _titleController.text = project.title;
    _notesController.text = project.notes ?? '';
    _patternNameController.text = project.patternName ?? '';
    _patternDesignerController.text = project.patternDesigner ?? '';
    _selectedStatus = project.status;
    _selectedDifficulty = project.difficulty;
    _isLoaded = true;
  }

  Future<void> _save(Project project) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final db = ref.read(databaseProvider);
      if (db == null) {
        throw UnsupportedError(
            'Database not available on web. Use mobile app.');
      }

      final completedAt = _selectedStatus == 'finished'
          ? project.completedAt ?? DateTime.now()
          : null;

      final updatedProject = project.copyWith(
        title: _titleController.text.trim(),
        status: _selectedStatus,
        notes: _emptyToNull(_notesController.text),
        completedAt: completedAt,
        patternName: _emptyToNull(_patternNameController.text),
        patternDesigner: _emptyToNull(_patternDesignerController.text),
        difficulty: _selectedDifficulty,
      );

      await ProjectRepository(db).updateProject(updatedProject);

      if (!mounted) return;
      context.pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Project updated.'),
          backgroundColor: AppTheme.primarySageGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating project: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = ref.watch(projectProvider(widget.projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Project'),
      ),
      body: projectAsync.when(
        data: (project) {
          if (project == null) {
            return const Center(child: Text('Project not found'));
          }
          _loadProject(project);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingLG),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Project title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Name this project before saving';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingLG),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedStatus,
                    decoration: const InputDecoration(
                      labelText: 'Status',
                      border: OutlineInputBorder(),
                    ),
                    items: _statuses
                        .map(
                          (status) => DropdownMenuItem(
                            value: status.$1,
                            child: Text(status.$2),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedStatus = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingLG),
                  TextFormField(
                    controller: _notesController,
                    decoration: const InputDecoration(
                      labelText: 'Notes',
                      hintText:
                          'Hook size, modifications, next step, or where you left off',
                      border: OutlineInputBorder(),
                    ),
                    minLines: 3,
                    maxLines: 6,
                  ),
                  const SizedBox(height: AppTheme.spacingLG),
                  TextFormField(
                    controller: _patternNameController,
                    decoration: const InputDecoration(
                      labelText: 'Linked pattern name',
                      hintText: 'Leave blank if this is freehand',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLG),
                  TextFormField(
                    controller: _patternDesignerController,
                    decoration: const InputDecoration(
                      labelText: 'Pattern designer',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: AppTheme.spacingLG),
                  DropdownButtonFormField<String?>(
                    initialValue: _selectedDifficulty,
                    decoration: const InputDecoration(
                      labelText: 'Difficulty',
                      border: OutlineInputBorder(),
                    ),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Not set'),
                      ),
                      ..._difficulties.map(
                        (difficulty) => DropdownMenuItem<String?>(
                          value: difficulty.$1,
                          child: Text(difficulty.$2),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedDifficulty = value);
                    },
                  ),
                  const SizedBox(height: AppTheme.spacingXXL),
                  FilledButton.icon(
                    onPressed: _isSaving ? null : () => _save(project),
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Save project'),
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}

String? _emptyToNull(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}
