import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/counter.dart';
import 'package:crochet_tool/presentation/providers/counter_provider.dart';
import 'package:crochet_tool/presentation/providers/project_provider.dart';

class PdfStudioScreen extends ConsumerStatefulWidget {
  final String? pdfPath;
  final String? projectId;

  const PdfStudioScreen({
    super.key,
    this.pdfPath,
    this.projectId,
  });

  @override
  ConsumerState<PdfStudioScreen> createState() => _PdfStudioScreenState();
}

class _PdfStudioScreenState extends ConsumerState<PdfStudioScreen> {
  final PdfViewerController _pdfController = PdfViewerController();
  bool _showRuler = false;
  double _rulerPosition = 0.5;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projectAsync = widget.projectId == null
        ? null
        : ref.watch(projectProvider(widget.projectId!));
    final countersAsync = widget.projectId == null
        ? null
        : ref.watch(countersProvider(widget.projectId!));
    final pdfPath = widget.pdfPath ?? projectAsync?.valueOrNull?.patternPdfPath;
    final title = projectAsync?.valueOrNull?.title;
    final rowCounter = _selectRowCounter(countersAsync?.valueOrNull ?? []);

    return Scaffold(
      appBar: AppBar(
        title: Text(title == null ? 'PDF Studio' : '$title PDF'),
        actions: [
          IconButton(
            icon: Icon(_showRuler ? Icons.visibility : Icons.visibility_off),
            onPressed: () {
              setState(() => _showRuler = !_showRuler);
            },
            tooltip: 'Toggle Reading Ruler',
          ),
        ],
      ),
      body: _buildBody(projectAsync, pdfPath, rowCounter),
      bottomNavigationBar: _PdfControls(
        controller: _pdfController,
        rulerPosition: _rulerPosition,
        onRulerPositionChanged: (position) {
          setState(() => _rulerPosition = position);
        },
        rowCounter: rowCounter,
        onRowChanged: rowCounter == null
            ? null
            : (nextCount) => _updateRowCounter(rowCounter, nextCount),
      ),
    );
  }

  Counter? _selectRowCounter(List<Counter> counters) {
    if (counters.isEmpty) return null;

    Counter? firstWithMax;
    for (final counter in counters) {
      final label = counter.label.toLowerCase();
      final isRowCounter = label.contains('row') || label.contains('round');
      if (isRowCounter) return counter;
      firstWithMax ??= counter.maxCount == null ? null : counter;
    }

    return firstWithMax ?? counters.first;
  }

  Future<void> _updateRowCounter(Counter counter, int nextCount) async {
    final maxCount = counter.maxCount;
    final clampedCount = nextCount.clamp(0, maxCount ?? 9999);
    final repo = ref.read(counterRepositoryProvider);
    if (repo == null) return;

    await repo.updateCounterCount(counter.id, clampedCount);

    if (maxCount != null && maxCount > 0) {
      setState(() {
        _showRuler = true;
        _rulerPosition = (clampedCount / maxCount).clamp(0.0, 1.0);
      });
    } else if (!_showRuler) {
      setState(() => _showRuler = true);
    }
  }

  Widget _buildBody(
    AsyncValue? projectAsync,
    String? pdfPath,
    Counter? rowCounter,
  ) {
    if (projectAsync case AsyncLoading()) {
      return const Center(child: CircularProgressIndicator());
    }

    if (projectAsync case AsyncError(:final error)) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Unable to load project PDF: $error'),
        ),
      );
    }

    if (pdfPath == null || pdfPath.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No PDF is attached to this project yet. Add one from the project flow before opening making mode.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    final viewer = pdfPath.startsWith('assets/')
        ? PdfViewer.asset(
            pdfPath,
            controller: _pdfController,
            params: const PdfViewerParams(
              minScale: 0.5,
              maxScale: 4.0,
              panEnabled: true,
              scaleEnabled: true,
            ),
          )
        : PdfViewer.file(
            pdfPath,
            controller: _pdfController,
            params: const PdfViewerParams(
              minScale: 0.5,
              maxScale: 4.0,
              panEnabled: true,
              scaleEnabled: true,
            ),
          );

    return Stack(
      children: [
        viewer,
        if (_showRuler)
          _ReadingRuler(
            position: _rulerPosition,
            rowCounter: rowCounter,
            onPositionChanged: (position) {
              setState(() => _rulerPosition = position);
            },
          ),
      ],
    );
  }
}

