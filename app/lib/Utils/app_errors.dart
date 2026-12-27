import 'dart:async';
import 'dart:io';

import '../l10n/l10n.dart';
import '../services/api_service.dart';

/// Turns any error into a short message that is safe to show users.
///
/// Raw errors ("SocketException: Failed host lookup...") never reach the
/// screen; they still go to the logs where they are useful.
class AppErrors {
  AppErrors._();

  static const String generic = 'Something went wrong. Please try again.';
  static const String offline = 'No internet connection. Check your data or Wi-Fi.';
  static const String slow = 'This is taking too long. Check your connection and try again.';

  /// Same as below, in the user's language.
  static String friendly(Object? error) => tr(_friendly(error));

  static String _friendly(Object? error) {
    if (error == null) return generic;

    // Our own API errors already carry a message written for users.
    if (error is ApiException) {
      final msg = error.message.trim();
      return msg.isEmpty ? generic : msg;
    }

    if (error is SocketException) return offline;
    if (error is TimeoutException) return slow;
    if (error is HttpException) return offline;

    final text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection refused') ||
        text.contains('Network is unreachable')) {
      return offline;
    }
    if (text.contains('TimeoutException')) return slow;

    return generic;
  }
}
