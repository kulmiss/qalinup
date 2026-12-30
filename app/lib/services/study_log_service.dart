import '../Utils/app_logger.dart';
import '../models/today_info.dart';
import 'app_review_service.dart';
import 'offline_queue.dart';

/// Records a finished study session (powers study, streak and
/// time-of-day achievements). Fire-and-forget: never blocks the UI.
/// Without internet it is kept and sent later (see [OfflineQueue]).
class StudyLogService {
  static const _tag = 'StudyLog';

  static StudyItem item({
    required int setId,
    required int cardsStudied,
    required Duration duration,
    String? mode,
  }) {
    // The phone's local date/hour, so streaks and "Night Owl" follow the
    // student's own day, not the server's timezone.
    final now = DateTime.now();
    return (OfflineQueue.session, {
      'study_set_id': setId,
      'cards_count': cardsStudied,
      // Left open for days, or the phone's clock was corrected meanwhile.
      'duration_seconds': duration.inSeconds.clamp(0, 86400),
      'local_date': localDay(now),
      'local_hour': now.hour,
      'mode': ?mode,
    });
  }

  static Future<void> log({
    required int setId,
    required int cardsStudied,
    required Duration duration,

    /// Which game: flashcards, test, match, true_false, memory,
    /// speed_round. Shows a ✓ on that mode on the set page.
    String? mode,

    /// False for extra sessions of the same round, so one round counts
    /// once towards the "rate the app" popup.
    bool countsForReview = true,
  }) async {
    if (cardsStudied <= 0) return;

    try {
      final (type, body) = item(
        setId: setId,
        cardsStudied: cardsStudied,
        duration: duration,
        mode: mode,
      );
      final sent = await OfflineQueue.add(type, body);
      AppLogger.i(
        'Study session ${sent ? 'logged' : 'not sent yet'}: set $setId '
        '(${mode ?? "?"}), $cardsStudied cards, ${duration.inSeconds}s',
        _tag,
      );
      if (!sent) return;
      // A good moment to ask for a Play review (it decides if/when).
      if (countsForReview) AppReviewService.onStudySessionDone();
    } catch (e) {
      AppLogger.w('Study session log failed: $e', _tag);
    }
  }
}