import '../Utils/app_logger.dart';
import 'api_service.dart';

/// Starred ("bookmarked") flashcards for the current user.
class BookmarkService {
  static const _tag = 'Bookmarks';

  /// Star or un-star a card. Returns false if the server call failed.
  static Future<bool> set(int cardId, bool starred) async {
    try {
      if (starred) {
        await ApiService().post(
          'flashcards/$cardId/bookmark',
          {},
          requireAuth: true,
        );
      } else {
        await ApiService().delete(
          'flashcards/$cardId/bookmark',
          requireAuth: true,
        );
      }
      AppLogger.i('Card $cardId ${starred ? "starred" : "unstarred"}', _tag);
      return true;
    } catch (e) {
      AppLogger.w('Bookmark card $cardId failed: $e', _tag);
      return false;
    }
  }

  /// Save or unsave a whole set. Returns false if the server call failed.
  static Future<bool> saveSet(int setId, bool saved) async {
    try {
      if (saved) {
        await ApiService().post(
          'study-sets/$setId/bookmark',
          {},
          requireAuth: true,
        );
      } else {
        await ApiService().delete(
          'study-sets/$setId/bookmark',
          requireAuth: true,
        );
      }
      AppLogger.i('Set $setId ${saved ? "saved" : "unsaved"}', _tag);
      return true;
    } catch (e) {
      AppLogger.w('Save set $setId failed: $e', _tag);
      return false;
    }
  }
}