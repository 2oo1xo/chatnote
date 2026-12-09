String _twoDigits(int n) => n.toString().padLeft(2, '0');

/// `14:05`
String formatClock(DateTime t) => '${_twoDigits(t.hour)}:${_twoDigits(t.minute)}';

/// `1:07` — minutes are not padded.
String formatDuration(Duration d) =>
    '${d.inMinutes.remainder(60)}:${_twoDigits(d.inSeconds.remainder(60))}';

/// A time-based unique id, optionally prefixed (`f_123…`).
String generateId([String prefix = '']) => '$prefix${DateTime.now().microsecondsSinceEpoch}';