class _ReadingRuler extends StatelessWidget {
  final double position;
  final Counter? rowCounter;
  final ValueChanged<double> onPositionChanged;

  const _ReadingRuler({
    required this.position,
    required this.rowCounter,
    required this.onPositionChanged,
  });

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final rulerHeight = screenHeight * 0.15; // 15% of screen height
    final rulerTop = screenHeight * position - (rulerHeight / 2);

    return Positioned(
      left: 0,
      right: 0,
      top: rulerTop.clamp(0.0, screenHeight - rulerHeight),
      height: rulerHeight,
      child: GestureDetector(
        onVerticalDragUpdate: (details) {
          final newPosition =
              (details.globalPosition.dy / screenHeight).clamp(0.0, 1.0);
          onPositionChanged(newPosition);
        },
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.primarySageGreen.withValues(alpha: 0.3),
            border: const Border.symmetric(
              horizontal: BorderSide(
                color: AppTheme.primarySageGreen,
                width: 2,
              ),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 1,
                color: AppTheme.primarySageGreen,
                width: double.infinity,
              ),
              if (rowCounter != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: _RowMarkerChip(counter: rowCounter!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowMarkerChip extends StatelessWidget {
  final Counter counter;

  const _RowMarkerChip({required this.counter});

  @override
  Widget build(BuildContext context) {
    final label = counter.currentCount == 0
        ? 'Start ${counter.label}'
        : '${counter.label}: ${counter.currentCount}';

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTheme.textDarkCharcoal,
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.place_outlined,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PdfControls extends StatelessWidget {
  final PdfViewerController controller;
  final double rulerPosition;
  final ValueChanged<double> onRulerPositionChanged;
  final Counter? rowCounter;
  final ValueChanged<int>? onRowChanged;

  const _PdfControls({
    required this.controller,
    required this.rulerPosition,
    required this.onRulerPositionChanged,
    this.rowCounter,
    this.onRowChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWarmCream,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.first_page),
                  onPressed: () => controller.goToPage(pageNumber: 1),
                  tooltip: 'First Page',
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: controller.pageNumber == null ||
                          controller.pageNumber == 1
                      ? null
                      : () => controller.goToPage(
                            pageNumber: controller.pageNumber! - 1,
                          ),
                  tooltip: 'Previous Page',
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: controller.pageNumber == null ||
                          controller.pageCount == 0 ||
                          controller.pageNumber == controller.pageCount
                      ? null
                      : () => controller.goToPage(
                            pageNumber: controller.pageNumber! + 1,
                          ),
                  tooltip: 'Next Page',
                ),
                Expanded(
                  child: Slider(
                    value: rulerPosition,
                    onChanged: onRulerPositionChanged,
                    min: 0.0,
                    max: 1.0,
                    label: 'Reading Ruler',
                  ),
                ),
              ],
            ),
            if (rowCounter != null && onRowChanged != null) ...[
              const SizedBox(height: 6),
              _RowMarkerControls(
                counter: rowCounter!,
                onChanged: onRowChanged!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RowMarkerControls extends StatelessWidget {
  final Counter counter;
  final ValueChanged<int> onChanged;

  const _RowMarkerControls({
    required this.counter,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final maxCount = counter.maxCount;
    final canGoBack = counter.currentCount > 0;
    final canGoNext = maxCount == null || counter.currentCount < maxCount;
    final countLabel = maxCount == null
        ? '${counter.currentCount}'
        : '${counter.currentCount} / $maxCount';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primary.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          IconButton.filledTonal(
            onPressed:
                canGoBack ? () => onChanged(counter.currentCount - 1) : null,
            icon: const Icon(Icons.remove),
            tooltip: 'Previous row',
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  counter.label,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  'Marker row $countLabel',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textDarkCharcoal.withValues(alpha: 0.7),
                      ),
                ),
              ],
            ),
          ),
          IconButton.filled(
            onPressed:
                canGoNext ? () => onChanged(counter.currentCount + 1) : null,
            icon: const Icon(Icons.add),
            tooltip: 'Next row',
          ),
        ],
      ),
    );
  }
}
