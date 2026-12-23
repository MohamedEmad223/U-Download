/// Shows a size in bytes as MB or GB.
String formatSize(int bytes) {
  final mb = bytes / (1024 * 1024);
  if (mb >= 1024) return '${(mb / 1024).toStringAsFixed(1)} GB';
  if (mb >= 10) return '${mb.round()} MB';
  return '${mb.toStringAsFixed(1)} MB';
}

/// Shows a length of time, for example `8 min 12 sec` or `1 hr 5 min`.
String formatDuration(int seconds) {
  final h = seconds ~/ 3600;
  final m = seconds % 3600 ~/ 60;
  final s = seconds % 60;
  return [
    if (h > 0) '$h hr',
    if (m > 0) '$m min',
    if (h == 0 && (s > 0 || m == 0)) '$s sec',
  ].join(' ');
}
