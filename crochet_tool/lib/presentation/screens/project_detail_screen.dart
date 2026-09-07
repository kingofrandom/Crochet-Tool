import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/domain/entities/project.dart';
import 'package:crochet_tool/presentation/helpers/making_progress_summary.dart';
import 'package:crochet_tool/presentation/providers/counter_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';
import 'package:crochet_tool/presentation/widgets/counter_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;

  const ProjectDetailScreen({
    super.key,
    required this.projectId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectAsync = ref.watch(projectProvider(projectId));
    final countersAsync = ref.watch(countersProvider(projectId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Project Details'),
        actions: [
          IconButton(
            onPressed: () => context.push('/projects/$projectId/edit'),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit project',
          ),
        ],
      ),
      body: projectAsync.when(
        data: (project) {
          if (project == null) {
            return const Center(child: Text('Project not found'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProjectHeaderCard(project: project),
                const SizedBox(height: 16),
                countersAsync.when(
                  data: (counters) {
                    final resumeCounter = _primaryResumeCounter(counters);
                    return _ResumeChecklistCard(
                      project: project,
                      counters: counters,
                      onAddNote: () =>
                          _showQuickNoteDialog(context, ref, project),
                      onIncrementRow: resumeCounter == null
                          ? null
                          : () =>
                              _incrementCounter(context, ref, resumeCounter),
                      onStartRowCounter: counters.isEmpty
                          ? () => _addQuickCounter(
                                context,
                                ref,
                                projectId,
                                'Rows / rounds',
                              )
                          : null,
                    );
                  },
                  loading: () => const _WhereLeftOffLoadingCard(),
                  error: (error, stack) => _WhereLeftOffUnavailableCard(
                    error: error.toString(),
                  ),
                ),
                const SizedBox(height: 16),
                _MakingModeCard(project: project),
                const SizedBox(height: 16),
                _ProjectNotesCard(
                  notes: project.notes,
                  onAddNote: () => _showQuickNoteDialog(context, ref, project),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Counters',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () {
                        _showAddCounterDialog(context, ref, projectId);
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Counter'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                countersAsync.when(
                  data: (counters) {
                    if (counters.isEmpty) {
                      return _CountersEmptyState(
                        onStartRowCounter: () => _addQuickCounter(
                          context,
                          ref,
                          projectId,
                          'Rows / rounds',
                        ),
                        onAddCustomCounter: () =>
                            _showAddCounterDialog(context, ref, projectId),
                      );
                    }

                    return Column(
                      children: counters
                          .map(
                            (counter) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: CounterWidget(
                                counter: counter,
                                onIncrement: () async {
                                  final repo =
                                      ref.read(counterRepositoryProvider);
                                  if (repo == null) return;
                                  await repo.updateCounterCount(
                                    counter.id,
                                    counter.currentCount + 1,
                                  );
                                },
                                onDecrement: () async {
                                  if (counter.currentCount > 0) {
                                    final repo =
                                        ref.read(counterRepositoryProvider);
                                    if (repo == null) return;
                                    await repo.updateCounterCount(
                                      counter.id,
                                      counter.currentCount - 1,
                                    );
                                  }
                                },
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                  error: (error, stack) => Center(
                    child: Text('Error loading counters: $error'),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  void _showQuickNoteDialog(
    BuildContext context,
    WidgetRef ref,
    Project project,
  ) {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add a quick note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Capture what changed, what to remember, or where to restart next time.',
              style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textDarkCharcoal.withValues(alpha: 0.72),
                  ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              minLines: 3,
              maxLines: 5,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note',
                hintText: 'e.g., Switched to 5.5mm hook after row 12',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              final note = noteController.text.trim();
              if (note.isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Write a note before saving.'),
                    duration: Duration(seconds: 2),
                  ),
                );
                return;
              }

              final repo = ref.read(projectRepositoryProvider);
              if (repo == null) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Database not available on web. Use mobile app.'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              try {
                final existingNotes = project.notes?.trim();
                final entry = '${_formatShortTimestamp(DateTime.now())}: $note';
                final updatedNotes =
                    existingNotes == null || existingNotes.isEmpty
                        ? entry
                        : '$existingNotes\n\n$entry';

                await repo.updateProject(
                  project.copyWith(notes: updatedNotes),
                );

                if (!dialogContext.mounted) return;
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Note saved to this project.'),
                    backgroundColor: AppTheme.primarySageGreen,
                  ),
                );
              } catch (e) {
                if (!dialogContext.mounted) return;
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(
                    content: Text('Error saving note: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Save note'),
          ),
        ],
      ),
    );
  }

  void _showAddCounterDialog(
    BuildContext context,
    WidgetRef ref,
    String projectId,
  ) {
    final labelController = TextEditingController();
    final maxCountController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add Counter'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: labelController,
              decoration: const InputDecoration(
                labelText: 'Label',
                hintText: 'e.g., Main Body, Sleeve, Round Count',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: maxCountController,
              decoration: const InputDecoration(
                labelText: 'Max Count (optional)',
                hintText: 'Use this when the pattern has a known total',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (labelController.text.trim().isEmpty) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a label'),
                    duration: Duration(seconds: 2),
                  ),
                );
                return;
              }

              try {
                final counter = Counter(
                  id: const Uuid().v4(),
                  projectId: projectId,
                  label: labelController.text.trim(),
                  currentCount: 0,
                  maxCount: maxCountController.text.trim().isEmpty
                      ? null
                      : int.tryParse(maxCountController.text.trim()),
                );

                final repo = ref.read(counterRepositoryProvider);
                if (repo == null) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Database not available on web. Use mobile app.',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                  return;
                }
                await repo.addCounter(counter);

                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Counter added!'),
                      backgroundColor: AppTheme.primarySageGreen,
                    ),
                  );
                }
              } catch (e) {
                if (dialogContext.mounted) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Error adding counter: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  Counter? _primaryResumeCounter(List<Counter> counters) {
    if (counters.isEmpty) return null;

    final unfinishedRowLikeCounters = counters
        .where(
            (counter) => _isRowOrRoundCounter(counter) && !_isFinished(counter))
        .toList();
    if (unfinishedRowLikeCounters.isNotEmpty) {
      return unfinishedRowLikeCounters.first;
    }

    final unfinishedCounters =
        counters.where((counter) => !_isFinished(counter)).toList();
    if (unfinishedCounters.isNotEmpty) return unfinishedCounters.first;

    final rowLikeCounters =
        counters.where((counter) => _isRowOrRoundCounter(counter)).toList();

    return rowLikeCounters.isNotEmpty ? rowLikeCounters.first : counters.first;
  }

  bool _isRowOrRoundCounter(Counter counter) {
    final label = counter.label.toLowerCase();
    return label.contains('row') || label.contains('round');
  }

  bool _isFinished(Counter counter) {
    final maxCount = counter.maxCount;
    return maxCount != null && maxCount > 0 && counter.currentCount >= maxCount;
  }

  Future<void> _incrementCounter(
    BuildContext context,
    WidgetRef ref,
    Counter counter,
  ) async {
    final repo = ref.read(counterRepositoryProvider);
    if (repo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Counters are only available in the mobile app beta.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      await repo.updateCounterCount(counter.id, counter.currentCount + 1);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text('${counter.label} advanced to ${counter.currentCount + 1}.'),
          backgroundColor: AppTheme.primarySageGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating counter: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _addQuickCounter(
    BuildContext context,
    WidgetRef ref,
    String projectId,
    String label,
  ) async {
    final repo = ref.read(counterRepositoryProvider);
    if (repo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Counters are only available in the mobile app beta.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final counter = Counter(
      id: const Uuid().v4(),
      projectId: projectId,
      label: label,
      currentCount: 0,
    );

    try {
      await repo.addCounter(counter);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Row counter ready.'),
          backgroundColor: AppTheme.primarySageGreen,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error adding counter: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class _ProjectHeaderCard extends StatelessWidget {
  final Project project;

  const _ProjectHeaderCard({required this.project});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    project.title,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                _StatusChip(status: project.status),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _InfoPill(
                  icon: Icons.calendar_today_outlined,
                  label: 'Started ${_formatDate(project.startedAt)}',
                ),
                if (project.difficulty != null &&
                    project.difficulty!.isNotEmpty)
                  _InfoPill(
                    icon: Icons.speed_outlined,
                    label: _capitalize(project.difficulty!),
                  ),
                if (project.patternName != null &&
                    project.patternName!.trim().isNotEmpty)
                  _InfoPill(
                    icon: Icons.auto_stories_outlined,
                    label: project.patternName!,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ResumeChecklistCard extends StatelessWidget {
  final Project project;
  final List<Counter> counters;
  final VoidCallback onAddNote;
  final VoidCallback? onIncrementRow;
  final VoidCallback? onStartRowCounter;

  const _ResumeChecklistCard({
    required this.project,
    required this.counters,
    required this.onAddNote,
    this.onIncrementRow,
    this.onStartRowCounter,
  });

  @override
  Widget build(BuildContext context) {
    final summary = buildMakingProgressSummary(
      counters,
      notes: project.notes,
    );
    final resumeCounter = _primaryResumeCounter(counters);
    final latestNoteTimestamp = _latestNoteTimestamp(project.notes);
    final patternName = project.patternName?.trim();

    return Card(
      color: AppTheme.primarySageGreen.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppTheme.primarySageGreen.withValues(alpha: 0.2),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primarySageGreen.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.checklist_rtl_outlined,
                    color: AppTheme.primarySageGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resume checklist',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppTheme.primarySageGreen,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        summary.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              summary.supportingText,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textDarkCharcoal.withValues(alpha: 0.75),
                    height: 1.45,
                  ),
            ),
            const SizedBox(height: 16),
            _ResumeChecklistRow(
              icon: Icons.exposure_plus_1_outlined,
              label: resumeCounter == null
                  ? 'Rows / rounds: Start a counter'
                  : _counterLine(resumeCounter),
            ),
            const SizedBox(height: 10),
            _ResumeChecklistRow(
              icon: Icons.sticky_note_2_outlined,
              label: latestNoteTimestamp == null
                  ? 'Latest note: Add a quick note'
                  : 'Latest note: $latestNoteTimestamp',
            ),
            const SizedBox(height: 10),
            _ResumeChecklistRow(
              icon: Icons.auto_stories_outlined,
              label: patternName == null || patternName.isEmpty
                  ? 'Pattern: Not linked yet'
                  : 'Pattern: $patternName',
            ),
            if (summary.progress != null) ...[
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: summary.progress,
                  minHeight: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.7),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.primarySageGreen,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onIncrementRow ?? onStartRowCounter,
                    icon: const Icon(Icons.add),
                    label: Text(_primaryActionLabel(resumeCounter)),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('resume-checklist-add-note-button'),
                    onPressed: onAddNote,
                    icon: const Icon(Icons.add_comment_outlined),
                    label: const Text('Add quick note'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Counter? _primaryResumeCounter(List<Counter> counters) {
    if (counters.isEmpty) return null;

    final unfinishedRowLikeCounters = counters
        .where(
            (counter) => _isRowOrRoundCounter(counter) && !_isFinished(counter))
        .toList();
    if (unfinishedRowLikeCounters.isNotEmpty) {
      return unfinishedRowLikeCounters.first;
    }

    final unfinishedCounters =
        counters.where((counter) => !_isFinished(counter)).toList();
    if (unfinishedCounters.isNotEmpty) return unfinishedCounters.first;

    final rowLikeCounters =
        counters.where((counter) => _isRowOrRoundCounter(counter)).toList();

    return rowLikeCounters.isNotEmpty ? rowLikeCounters.first : counters.first;
  }

  bool _isRowOrRoundCounter(Counter counter) {
    final label = counter.label.toLowerCase();
    return label.contains('row') || label.contains('round');
  }

  bool _isFinished(Counter counter) {
    final maxCount = counter.maxCount;
    return maxCount != null && maxCount > 0 && counter.currentCount >= maxCount;
  }

  String _primaryActionLabel(Counter? counter) {
    if (counter == null) return 'Start row counter';

    final label = counter.label.toLowerCase();
    if (label.contains('round') && !label.contains('row')) {
      return 'Increment round';
    }
    return 'Increment row';
  }

  String _counterLine(Counter counter) {
    final hasMax = counter.maxCount != null && counter.maxCount! > 0;
    if (hasMax) {
      return 'Counter: ${counter.label} — ${counter.currentCount} of ${counter.maxCount}';
    }
    return 'Counter: ${counter.label} — ${counter.currentCount}';
  }

  String? _latestNoteTimestamp(String? notes) {
    final entries = notes
        ?.split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    if (entries == null || entries.isEmpty) return null;

    final latestEntry = entries.last;
    final amPmMatch = RegExp(r'^(.+?\b(?:AM|PM)):\s+').firstMatch(latestEntry);
    if (amPmMatch != null) return amPmMatch.group(1);

    final firstColon = latestEntry.indexOf(':');
    if (firstColon <= 0) return null;
    return latestEntry.substring(0, firstColon).trim();
  }
}

class _ResumeChecklistRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ResumeChecklistRow({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppTheme.primarySageGreen,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDarkCharcoal,
                ),
          ),
        ),
      ],
    );
  }
}

class _WhereLeftOffLoadingCard extends StatelessWidget {
  const _WhereLeftOffLoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(width: 12),
            Expanded(child: Text('Loading saved place...')),
          ],
        ),
      ),
    );
  }
}

class _WhereLeftOffUnavailableCard extends StatelessWidget {
  final String error;

  const _WhereLeftOffUnavailableCard({required this.error});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Saved place is unavailable',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textDarkCharcoal.withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MakingModeCard extends StatelessWidget {
  final Project project;

  const _MakingModeCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final hasPdf = project.patternPdfPath != null &&
        project.patternPdfPath!.trim().isNotEmpty;

    return Card(
      color: AppTheme.surfaceVariant,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Making mode',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              hasPdf
                  ? 'Open the pattern with larger page controls and an optional reading ruler when you are ready to stitch.'
                  : 'Add a PDF to this project when you want in-app pattern reading. You can still track rows here first.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textDarkCharcoal.withValues(alpha: 0.75),
                  ),
            ),
            if (project.patternDesigner != null &&
                project.patternDesigner!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Designer: ${project.patternDesigner}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    hasPdf ? () => context.push('/pdf/${project.id}') : null,
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(hasPdf ? 'Open Making Mode' : 'PDF Needed'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: hasPdf
                      ? AppTheme.secondaryTerracotta
                      : AppTheme.textDarkCharcoal.withValues(alpha: 0.25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProjectNotesCard extends StatelessWidget {
  final String? notes;
  final VoidCallback onAddNote;

  const _ProjectNotesCard({
    required this.notes,
    required this.onAddNote,
  });

  @override
  Widget build(BuildContext context) {
    final trimmedNotes = notes?.trim();
    final hasNotes = trimmedNotes != null && trimmedNotes.isNotEmpty;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Project notes',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onAddNote,
                  icon: const Icon(Icons.edit_note_outlined),
                  label: Text(hasNotes ? 'Add' : 'Start'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: hasNotes ? Colors.white : AppTheme.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.textDarkCharcoal.withValues(alpha: 0.08),
                ),
              ),
              child: Text(
                hasNotes
                    ? trimmedNotes
                    : 'No project notes yet. Add one when you change hook size, modify a pattern, pause mid-repeat, or need future-you to remember something.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      height: 1.55,
                      color: hasNotes
                          ? AppTheme.textDarkCharcoal
                          : AppTheme.textDarkCharcoal.withValues(alpha: 0.68),
                    ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onAddNote,
                icon: const Icon(Icons.add_comment_outlined),
                label: const Text('Add quick note'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CountersEmptyState extends StatelessWidget {
  final VoidCallback onStartRowCounter;
  final VoidCallback onAddCustomCounter;

  const _CountersEmptyState({
    required this.onStartRowCounter,
    required this.onAddCustomCounter,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.exposure_plus_1_outlined,
              size: 44,
              color: AppTheme.textDarkCharcoal.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 12),
            Text(
              'Add the counter you need right now',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Most makers start with one row or round counter and add more only if the pattern needs it.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textDarkCharcoal.withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  onPressed: onStartRowCounter,
                  icon: const Icon(Icons.exposure_plus_1),
                  label: const Text('Start row counter'),
                ),
                OutlinedButton.icon(
                  onPressed: onAddCustomCounter,
                  icon: const Icon(Icons.tune_outlined),
                  label: const Text('Custom counter'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoPill({
    required this.icon,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceVariant,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: AppTheme.textDarkCharcoal.withValues(alpha: 0.72),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String status;

  const _StatusChip({required this.status});

  Color _getStatusColor(String status) {
    switch (status) {
      case 'wip':
        return AppTheme.primarySageGreen;
      case 'finished':
        return Colors.green;
      case 'hibernating':
        return AppTheme.secondaryTerracotta;
      default:
        return AppTheme.textDarkCharcoal;
    }
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'wip':
        return 'Active';
      case 'finished':
        return 'Finished';
      case 'hibernating':
        return 'Paused';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor(status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getStatusColor(status).withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        _getStatusLabel(status),
        style: TextStyle(
          color: _getStatusColor(status),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  return '${date.month}/${date.day}/${date.year}';
}

String _formatShortTimestamp(DateTime date) {
  final hour12 =
      date.hour == 0 ? 12 : (date.hour > 12 ? date.hour - 12 : date.hour);
  final minute = date.minute.toString().padLeft(2, '0');
  final amPm = date.hour >= 12 ? 'PM' : 'AM';
  return '${date.month}/${date.day} $hour12:$minute $amPm';
}

String _capitalize(String value) {
  if (value.isEmpty) return value;
  return value[0].toUpperCase() + value.substring(1);
}
