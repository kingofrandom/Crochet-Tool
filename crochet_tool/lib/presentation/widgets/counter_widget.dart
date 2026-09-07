import 'package:flutter/material.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';
import 'package:crochet_tool/domain/entities/counter.dart';

class CounterWidget extends StatelessWidget {
  final Counter counter;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const CounterWidget({
    super.key,
    required this.counter,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final hasMax = counter.maxCount != null && counter.maxCount! > 0;
    final progress = hasMax
        ? (counter.currentCount / counter.maxCount!).clamp(0.0, 1.0)
        : 0.0;
    final isComplete = hasMax && counter.currentCount >= counter.maxCount!;

    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    counter.label,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                if (isComplete)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySageGreen.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Complete',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: AppTheme.primarySageGreen,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Use the big buttons at the end of each row or round.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 96,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _CounterButton(
                      icon: Icons.remove,
                      label: 'Back',
                      semanticLabel: 'Decrease ${counter.label}',
                      onTap: onDecrement,
                      isEnabled: counter.currentCount > 0,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: Semantics(
                      container: true,
                      excludeSemantics: true,
                      label: hasMax
                          ? '${counter.label} counter, ${counter.currentCount} of ${counter.maxCount}'
                          : '${counter.label} counter, ${counter.currentCount}',
                      liveRegion: true,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.primary.withValues(alpha: 0.12),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '${counter.currentCount}',
                              style: Theme.of(context)
                                  .textTheme
                                  .displaySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.primarySageGreen,
                                  ),
                            ),
                            Text(
                              hasMax ? 'Rows tracked' : 'Count',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppTheme.textDarkCharcoal
                                        .withValues(alpha: 0.65),
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CounterButton(
                      icon: Icons.add,
                      label: isComplete ? 'Done' : 'Next',
                      semanticLabel: isComplete
                          ? '${counter.label} counter complete'
                          : 'Increase ${counter.label}',
                      onTap: onIncrement,
                      isEnabled:
                          !hasMax || counter.currentCount < counter.maxCount!,
                    ),
                  ),
                ],
              ),
            ),
            if (hasMax) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    '${counter.currentCount} of ${counter.maxCount} rows',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const Spacer(),
                  Text(
                    '${(progress * 100).round()}%',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.textDarkCharcoal.withValues(alpha: 0.65),
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppTheme.surfaceWarmCream,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.primarySageGreen,
                  ),
                  minHeight: 8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String semanticLabel;
  final VoidCallback onTap;
  final bool isEnabled;

  const _CounterButton({
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.onTap,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      enabled: isEnabled,
      label: semanticLabel,
      child: Material(
        color: isEnabled
            ? AppTheme.primarySageGreen
            : AppTheme.textDarkCharcoal.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: isEnabled ? onTap : null,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 96,
            alignment: Alignment.center,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: Colors.white,
                  size: 30,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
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
