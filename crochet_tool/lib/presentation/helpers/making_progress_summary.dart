import 'package:crochet_tool/domain/entities/counter.dart';

class MakingProgressSummary {
  final String title;
  final String supportingText;
  final double? progress;

  const MakingProgressSummary({
    required this.title,
    required this.supportingText,
    this.progress,
  });
}

MakingProgressSummary buildMakingProgressSummary(
  List<Counter> counters, {
  String? notes,
}) {
  final sortedCounters = [...counters]..sort((a, b) {
      final activeCompare = _activeRank(a).compareTo(_activeRank(b));
      if (activeCompare != 0) return activeCompare;

      final rowLikeCompare = _rowLikeRank(a).compareTo(_rowLikeRank(b));
      if (rowLikeCompare != 0) return rowLikeCompare;

      final boundedCompare = _boundedRank(a).compareTo(_boundedRank(b));
      if (boundedCompare != 0) return boundedCompare;

      return a.label.toLowerCase().compareTo(b.label.toLowerCase());
    });

  final primaryCounter = sortedCounters.isEmpty ? null : sortedCounters.first;
  final notePreview = _notePreview(notes);

  if (primaryCounter == null) {
    return MakingProgressSummary(
      title: 'No row saved yet',
      supportingText: notePreview ??
          'Start a row or round counter so this project always answers “where did I leave off?”',
    );
  }

  final maxCount = primaryCounter.maxCount;
  final hasMax = maxCount != null && maxCount > 0;
  final progress =
      hasMax ? (primaryCounter.currentCount / maxCount).clamp(0.0, 1.0) : null;
  final title = hasMax
      ? '${primaryCounter.label}: ${primaryCounter.currentCount} of $maxCount'
      : '${primaryCounter.label}: ${primaryCounter.currentCount}';

  final supportingPieces = <String>[];
  if (hasMax) {
    final percent = (progress! * 100).round();
    supportingPieces.add('$percent% through this counter');
  } else {
    supportingPieces.add('Tap + when you finish the next row or round');
  }
  if (sortedCounters.length > 1) {
    supportingPieces.add(
        '${sortedCounters.length - 1} more counter${sortedCounters.length == 2 ? '' : 's'} saved');
  }
  if (notePreview != null) {
    supportingPieces.add(notePreview);
  }

  return MakingProgressSummary(
    title: title,
    supportingText: supportingPieces.join(' • '),
    progress: progress,
  );
}

int _activeRank(Counter counter) {
  final maxCount = counter.maxCount;
  if (maxCount == null || maxCount <= 0) return 0;
  return counter.currentCount < maxCount ? 0 : 1;
}

int _rowLikeRank(Counter counter) {
  final label = counter.label.toLowerCase();
  final isRowLike = label.contains('row') ||
      label.contains('round') ||
      label.contains('repeat') ||
      label.contains('section');
  return isRowLike ? 0 : 1;
}

int _boundedRank(Counter counter) {
  final maxCount = counter.maxCount;
  return maxCount != null && maxCount > 0 ? 0 : 1;
}

String? _notePreview(String? notes) {
  final trimmed = notes?.trim();
  if (trimmed == null || trimmed.isEmpty) return null;
  final singleLine = trimmed.replaceAll(RegExp(r'\s+'), ' ');
  if (singleLine.length <= 80) return singleLine;
  return '${singleLine.substring(0, 77)}...';
}
