/// Keeps the last [_max] log lines in memory so a diagnostics report can
/// attach them. Fed by AppLogger.
///
/// Secrets are masked before a line is stored, so a problem report sent
/// to the server never carries a login token.
class LogBuffer {
  LogBuffer._();

  static const int _max = 500;
  static final List<String> _lines = <String>[];

  static final List<RegExp> _secrets = [
    // Sanctum tokens: 12|AbCd... (40+ chars)
    RegExp(r'\b\d+\|[A-Za-z0-9]{30,}'),
    // JWTs (Firebase ID tokens etc.)
    RegExp(r'eyJ[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}\.[A-Za-z0-9_-]{10,}'),
    // Authorization: Bearer xxx
    RegExp(r'Bearer\s+[^\s,}]+', caseSensitive: false),
  ];

  /// Masks tokens in a log line.
  static String redact(String text) {
    var out = text;
    for (final re in _secrets) {
      out = out.replaceAll(re, '***');
    }
    return out;
  }

  /// Add one line. Oldest lines fall off once the buffer is full.
  static void add(String level, String message, [String? tag]) {
    final time = DateTime.now().toIso8601String().substring(11, 23); // HH:mm:ss.mmm
    final where = tag == null ? '' : '[$tag] ';
    _lines.add('$time $level $where${redact(message)}');
    if (_lines.length > _max) _lines.removeAt(0);
  }

  /// Newest last, joined for a text report.
  static String dump() => _lines.join('\n');

  /// How many lines are held right now.
  static int get length => _lines.length;

  static void clear() => _lines.clear();
}
