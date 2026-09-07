import 'package:flutter/material.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';

class UploadProgressWidget extends StatelessWidget {
  final int progress; // 0-100
  final String? message;

  const UploadProgressWidget({
    super.key,
    required this.progress,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWarmCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primarySageGreen.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (message != null) ...[
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
          ],
          LinearProgressIndicator(
            value: progress / 100,
            backgroundColor: AppTheme.textDarkCharcoal.withValues(alpha: 0.1),
            valueColor:
                const AlwaysStoppedAnimation<Color>(AppTheme.primarySageGreen),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '$progress%',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTheme.textDarkCharcoal.withValues(alpha: 0.7),
                ),
          ),
        ],
      ),
    );
  }
}
