import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/presentation/providers/ravelry_provider.dart';
import 'package:crochet_tool/data/services/ravelry_service.dart';

class PatternGeneratorScreen extends ConsumerStatefulWidget {
  const PatternGeneratorScreen({super.key});

  @override
  ConsumerState<PatternGeneratorScreen> createState() =>
      _PatternGeneratorScreenState();
}

class _PatternGeneratorScreenState
    extends ConsumerState<PatternGeneratorScreen> {
  final _urlController = TextEditingController();
  bool _isImporting = false;

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _importPattern() async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a pattern URL'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    setState(() {
      _isImporting = true;
    });

    try {
      final ravelryService = ref.read(ravelryServiceProvider);
      final patternData = await ravelryService.parsePatternUrl(url: url);

      if (patternData == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Failed to import pattern. Please check the URL.'),
              backgroundColor: AppTheme.error,
            ),
          );
        }
        return;
      }

      if (mounted) {
        // Show import success dialog with pattern details
        _showImportSuccessDialog(patternData);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error importing pattern: $e'),
            backgroundColor: AppTheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isImporting = false;
        });
      }
    }
  }

  void _showImportSuccessDialog(PatternData patternData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusLG),
        ),
        title: const Text('Pattern Imported!'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (patternData.title != null) ...[
                Text(
                  'Title: ${patternData.title}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppTheme.spacingSM),
              ],
              if (patternData.designer != null) ...[
                Text('Designer: ${patternData.designer}'),
                const SizedBox(height: AppTheme.spacingSM),
              ],
              if (patternData.yarnWeight != null) ...[
                Text('Yarn Weight: ${patternData.yarnWeight}'),
                const SizedBox(height: AppTheme.spacingSM),
              ],
              if (patternData.hookSize != null) ...[
                Text('Hook Size: ${patternData.hookSize}'),
                const SizedBox(height: AppTheme.spacingSM),
              ],
              if (patternData.difficulty != null) ...[
                Text('Difficulty: ${patternData.difficulty}'),
                const SizedBox(height: AppTheme.spacingSM),
              ],
              if (patternData.description != null) ...[
                Text(
                  'Description: ${patternData.description}',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Navigate to add pattern screen with pre-filled data
              // TODO: Implement navigation to add pattern with imported data
            },
            child: const Text('Add to Library'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Import Pattern'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.background,
              AppTheme.backgroundGradientStart,
              AppTheme.backgroundGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spacingXXL),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                const Icon(
                  Icons.link,
                  size: 64,
                  color: AppTheme.primary,
                ),
                const SizedBox(height: AppTheme.spacingLG),
                Text(
                  'Import Pattern from URL',
                  style: Theme.of(context).textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacingSM),
                Text(
                  'Import patterns from Ravelry or other pattern websites',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppTheme.spacingXXXL),

                // URL Input Card
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceGlassStrong,
                    borderRadius: BorderRadius.circular(AppTheme.radiusXXL),
                    border: Border.all(
                      color: AppTheme.borderLight,
                      width: 1,
                    ),
                    boxShadow: AppTheme.shadowGlass,
                  ),
                  padding: const EdgeInsets.all(AppTheme.spacingXXL),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Pattern URL',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppTheme.spacingLG),
                      TextField(
                        controller: _urlController,
                        decoration: InputDecoration(
                          hintText:
                              'https://www.ravelry.com/patterns/library/...',
                          prefixIcon: const Icon(Icons.link),
                          suffixIcon: _urlController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () {
                                    _urlController.clear();
                                    setState(() {});
                                  },
                                )
                              : null,
                        ),
                        keyboardType: TextInputType.url,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppTheme.spacingLG),
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppTheme.primary, AppTheme.primaryDark],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusMD),
                          boxShadow: AppTheme.shadowMD,
                        ),
                        child: ElevatedButton(
                          onPressed: _isImporting ? null : _importPattern,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(
                              vertical: AppTheme.spacingMD + 2,
                            ),
                          ),
                          child: _isImporting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppTheme.textOnPrimary),
                                  ),
                                )
                              : Text(
                                  'Import Pattern',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                        color: AppTheme.textOnPrimary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTheme.spacingXXL),

                // Info Card
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surfacePurple,
                    borderRadius: BorderRadius.circular(AppTheme.radiusLG),
                    boxShadow: AppTheme.shadowSM,
                  ),
                  padding: const EdgeInsets.all(AppTheme.spacingLG),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.info_outline,
                              color: AppTheme.primary),
                          const SizedBox(width: AppTheme.spacingSM),
                          Text(
                            'Supported Websites',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.spacingMD),
                      Text(
                        '• Ravelry patterns (enhanced with API if configured)',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '• Any website with Open Graph metadata',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '• Pattern blogs and shops',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
