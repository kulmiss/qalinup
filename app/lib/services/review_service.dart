import '../Utils/app_logger.dart';
import '../models/study_set.dart';
import 'api_service.dart';
import 'card_progress_service.dart';
import 'offline_queue.dart';
import 'study_log_service.dart';

/// A card that is due for review, and the set it comes from.
class ReviewCard {
  final Flashcard card;
  final int setId;
  final String setTitle;

  const ReviewCard({
    required this.card,
    required this.setId,
    this.setTitle = '',
  });

  /// Null when the item is broken (no id, no set, no text).
  static ReviewCard? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = int.tryParse('${raw['id']}');
    final setId = int.tryParse('${raw['study_set_id']}');
    final term = '${raw['term'] ?? ''}'.trim();
    final definition = '${raw['definition'] ?? ''}'.trim();
    if (id == null || setId == null || term.isEmpty || definition.isEmpty) {
      return null;
    }
    final image = raw['image_path'];
    return ReviewCard(
      card: Flashcard(
        id: id,
        term: term,
        definition: definition,
        position: int.tryParse('${raw['position']}') ?? 0,
        imagePath: image is String ? image : null,
      ),
      setId: setId,
      setTitle: '${raw['set_title'] ?? ''}',
    );
  }
}

/// What GET /review answers.
class ReviewData {
  /// All cards that are due (can be more than [cards]).
  final int dueCount;

  /// When the next card comes back. Only sent when nothing is due.
  final DateTime? nextDueAt;
  final List<ReviewCard> cards;

  const ReviewData({
    this.dueCount = 0,
    this.nextDueAt,
    this.cards = const [],
  });

  /// Without the cards you already knew in a round that isn't sent yet, so
  /// a review without internet doesn't ask them again.
  ReviewData without(Map<int, bool> waiting) {
    final left = [for (final c in cards) if (waiting[c.card.id] != true) c];
    if (left.length == cards.length) return this;
    return ReviewData(
      dueCount: dueCount - (cards.length - left.length),
      nextDueAt: nextDueAt,
      cards: left,
    );
  }

  factory ReviewData.fromJson(Object? raw) {
    final data = raw is Map ? raw : const {};
    final list = data['cards'];
    final cards = (list is List ? list : const [])
        .map(ReviewCard.fromJson)
        .whereType<ReviewCard>()
        .toList();
    return ReviewData(
      dueCount: int.tryParse('${data['due_count']}') ?? cards.length,
      nextDueAt: DateTime.tryParse('${data['next_due_at'] ?? ''}')?.toLocal(),
      cards: cards,
    );
  }
}

/// Smart review: cards from all your sets, right before you'd forget them.
class ReviewService {
  ReviewService._();

  static const _tag = 'Review';

  static Future<ReviewData> fetch() async {
    final res = await ApiService().get(
      'review',
      requireAuth: true,
      forceRefresh: true,
    );
    final data = ReviewData.fromJson(res).without(OfflineQueue.waitingAnswers());
    AppLogger.i('${data.dueCount} cards due, ${data.cards.length} loaded', _tag);
    return data;
  }

  /// Saves a round: the answers, plus one study session per set (that
  /// set's cards, and its share of the time).
  static Future<void> saveRound(
    Map<int, bool> results,
    List<ReviewCard> cards,
    Duration duration,
  ) async {
    if (results.isEmpty) return;
    final perSet = _perSet(results, cards);
    final total = perSet.values.fold(0, (a, b) => a + b);
    // All at once: everything is on the phone before anything is sent.
    final saves = [CardProgressService.save(results)];
    var first = true;
    for (final e in perSet.entries) {
      saves.add(StudyLogService.log(
        setId: e.key,
        cardsStudied: e.value,
        duration: duration * (e.value / total),
        // One round = one good moment, however many sets were in it.
        countsForReview: first,
      ));
      first = false;
    }
    await Future.wait(saves);
  }

  /// The same as [saveRound] sends, for a round that is still open.
  static List<StudyItem> roundItems(
    Map<int, bool> results,
    List<ReviewCard> cards,
    Duration duration,
  ) => [
    if (results.isNotEmpty) CardProgressService.item(results),
    for (final e in _perSet(results, cards).entries)
      StudyLogService.item(
        setId: e.key,
        cardsStudied: e.value,
        duration: duration * (e.value / results.length),
      ),
  ];

  /// How many cards of each set were answered.
  static Map<int, int> _perSet(Map<int, bool> results, List<ReviewCard> cards) {
    final perSet = <int, int>{};
    for (final c in cards) {
      if (results.containsKey(c.card.id)) {
        perSet[c.setId] = (perSet[c.setId] ?? 0) + 1;
      }
    }
    return perSet;
  }
}
