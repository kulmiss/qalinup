import '../Utils/app_logger.dart';
import 'api_service.dart';
import 'offline_queue.dart';

/// Per-card study status for the current user:
/// "mastered", "learning", or missing = not studied.
class CardProgressService {
  static const _tag = 'CardProgress';

  static const mastered = 'mastered';
  static const learning = 'learning';

  static StudyItem item(Map<int, bool> results) => (OfflineQueue.progress, {
    'results': [
      for (final e in results.entries) {'id': e.key, 'known': e.value},
    ],
  });

  /// Save the answers of a flashcards round: {cardId: knewIt}.
  /// Without internet they are kept and sent later (see [OfflineQueue]).
  static Future<void> save(Map<int, bool> results) async {
    if (results.isEmpty) return;
    try {
      final (type, body) = item(results);
      final sent = await OfflineQueue.add(type, body);
      AppLogger.i(
        'Progress for ${results.length} cards: ${sent ? 'saved' : 'not sent yet'}',
        _tag,
      );
    } catch (e) {
      AppLogger.w('Saving card progress failed: $e', _tag);
    }
  }

  /// Forget all progress on a set ("Reset progress").
  static Future<bool> reset(int setId) async {
    try {
      await ApiService().delete(
        'study-sets/$setId/progress',
        requireAuth: true,
      );
      AppLogger.i('Progress reset for set $setId', _tag);
      return true;
    } catch (e) {
      AppLogger.w('Progress reset failed for set $setId: $e', _tag);
      return false;
    }
  }
}
