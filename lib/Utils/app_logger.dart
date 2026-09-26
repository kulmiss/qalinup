import 'package:logger/logger.dart';

class AppLogger {
  static bool _enabled = true;

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
    ),
  );

  static void setEnabled(bool value) => _enabled = value;

  // Added a default value for the tag if none is provided
  static String _format(String tag, String message) => "[$tag] ⮕ $message";

  // Using optional positional parameters [String tag = 'DEBUG']
  static void d(String message, [String tag = 'DEBUG']) {
    if (_enabled) _logger.d(_format(tag, message));
  }

  static void i(String message, [String tag = 'INFO']) {
    if (_enabled) _logger.i(_format(tag, message));
  }

  static void w(String message, [String tag = 'WARN']) {
    if (_enabled) _logger.w(_format(tag, message));
  }

  static void e(String message, {String tag = 'ERROR', dynamic error, StackTrace? stackTrace}) {
    if (_enabled) {
      _logger.e(_format(tag, message), error: error, stackTrace: stackTrace);
    }
  }
}