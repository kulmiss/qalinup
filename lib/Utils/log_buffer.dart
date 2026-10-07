/// Keeps the last [_max] log lines in memory so a diagnostics report can
/// attach them. Feed it from AppLogger (see note at the bottom).
class LogBuffer {
  LogBuffer._();

  static const int _max = 500;
  static final List<String> _lines = <String>[];

  /// Add one line. Oldest lines fall off once the buffer is full.
  static void add(String level, String message, [String? tag]) {
    final time = DateTime.now().toIso8601String().substring(11, 23); // HH:mm:ss.mmm
    final where = tag == null ? '' : '[$tag] ';
    _lines.add('$time $level $where$message');
    if (_lines.length > _max) _lines.removeAt(0);
  }

  /// Newest last, joined for a text report.
  static String dump() => _lines.join('\n');

  /// How many lines are held right now.
  static int get length => _lines.length;

  static void clear() => _lines.clear();
}