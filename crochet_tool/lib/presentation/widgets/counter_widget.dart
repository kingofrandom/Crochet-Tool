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
    final hasMax = counter.maxCount != null;
    final progress = hasMax
        ? (counter.currentCount / counter.maxCount!).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Label
            Text(
              counter.label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            
            // Counter Display and Controls
            Row(
              children: [
                // Decrement Button
                Expanded(
                  child: _CounterButton(
                    icon: Icons.remove,
                    onTap: onDecrement,
                    isEnabled: counter.currentCount > 0,
                  ),
                ),
                const SizedBox(width: 16),
                
                // Count Display
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      Text(
                        '${counter.currentCount}',
                        style: Theme.of(context).textTheme.displayMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primarySageGreen,
                            ),
                      ),
                      if (hasMax)
                        Text(
                          'of ${counter.maxCount}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.textDarkCharcoal.withOpacity(0.6),
                              ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                
                // Increment Button
                Expanded(
                  child: _CounterButton(
                    icon: Icons.add,
                    onTap: onIncrement,
                    isEnabled: !hasMax || counter.currentCount < counter.maxCount!,
                  ),
                ),
              ],
            ),
            
            // Progress Bar (if max count is set)
            if (hasMax) ...[
              const SizedBox(height: 12),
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
  final VoidCallback onTap;
  final bool isEnabled;

  const _CounterButton({
    required this.icon,
    required this.onTap,
    required this.isEnabled,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isEnabled
          ? AppTheme.primarySageGreen
          : AppTheme.textDarkCharcoal.withOpacity(0.3),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: isEnabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 64,
          alignment: Alignment.center,
          child: Icon(
            icon,
            color: Colors.white,
            size: 32,
          ),
        ),
      ),
    );
  }
}

