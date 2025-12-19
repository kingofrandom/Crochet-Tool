import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';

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
    final pdfPath = widget.pdfPath;

    if (pdfPath == null || pdfPath.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('PDF Studio'),
        ),
        body: const Center(
          child: Text('No PDF file selected'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Studio'),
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
      body: Stack(
        children: [
          PdfViewer.asset(
            pdfPath,
            controller: _pdfController,
            params: const PdfViewerParams(
              minScale: 0.5,
              maxScale: 4.0,
              panEnabled: true,
              scaleEnabled: true,
            ),
          ),
          if (_showRuler)
            _ReadingRuler(
              position: _rulerPosition,
              onPositionChanged: (position) {
                setState(() => _rulerPosition = position);
              },
            ),
        ],
      ),
      bottomNavigationBar: _PdfControls(
        controller: _pdfController,
        rulerPosition: _rulerPosition,
        onRulerPositionChanged: (position) {
          setState(() => _rulerPosition = position);
        },
      ),
    );
  }
}

class _ReadingRuler extends StatelessWidget {
  final double position;
  final ValueChanged<double> onPositionChanged;

  const _ReadingRuler({
    required this.position,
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
            color: AppTheme.primarySageGreen.withOpacity(0.3),
            border: const Border.symmetric(
              horizontal: BorderSide(
                color: AppTheme.primarySageGreen,
                width: 2,
              ),
            ),
          ),
          child: Center(
            child: Container(
              height: 1,
              color: AppTheme.primarySageGreen,
              width: double.infinity,
            ),
          ),
        ),
      ),
    );
  }
}

class _PdfControls extends StatelessWidget {
  final PdfViewerController controller;
  final double rulerPosition;
  final ValueChanged<double> onRulerPositionChanged;

  const _PdfControls({
    required this.controller,
    required this.rulerPosition,
    required this.onRulerPositionChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWarmCream,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.first_page),
              onPressed: () => controller.goToPage(pageNumber: 0),
              tooltip: 'First Page',
            ),
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                // Navigate to previous page
                // TODO: Implement page navigation
              },
              tooltip: 'Previous Page',
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                // Navigate to next page
                // TODO: Implement page navigation
              },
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
      ),
    );
  }
}
