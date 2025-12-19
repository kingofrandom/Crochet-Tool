import 'package:flutter/material.dart';
import 'package:crochet_tool/core/theme/app_theme.dart';

class PatternGeneratorScreen extends StatelessWidget {
  const PatternGeneratorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pattern Generator'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.auto_awesome,
              size: 80,
              color: AppTheme.primarySageGreen.withOpacity(0.7),
            ),
            const SizedBox(height: 24),
            Text(
              'Pattern Generator',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                'Create custom crochet patterns with AI assistance. This feature will help you generate unique patterns based on your preferences.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.textDarkCharcoal.withOpacity(0.7),
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () {
                // TODO: Implement pattern generation
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pattern generator coming soon!'),
                  ),
                );
              },
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generate Pattern'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

