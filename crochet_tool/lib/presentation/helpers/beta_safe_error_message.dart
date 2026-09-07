String betaSafeErrorMessage(Object? error, {required String fallback}) {
  final message = error?.toString().trim() ?? '';
  if (message.isEmpty) {
    return fallback;
  }

  final lower = message.toLowerCase();
  if (lower.contains('supabase') ||
      lower.contains('powersync') ||
      lower.contains('dart-define') ||
      lower.contains('exception') ||
      lower.contains('stacktrace') ||
      lower.contains('connection string') ||
      lower.contains('anon_key') ||
      lower.contains('supabase_url')) {
    return fallback;
  }

  if (message.startsWith('Unsupported operation: ')) {
    return message.replaceFirst('Unsupported operation: ', '');
  }

  return message;
}
