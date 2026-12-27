import 'package:in_app_review/in_app_review.dart';

import '../Utils/app_logger.dart';
import '../Utils/shared_prefs_manager.dart';

/// Google Play in-app review: the "Rate this app" popup, shown inside
/// the app after a good moment (a finished study session).
///
/// Asks only when the student has used the app for a while:
/// 3+ finished sessions, 2+ days since the first one, and at most once
/// every 60 days. Google may still decide not to show it (it has its own
/// limits), which is normal.
class AppReviewService {
  AppReviewService._();

  static const _tag = 'AppReview';

  static const _minSessions = 3;
  static const _minDays = 2;
  static const _gapDays = 60;

  static const _sessionsKey = 'review_sessions';
  static const _firstKey = 'review_first_session_at';
  static const _askedKey = 'review_last_asked_at';

  /// Call after a study session is finished.
  static Future<void> onStudySessionDone() async {
    try {
      final now = DateTime.now();
      final sessions = SharedPrefsManager.getInt(_sessionsKey) + 1;
      await SharedPrefsManager.saveInt(_sessionsKey, sessions);

      var first = DateTime.tryParse(SharedPrefsManager.getString(_firstKey));
      if (first == null) {
        first = now;
        await SharedPrefsManager.saveString(_firstKey, now.toIso8601String());
      }
      final asked = DateTime.tryParse(SharedPrefsManager.getString(_askedKey));

      if (sessions < _minSessions) return;
      if (now.difference(first).inDays < _minDays) return;
      if (asked != null && now.difference(asked).inDays < _gapDays) return;

      final review = InAppReview.instance;
      if (!await review.isAvailable()) return;

      await SharedPrefsManager.saveString(_askedKey, now.toIso8601String());
      // Let the result screen settle before the popup.
      await Future.delayed(const Duration(milliseconds: 1200));
      AppLogger.i('Asking for a review (after $sessions sessions)', _tag);
      await review.requestReview();
    } catch (e) {
      AppLogger.w('Review request failed: $e', _tag);
    }
  }

  /// For a "Rate the app" button: always opens the Play Store page.
  static Future<void> openStore() => InAppReview.instance.openStoreListing();
}
