import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:provider/provider.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../dialogs/daily_goal_sheet.dart';
import '../../l10n/l10n.dart';
import '../../models/feed_item.dart';
import '../../models/sponsored_ad.dart';
import '../../models/study_set.dart';
import '../../models/today_info.dart';
import '../../models/topic.dart';
import '../../models/user_summary.dart';
import '../../services/ad_service.dart';
import '../../services/api_service.dart';
import '../../services/block_service.dart';
import '../../services/card_progress_service.dart';
import '../../services/config_service.dart';
import '../../services/study_events.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/home_feed_set_card.dart';
import '../../widgets/home_mini_flashcards_card.dart';
import '../../widgets/home_quick_match_card.dart';
import '../../widgets/home_quick_quiz_card.dart';
import '../../widgets/home_sponsored_card.dart';
import '../../widgets/post_card.dart';
import '../../widgets/today_card.dart';
import '../../widgets/topic_picker.dart';
import '../../Utils/app_theme.dart';
import '../../l10n/counts.dart';
import '../../widgets/scroll_when_small.dart';

/// A creator shown in the "Top creators" row.
class _Creator {
  final UserSummary user;
  final int setsCount;

  const _Creator(this.user, this.setsCount);
}

/// A set you started, with your progress on it.
class _JumpBack {
  final StudySet set;
  final int mastered;
  final int learning;

  const _JumpBack(this.set, this.mastered, this.learning);

  int get total => set.flashcardsCount;

  int get notStudied => (total - mastered - learning).clamp(0, total);

  bool get started => mastered + learning > 0;

  double get masteredRatio => total == 0 ? 0 : mastered / total;

  static _JumpBack fromJson(Map<String, dynamic> m) => _JumpBack(
    StudySet.fromJson(m),
    int.tryParse('${m['mastered_count'] ?? 0}') ?? 0,
    int.tryParse('${m['learning_count'] ?? 0}') ?? 0,
  );
}

String _plural(int n, String word) => '$n ${n == 1 ? word : '${word}s'}';

// =====================================================================
// Personalized mixing
// =====================================================================

/// Blocks that get shuffled in between feed posts and sets.
/// Each one appears once on the home screen.
enum _Module {
  // Playable games.
  match,
  quiz,
  flashcards,
  // Browse rows.
  forYou, // "Because you like <your top topic>"
  othersStudying,
  popularSets,
  creators,
}

/// Your cards, weakest first (not mastered before mastered).
List<Flashcard> _weakFirst(
  List<Flashcard> cards,
  Map<int, String> status,
  Random r,
) {
  final usable = cards
      .where((c) => c.term.trim().isNotEmpty && c.definition.trim().isNotEmpty)
      .toList();
  final weak =
      usable.where((c) => status[c.id] != CardProgressService.mastered).toList()
        ..shuffle(r);
  final strong =
      usable.where((c) => status[c.id] == CardProgressService.mastered).toList()
        ..shuffle(r);
  return [...weak, ...strong];
}

/// Up to 10 of your weakest cards. Null if the set has fewer than 2.
FlashDeck? _deckFrom(
  StudySet set,
  List<Flashcard> cards,
  Map<int, String> status,
  Random r,
) {
  final deck = _weakFirst(cards, status, r).take(10).toList();
  return deck.length < 2 ? null : FlashDeck(set, deck);
}

/// Builds a 3-question quiz from one set, favouring cards you
/// haven't mastered. Null if the set is too small.
@visibleForTesting
QuickQuiz? quizFrom(
  StudySet set,
  List<Flashcard> cards,
  Map<int, String> status,
  Random r,
) {
  final ordered = _weakFirst(cards, status, r);
  if (ordered.length < 4) return null;

  final questions = <QuizQuestion>[];
  for (final c in ordered.take(3)) {
    final right = c.definition.trim();
    final wrong =
        ordered
            .where(
              (o) =>
                  o.id != c.id &&
                  o.definition.trim() != right &&
                  // Another meaning of the same term is right too.
                  o.term.trim() != c.term.trim(),
            )
            .map((o) => o.definition.trim())
            .toSet()
            .toList()
          ..shuffle(r);
    if (wrong.isEmpty) continue;
    final options = [right, ...wrong.take(3)]..shuffle(r);
    questions.add(QuizQuestion(c.term, options, options.indexOf(right)));
  }
  return questions.isEmpty ? null : QuickQuiz(set, questions);
}

/// Home tab, Quizlet-style and personalized: "Jump back in" first (or a
/// "Start here" card for new users), then your feed (posts + sets ranked
/// by what you study) with shuffled sections, games and sponsored cards
/// mixed in.
class DiscoverScreen extends StatefulWidget {
  /// Room at the top for Home's floating top bar, which slides away
  /// while scrolling down and comes back when scrolling up.
  final double topInset;

  const DiscoverScreen({super.key, this.topInset = 0});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with AutomaticKeepAliveClientMixin, RouteAware {
  static const _tag = 'DiscoverScreen';

  /// Feed pages load as you scroll, up to this many items.
  static const _maxFeedItems = 80;

  /// Items per horizontal row.
  static const _maxRowItems = 10;

  /// One sponsored card after every this many feed items.
  static const _adEvery = 12;

  /// AdMob native ads in the feed, at most.
  static const _maxNativeAds = 2;

  final _scroll = ScrollController();

  /// New on every pull-to-refresh, so the screen reshuffles.
  int _seed = DateTime.now().millisecondsSinceEpoch;
  late Random _rng = Random(_seed);

  // Top sections (from GET /home)
  List<_JumpBack> _jumpBackIn = [];
  List<StudySet> _othersStudying = [];
  List<StudySet> _popularSets = [];
  List<_Creator> _creators = [];
  QuickQuiz? _quiz;

  /// One of each game, built from your started sets (or popular ones
  /// for new users).
  List<MatchGame> _matches = [];
  List<QuickQuiz> _myQuizzes = [];
  List<FlashDeck> _decks = [];

  /// The module shown first, titled "Recommended for you".
  _Module? _firstModule;

  /// What you like: topic slugs (from the server's interest ranking, plus
  /// topics of your started sets) and authors of your started sets.
  Set<String> _interests = {};
  Set<int> _studiedAuthors = {};

  /// Your favourite topics as chips under the greeting, best first.
  List<Topic> _myTopics = [];

  /// "Because you like `topic`" row.
  Topic? _topTopic;
  List<StudySet> _topTopicSets = [];

  /// Days in a row you've studied (0 = none / broken).
  int _streak = 0;

  /// Cards due for a review now (smart review).
  int _reviewDue = 0;

  /// Cards studied today and streak freezes (null from older servers).
  TodayInfo? _today;

  /// Daily goal in cards (null = none), read in build.
  int? _goal;

  /// Back in the app on a new day: yesterday's numbers are over.
  late final AppLifecycleListener _lifecycle;

  /// Study results were saved since home was last loaded.
  bool _studied = false;
  Timer? _studiedTimer;

  /// Sponsored cards (from GET /home).
  List<SponsoredAd> _ads = [];

  // Community feed (from GET /feed), ranked for you.
  List<FeedItem> _items = [];

  /// Feed items with modules and ads mixed in: each entry is a
  /// FeedItem, _Module or SponsoredAd.
  List<Object> _blocks = [];

  /// Block id -> index, so items keep their state when the list shifts.
  Map<String, int> _keyIndex = {};

  /// Bumped on every (re)load; late responses from an older load are
  /// dropped so they can't overwrite fresh data.
  int _gen = 0;

  bool _loading = true;
  bool _loadingMore = false;

  /// Last "load more" failed: wait for a tap instead of retrying on
  /// every scroll frame.
  bool _loadMoreFailed = false;
  String? _nextBefore;
  String? _error;

  /// "Back to top" button; a notifier so scrolling doesn't rebuild the screen.
  final _showTop = ValueNotifier(false);

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    StudyEvents.saved.addListener(_onStudySaved);
    BlockService.changed.addListener(_onBlockChange);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final today = _today;
        if (today != null && today.date != localDay(DateTime.now())) {
          _refreshProgress();
        }
      },
    );
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route != null) AppRoutes.routeObserver.subscribe(this, route);
  }

  /// Back on home from another screen.
  @override
  void didPopNext() {
    if (_studied) _refreshSoon();
  }

  void _onStudySaved() {
    _studied = true;
    _refreshSoon();
  }

  /// Someone was blocked (their posts go at once) or unblocked: the rows,
  /// games and creators can all change, so everything is loaded again.
  void _onBlockChange() {
    final change = BlockService.changed.value;
    if (!mounted || change == null) return;
    if (change.blocked) {
      setState(() {
        _items = [..._items.where((i) => i.authorId != change.userId)];
        _rebuildBlocks();
      });
    }
    _load(refresh: true);
  }

  /// One refresh after the last save (a round saves several things).
  /// Behind another screen it waits until you're back on home.
  void _refreshSoon() {
    _studiedTimer?.cancel();
    _studiedTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || !_studied) return;
      if (ModalRoute.of(context)?.isCurrent ?? true) _refreshProgress();
    });
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    if (pos.extentAfter < 800) _loadMore();
    _showTop.value = pos.pixels > 800; // only notifies when it changes
  }

  @override
  void dispose() {
    AppRoutes.routeObserver.unsubscribe(this);
    StudyEvents.saved.removeListener(_onStudySaved);
    BlockService.changed.removeListener(_onBlockChange);
    _studiedTimer?.cancel();
    _lifecycle.dispose();
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    _showTop.dispose();
    super.dispose();
  }

  // ---------------- Personalization ----------------

  bool _isMine(int userId) => _studiedAuthors.contains(userId);

  int _topicHits(List<Topic> topics) =>
      topics.where((t) => _interests.contains(t.slug)).length;

  /// Keeps the server's "best for you" order but shuffles it lightly, so
  /// a refresh feels fresh: items only swap with near neighbours.
  static List<T> _jitter<T>(List<T> list, Random r) {
    final scored = [
      for (var i = 0; i < list.length; i++) (list[i], i + r.nextDouble() * 2.5),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return [for (final e in scored) e.$1];
  }

  static int _authorOf(FeedItem it) =>
      it.type == 'post' ? it.post!.userId : it.set!.userId;

  /// How much you'll like an item. The server's score (your topics,
  /// authors you like, likes, freshness) when there is one; otherwise
  /// the topics/authors we know about here.
  double _scoreOf(FeedItem it) {
    if (it.score > 0) return it.score;
    final topics = it.type == 'post' ? it.post!.topics : it.set!.topics;
    return _topicHits(topics) * 2.0 + (_isMine(_authorOf(it)) ? 1.5 : 0);
  }

  /// Ranks a feed page for you (best first, a little randomness), then
  /// spreads it out: the same kind never 3 times in a row and the same
  /// person never twice in a row (when possible).
  List<FeedItem> _rankFeed(List<FeedItem> items) {
    final scored = [
      for (final it in items) (it, _scoreOf(it) + _rng.nextDouble() * 0.8),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    final pool = [for (final e in scored) e.$1];
    final out = <FeedItem>[];
    while (pool.isNotEmpty) {
      final n = out.length;
      final tooManyOfKind = n >= 2 && out[n - 1].type == out[n - 2].type;
      bool ok(FeedItem x) =>
          (n == 0 || _authorOf(x) != _authorOf(out.last)) &&
          (!tooManyOfKind || x.type != out.last.type);
      final j = pool.indexWhere(ok);
      out.add(pool.removeAt(j >= 0 ? j : 0));
    }
    return out;
  }

  /// Mixes the modules (each once, in a shuffled order) between feed
  /// items: a game first, then 2–4 feed items between each module.
  /// Sponsored cards go after every [_adEvery] feed items; AdMob native
  /// ads sit halfway between them (free users only).
  void _rebuildBlocks() {
    final r = Random(_seed);
    // Sets turned off: no games or set rows, just the feed (and ads).
    final setsOn = ConfigService.setsEnabled;
    // A random game first, then the other games and rows shuffled.
    final games = [_Module.match, _Module.quiz, _Module.flashcards]..shuffle(r);
    final rest = [
      ...games.skip(1),
      _Module.othersStudying,
      _Module.popularSets,
      _Module.creators,
    ]..shuffle(r);
    // Your favourite topic comes early: right after the first game.
    final modules = setsOn
        ? [games.first, _Module.forYou, ...rest]
        : <_Module>[];
    _firstModule = setsOn ? games.first : null;
    final gaps = [for (final _ in modules) 2 + r.nextInt(3)];

    final blocks = <Object>[];
    var i = 0;
    for (var m = 0; m < modules.length; m++) {
      blocks.add(modules[m]);
      for (var g = 0; g < gaps[m] && i < _items.length; g++) {
        blocks.add(_items[i++]);
      }
    }
    blocks.addAll(_items.skip(i));

    // Blend in sponsored cards and AdMob native ads, never in the
    // first few feed items.
    final ads = _ads;
    final native = AdService.adsEnabled;
    if (ads.isEmpty && !native) {
      _setBlocks(blocks);
      return;
    }
    final mixed = <Object>[];
    var feedSeen = 0, a = 0, n = 0;
    for (final b in blocks) {
      mixed.add(b);
      if (b is! FeedItem) continue;
      feedSeen++;
      if (feedSeen % _adEvery == 0 && a < ads.length) {
        mixed.add(ads[a++]);
      } else if (native &&
          feedSeen % _adEvery == _adEvery ~/ 2 &&
          n < _maxNativeAds) {
        mixed.add(_NativeSlot(n++));
      }
    }
    _setBlocks(mixed);
  }

  void _setBlocks(List<Object> blocks) {
    _blocks = blocks;
    _keyIndex = {
      for (var i = 0; i < blocks.length; i++) _blockId(blocks[i]): i,
    };
  }

  /// Stable id for a block (used as its list key).
  static String _blockId(Object b) => switch (b) {
    _Module m => 'module-${m.name}',
    SponsoredAd a => 'ad-${a.id}',
    _NativeSlot s => 'native-${s.n}',
    FeedItem f => 'feed-${f.key}',
    _ => 'other-${identityHashCode(b)}',
  };


  // ---------------- Data ----------------

  Future<void> _fetchHome({required bool fresh, bool games = false}) async {
    final gen = _gen;
    final day = localDay(DateTime.now());
    final res = await ApiService().get(
      'home?today=$day',
      cacheAs: 'home',
      requireAuth: true,
      forceRefresh: fresh,
    );
    if (!mounted || gen != _gen) return;
    final data = Map<String, dynamic>.from(res as Map);

    // Seeded so a background refresh (after studying) keeps the same
    // order and nothing jumps under your finger.
    final r = Random(_seed);

    List<Map<String, dynamic>> raw(String key) {
      final v = data[key];
      return v is List
          ? v.whereType<Map>().map(Map<String, dynamic>.from).toList()
          : const [];
    }

    List<StudySet> sets(String key) => raw(key).map(StudySet.fromJson).toList();

    // Only sets you've actually started studying.
    final jump = raw('jump_back_in')
        .map(_JumpBack.fromJson)
        .where((j) => j.started)
        .toList();

    // Your topics, best first (GET /home "my_topics": onboarding picks,
    // what you study, save, like, search), plus your started sets' topics.
    final picked = data['my_topics'] is List
        ? (data['my_topics'] as List).map((e) => '$e')
        : const <String>[];
    _interests = {
      ...picked,
      for (final j in jump)
        for (final t in j.set.topics) t.slug,
    };
    _studiedAuthors = {for (final j in jump) j.set.userId};

    // Rows come ranked for you; just a light shuffle on top.
    final studying = _jitter(
      sets('others_studying'),
      r,
    ).take(_maxRowItems).toList();
    final popular = _jitter(
      sets('popular_sets'),
      r,
    ).take(_maxRowItems).toList();

    final myTopics = raw('topics').map(Topic.fromJson).take(8).toList();
    final top = data['top_topic'] is Map
        ? Map<String, dynamic>.from(data['top_topic'] as Map)
        : null;
    final topTopic = top?['topic'] is Map
        ? Topic.fromJson(Map<String, dynamic>.from(top!['topic'] as Map))
        : null;
    final topSets = topTopic == null
        ? <StudySet>[]
        : _jitter(
            (top!['sets'] is List ? top['sets'] as List : const [])
                .whereType<Map>()
                .map((e) => StudySet.fromJson(Map<String, dynamic>.from(e)))
                .toList(),
            r,
          ).take(_maxRowItems).toList();
    final streak = int.tryParse('${data['streak'] ?? 0}') ?? 0;
    // Missing from older servers: no review card.
    final review = data['review'];
    final reviewDue = review is Map
        ? int.tryParse('${review['due']}') ?? 0
        : 0;
    final today = TodayInfo.fromJson(data['today']);
    final creators =
        raw('creators')
            .map(
              (m) => _Creator(
                UserSummary.fromJson(m),
                int.tryParse('${m['sets_count'] ?? 0}') ?? 0,
              ),
            )
            .toList()
          // Creators whose sets you study come first.
          ..sort(
            (a, b) =>
                (_isMine(b.user.id) ? 1 : 0) - (_isMine(a.user.id) ? 1 : 0),
          );
    if (creators.length > 12) creators.removeRange(12, creators.length);
    final quiz = QuickQuiz.fromJson(data['quick_quiz']);
    final ads = raw(
      'sponsored',
    ).map(SponsoredAd.fromJson).whereType<SponsoredAd>().toList()..shuffle(r);

    AppLogger.i(
      'Home sections: jump ${jump.length}, '
      'studying ${studying.length}, popular ${popular.length}, '
      'creators ${creators.length}, quiz ${quiz?.set.id}, '
      'ads ${ads.length}, interests ${_interests.length}, '
      'top topic ${topTopic?.slug}, streak $streak',
      _tag,
    );

    if (!mounted || gen != _gen) return;
    setState(() {
      _jumpBackIn = jump;
      _othersStudying = studying;
      _popularSets = popular;
      _creators = creators;
      _quiz = quiz;
      _ads = ads;
      _myTopics = myTopics;
      _topTopic = topTopic;
      _topTopicSets = topSets;
      _streak = streak;
      _reviewDue = reviewDue;
      _today = today?.on(day);
      _rebuildBlocks();
    });

    // A saved answer from another day: get today's numbers.
    if (!fresh && today != null && today.date != day) _refreshProgress();

    // New users have no started sets: build the games from popular ones.
    if (games && ConfigService.setsEnabled) {
      final source = jump.isNotEmpty
          ? jump.map((j) => j.set).toList()
          : [...popular, ...studying];
      _loadGames(source, gen);
    }
  }

  /// Builds one match, one quiz and one flashcards round (in the
  /// background), each from a different set when possible. Uses your
  /// started sets, or popular ones for new users.
  Future<void> _loadGames(List<StudySet> sets, int gen) async {
    final r = Random(_seed);
    final picks = sets.where((s) => s.flashcardsCount >= 4).toList()
      ..shuffle(r);

    // Fetch the sets in parallel; a failed one is just skipped.
    final results = await Future.wait(
      picks.take(3).map((s) async {
        try {
          final res = await ApiService().get(
            'study-sets/${s.id}',
            requireAuth: true,
          );
          final data = Map<String, dynamic>.from(res as Map);
          final list = data['flashcards'];
          final cards = (list is List ? list : const [])
              .whereType<Map>()
              .map((e) => Flashcard.fromJson(Map<String, dynamic>.from(e)))
              .toList();
          final p = data['progress'];
          final status = <int, String>{
            for (final e in (p is Map ? p : const {}).entries)
              if (int.tryParse('${e.key}') != null)
                int.parse('${e.key}'): '${e.value}',
          };
          return (s, cards, status);
        } catch (e) {
          AppLogger.w('Game load failed for set ${s.id}: $e', _tag);
          return null;
        }
      }),
    );
    if (!mounted || gen != _gen) return;
    final loaded = results
        .whereType<(StudySet, List<Flashcard>, Map<int, String>)>()
        .toList();

    // One of each game, each from its own set when possible.
    final used = <int>{};
    T? pick<T>(T? Function(StudySet, List<Flashcard>, Map<int, String>) make) {
      for (final fresh in [true, false]) {
        for (final (set, cards, status) in loaded) {
          if (fresh && used.contains(set.id)) continue;
          final g = make(set, cards, status);
          if (g != null) {
            used.add(set.id);
            return g;
          }
        }
      }
      return null;
    }

    final match = pick(
      (s, c, st) => MatchGame.fromCards(s, c, status: st, random: r),
    );
    final quiz = pick((s, c, st) => quizFrom(s, c, st, r));
    final deck = pick((s, c, st) => _deckFrom(s, c, st, r));

    AppLogger.i(
      'Games from ${loaded.length} sets: match ${match != null}, '
      'quiz ${quiz != null}, flashcards ${deck != null}',
      _tag,
    );
    if (!mounted || gen != _gen) return;
    setState(() {
      _matches = [?match];
      _myQuizzes = [?quiz];
      _decks = [?deck];
    });
  }

  /// Save a home flashcards round, then refresh "Jump back in".
  void _saveResults(Map<int, bool> results) {
    if (results.isEmpty) return;
    CardProgressService.save(results).then((_) => _refreshProgress());
  }

  Future<FeedPage> _fetchFeed({String? before}) async {
    final params = [
      if (ConfigService.feedType != null) 'type=${ConfigService.feedType}',
      if (before != null) 'before=${Uri.encodeQueryComponent(before)}',
    ];
    final endpoint = params.isEmpty ? 'feed' : 'feed?${params.join('&')}';
    final res = await ApiService().get(
      endpoint,
      requireAuth: true,
      forceRefresh: true,
    );
    return FeedPage.fromJson(Map<String, dynamic>.from(res as Map));
  }

  Future<void> _load({bool refresh = false}) async {
    final gen = ++_gen;
    _loadMoreFailed = false;
    if (refresh) {
      HapticFeedback.selectionClick();
      _seed = DateTime.now().millisecondsSinceEpoch;
      _rng = Random(_seed);
    } else {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    AppLogger.i(refresh ? 'Refreshing home' : 'Loading home', _tag);

    final sections = _fetchHome(fresh: refresh, games: true).catchError((
      Object e,
    ) {
      AppLogger.w('Home sections failed: $e', _tag);
    });

    try {
      final page = await _fetchFeed();
      // Ranking needs your interests from /home.
      await sections;
      AppLogger.i(
        'Feed loaded: ${page.items.length} items, more: ${page.nextBefore != null}',
        _tag,
      );
      if (!mounted || gen != _gen) return;
      setState(() {
        _items = _rankFeed(page.items).take(_maxFeedItems).toList();
        _nextBefore = page.nextBefore;
        _error = null;
        _rebuildBlocks();
      });
    } catch (e) {
      AppLogger.e('Home load failed (refresh: $refresh): $e', tag: _tag);
      if (!mounted || gen != _gen) return;
      if (refresh && _items.isNotEmpty) {
        _snack(tr("Couldn't refresh. Try again."));
      } else {
        setState(() => _error = AppErrors.friendly(e));
      }
    } finally {
      if (mounted && gen == _gen && !refresh) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _loadMoreFailed) return;
    if (_nextBefore == null || _items.length >= _maxFeedItems) return;

    final gen = _gen;
    setState(() => _loadingMore = true);
    AppLogger.i('Loading more feed before $_nextBefore', _tag);

    try {
      final page = await _fetchFeed(before: _nextBefore);
      AppLogger.i('Feed page: +${page.items.length} items', _tag);
      if (!mounted || gen != _gen) return;
      final seen = _items.map((i) => i.key).toSet();
      final merged = [
        ..._items,
        ..._rankFeed(page.items.where((i) => !seen.contains(i.key)).toList()),
      ];
      final capped = merged.length >= _maxFeedItems;
      if (capped) AppLogger.i('Feed cap reached ($_maxFeedItems)', _tag);
      setState(() {
        _items = capped ? merged.take(_maxFeedItems).toList() : merged;
        _nextBefore = capped ? null : page.nextBefore;
        _rebuildBlocks();
      });
    } catch (e) {
      AppLogger.e('Feed load-more failed: $e', tag: _tag);
      if (mounted && gen == _gen) setState(() => _loadMoreFailed = true);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _retryLoadMore() {
    AppLogger.i('Retrying load more', _tag);
    setState(() => _loadMoreFailed = false);
    _loadMore();
  }

  /// You may have studied: refresh progress-based sections.
  void _refreshProgress() {
    _studied = false;
    _fetchHome(fresh: true).catchError((Object e) {
      AppLogger.w('Home refresh after study failed: $e', _tag);
    });
  }

  Future<void> _scrollToTop() async {
    AppLogger.i('Back to top from ${_scroll.offset.round()}px', _tag);
    HapticFeedback.lightImpact();
    // Far down: jump most of the way first so the animation stays short.
    if (_scroll.offset > 3000) _scroll.jumpTo(1500);
    await _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }


  void _createSet() {
    AppLogger.i('Create set from Start here', _tag);
    AppRoutes.openCreateSet(context).then((_) => _load(refresh: true));
  }

  void _snack(String text) {
    if (!mounted) return;
    AppToast.error(context, text);
  }


  void _openProfile(UserSummary? user, int userId) =>
      AppRoutes.openUserProfile(context, userId: userId, initialUser: user);

  void _openSet(StudySet set) =>
      AppRoutes.openStudySet(context, set).then((_) => _refreshProgress());

  void _openPostsFeed() => AppRoutes.openPostsFeed(context);

  void _openTopic(Topic t) {
    AppLogger.i('Opening topic ${t.slug} from home', _tag);
    AppRoutes.openPostsFeed(context, topic: t);
  }

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return tr('Good morning');
    if (h < 17) return tr('Good afternoon');
    return tr('Good evening');
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = _HomeColors.of(context);
    // Only the name matters here: other profile changes don't rebuild
    // the whole feed.
    final firstName = context
        .select<UserProvider, String>((u) => u.name)
        .trim()
        .split(' ')
        .first;
    _goal = context.select<UserProvider, int?>((u) => u.dailyGoal);

    // Space under the floating top bar (in the feed it's in item 0).
    Widget withBar(Widget child) => Padding(
      padding: EdgeInsets.only(top: widget.topInset),
      child: child,
    );

    if (_loading) {
      return ColoredBox(color: c.bg, child: withBar(_skeleton()));
    }

    if (_error != null) {
      return ColoredBox(
        color: c.bg,
        child: withBar(ScrollWhenSmall(child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.wifi_off_rounded, size: 56, color: AppTheme.accentText(context)),
                const SizedBox(height: 14),
                Text(
                  tr("Couldn't load home"),
                  style: TextStyle(
                    color: c.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.subtext),
                ),
                const SizedBox(height: 16),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: _accent),
                  onPressed: _load,
                  child: Text(tr('Try again')),
                ),
              ],
            ),
          ),
        ))),
      );
    }

    return ColoredBox(
      color: c.bg,
      child: Stack(
        children: [
          Positioned.fill(child: _feed(c, firstName)),
          Positioned(
            right: 16,
            bottom: 16,
            child: ValueListenableBuilder<bool>(
              valueListenable: _showTop,
              builder: (_, show, _) =>
                  _BackToTopButton(visible: show, onTap: _scrollToTop),
            ),
          ),
        ],
      ),
    );
  }

  Widget _feed(_HomeColors c, String firstName) {
    return RefreshIndicator(
      color: _accent,
      // Spinner starts below the floating top bar, not behind it.
      edgeOffset: widget.topInset,
      onRefresh: () => _load(refresh: true),
      child: ListView.builder(
        // ignore: deprecated_member_use
        cacheExtent: 1200,
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _blocks.length + 2,
        // When blocks shift (games load, an ad is hidden, more feed),
        // keyed items keep their state instead of rebuilding.
        findChildIndexCallback: (key) {
          if (key is! ValueKey<String>) return null;
          final i = _keyIndex[key.value];
          return i == null ? null : i + 1; // +1 for the header
        },
        itemBuilder: (context, i) {
          if (i == 0) return _header(c, firstName);
          if (i == _blocks.length + 1) return _footer(c);

          final block = _blocks[i - 1];
          final key = ValueKey(_blockId(block));
          if (block is _Module) {
            // Games keep their state when scrolled off screen.
            return _KeepAlive(key: key, child: _module(block, c));
          }
          if (block is SponsoredAd) {
            return KeyedSubtree(key: key, child: _adCard(block));
          }
          if (block is _NativeSlot) {
            // Kept alive so it doesn't reload while scrolling.
            return _KeepAlive(key: key, child: const NativeAdCard());
          }
          final item = block as FeedItem;
          final card = _feedCard(item, isFirstFeed: i == 1);
          // A clear way into the full posts feed, above the first post.
          final showPostsTitle = ConfigService.postsEnabled &&
              item.type == 'post' &&
              item.key == _firstPostKey;
          return KeyedSubtree(
            key: key,
            child: showPostsTitle
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(
                        tr('From the community'),
                        c,
                        actionLabel: tr('See all'),
                        onAction: _openPostsFeed,
                      ),
                      card,
                    ],
                  )
                : card,
          );
        },
      ),
    );
  }

  /// Key of the first post in the feed (where "From the community" goes).
  Object? get _firstPostKey {
    for (final it in _items) {
      if (it.type == 'post') return it.key;
    }
    return null;
  }

  Widget _adCard(SponsoredAd ad) {
    return Padding(
      key: ValueKey('ad-${ad.id}'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: SponsoredCard(ad: ad),
    );
  }

  Widget _feedCard(FeedItem item, {bool isFirstFeed = false}) {
    return Padding(
      key: ValueKey(item.key),
      padding: EdgeInsets.fromLTRB(16, isFirstFeed ? 8 : 0, 16, 14),
      child: item.type == 'post'
          ? PostCard(
              post: item.post!,
              onAuthorTap: () =>
                  _openProfile(item.post!.user, item.post!.userId),
            )
          : FeedSetCard(
              set: item.set!,
              onAuthorTap: () => _openProfile(item.set!.user, item.set!.userId),
            ),
    );
  }

  /// Greeting + "Jump back in" (or "Start here" for new users).
  Widget _header(_HomeColors c, String first) {
    final wide = MediaQuery.sizeOf(context).width - 32;
    final inProgress = _jumpBackIn.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: widget.topInset),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AutoText(
                first.isEmpty ? _greeting() : '${_greeting()}, $first',
                style: TextStyle(
                  color: c.text,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _streak > 0
                    ? trf('🔥 {0}-day streak. Keep it going!', [_streak])
                    : inProgress == 0
                    ? tr("Here's something good to study today")
                    : trf('You have {0} in progress', [_plural(inProgress, 'set')]),
                style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        if (ConfigService.setsEnabled)
          TodayCard(
            reviewDue: _reviewDue,
            // Home refreshes by itself once the answers are saved.
            onReview: () => AppRoutes.openReview(context),
            today: _today,
            goal: _goal,
            streak: _streak,
            onPickGoal: () => DailyGoalSheet.show(context),
          ),
        const UnsentStudyHint(),
        // Your favourite topics: one tap to everything in them.
        if (_myTopics.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              itemCount: _myTopics.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => TopicChip(
                topic: _myTopics[i],
                compact: true,
                onTap: () => _openTopic(_myTopics[i]),
              ),
            ),
          ),
        if (!ConfigService.setsEnabled)
          const SizedBox(height: 8)
        else if (_jumpBackIn.isNotEmpty) ...[
          _SectionTitle(tr('Jump back in'), c),
          _Carousel(
            height: 172 + MediaQuery.textScalerOf(context).scale(80),
            children: [
              for (final j in _jumpBackIn)
                _JumpBackTile(
                  item: j,
                  // One set: full width. More: peek the next one.
                  width: _jumpBackIn.length == 1 ? wide : wide - 40,
                  onTap: () => _openSet(j.set),
                ),
            ],
          ),
        ] else
          _StartHereCard(
            onCreate: _createSet,
            onExplore: _popularSets.isEmpty
                ? null
                : () => _openSet(_popularSets.first),
          ),
      ],
    );
  }

  /// One shuffled section. Empty ones take no space.
  Widget _module(_Module m, _HomeColors c) {
    const none = SizedBox.shrink();
    final isNew = _jumpBackIn.isEmpty;

    Widget section(String title, Widget child, {VoidCallback? onSeeAll}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionTitle(
                title,
                c,
                actionLabel: onSeeAll == null ? null : tr('See all'),
                onAction: onSeeAll,
              ),
              child,
            ],
          ),
        );

    String titled(String fallback) =>
        m == _firstModule ? tr('Recommended for you') : fallback;

    switch (m) {
      case _Module.match:
        if (_matches.isEmpty) return none;
        final g = _matches.first;
        return section(
          titled(isNew ? tr('Try a quick game') : tr('Beat the clock')),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: QuickMatchCard(
              key: ValueKey('match-${g.set.id}'),
              game: g,
              onOpenSet: () => _openSet(g.set),
            ),
          ),
        );

      case _Module.quiz:
        // Built quiz first; otherwise the server's pick.
        final q = _myQuizzes.isNotEmpty ? _myQuizzes.first : _quiz;
        if (q == null) return none;
        return section(
          titled(
            _myQuizzes.isNotEmpty && !isNew ? tr('Test yourself') : tr('Quick quiz'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: QuickQuizCard(
              // Same set = keep progress across rebuilds.
              key: ValueKey('quiz-${q.set.id}'),
              quiz: q,
              onOpenSet: () => _openSet(q.set),
            ),
          ),
        );

      case _Module.flashcards:
        if (_decks.isEmpty) return none;
        final d = _decks.first;
        return section(
          titled(isNew ? tr('Flip some cards') : tr('Review your cards')),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: MiniFlashcardsCard(
              key: ValueKey('deck-${d.set.id}'),
              deck: d,
              onResults: _saveResults,
              onOpenSet: () => _openSet(d.set),
            ),
          ),
        );

      case _Module.forYou:
        final topic = _topTopic;
        if (topic == null || _topTopicSets.isEmpty) return none;
        return section(
          trf('Because you like {0}', [topic.name]),
          onSeeAll: () => _openTopic(topic),
          _Carousel(
            height: 206,
            children: [
              for (final s in _topTopicSets)
                _SetTile(
                  set: s,
                  onTap: () => _openSet(s),
                  onAuthorTap: () => _openProfile(s.user, s.userId),
                ),
            ],
          ),
        );

      case _Module.othersStudying:
        if (_othersStudying.isEmpty) return none;
        return section(
          tr('What others are studying'),
          _Carousel(
            height: 206,
            children: [
              for (final s in _othersStudying)
                _StudyingTile(
                  set: s,
                  onTap: () => _openSet(s),
                  onAuthorTap: () => _openProfile(s.user, s.userId),
                ),
            ],
          ),
        );

      case _Module.popularSets:
        if (_popularSets.isEmpty) return none;
        return section(
          _interests.isEmpty
              ? tr('Popular flashcard sets')
              : tr('Popular sets for you'),
          _Carousel(
            height: 206,
            children: [
              for (final s in _popularSets)
                _SetTile(
                  set: s,
                  onTap: () => _openSet(s),
                  onAuthorTap: () => _openProfile(s.user, s.userId),
                ),
            ],
          ),
        );

      case _Module.creators:
        if (_creators.isEmpty) return none;
        return section(
          tr('Top creators'),
          _Carousel(
            height: 120,
            spacing: 6,
            children: [
              for (final cr in _creators)
                _CreatorTile(
                  creator: cr,
                  onTap: () => _openProfile(cr.user, cr.user.id),
                ),
            ],
          ),
        );
    }
  }

  /// Clear end of the home page, with a way to keep browsing.
  Widget _footer(_HomeColors c) {
    if (_items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(32, 30, 32, 0),
        child: Column(
          children: [
            Icon(Icons.travel_explore_rounded, size: 48, color: AppTheme.accentText(context)),
            const SizedBox(height: 10),
            Text(
              tr('Public posts and sets from others will show up here.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }
    if (_loadMoreFailed) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: TextButton.icon(
            onPressed: _retryLoadMore,
            style: TextButton.styleFrom(foregroundColor: AppTheme.accentText(context)),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(
              tr("Couldn't load more. Tap to retry"),
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      );
    }
    if (_loadingMore || _nextBefore != null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator(color: _accent)),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_rounded,
            color: _masteredGreen,
            size: 40,
          ),
          const SizedBox(height: 8),
          Text(
            tr("You're all caught up"),
            style: TextStyle(
              color: c.text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tr('Pull down for a fresh mix'),
            style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
          ),
          if (ConfigService.postsEnabled) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _openPostsFeed,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.accentText(context),
                side: const BorderSide(color: _accent, width: 1.5),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.dynamic_feed_rounded),
              label: Text(
                tr('Browse all posts'),
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _skeleton() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: const [
        ImageSkeleton(height: 26, width: 220, radius: 8, showIcon: false),
        SizedBox(height: 8),
        ImageSkeleton(height: 14, width: 180, radius: 7, showIcon: false),
        SizedBox(height: 28),
        ImageSkeleton(height: 16, width: 140, radius: 8, showIcon: false),
        SizedBox(height: 12),
        ImageSkeleton(height: 232, radius: 18, showIcon: false),
        SizedBox(height: 28),
        PostCardSkeleton(),
      ],
    );
  }
}

// =====================================================================
// Pieces
// =====================================================================
const _accent = Color(0xFF4255FF);

/// Same colours as the set page.
const _masteredGreen = Color(0xFF18AE79);
const _learningOrange = Color(0xFFFF8A00);

class _HomeColors {
  final Color bg, card, text, subtext, border;

  const _HomeColors(this.bg, this.card, this.text, this.subtext, this.border);

  static _HomeColors of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _HomeColors(
      theme.scaffoldBackgroundColor,
      theme.cardTheme.color ?? scheme.surface,
      scheme.onSurface,
      theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant,
      theme.dividerTheme.color ?? scheme.outlineVariant,
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final _HomeColors c;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionTitle(this.title, this.c, {this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: actionLabel == null
          ? const EdgeInsets.fromLTRB(16, 24, 16, 12)
          : const EdgeInsets.fromLTRB(16, 14, 16, 2),
      child: Row(
        children: [
          Expanded(
            child: AutoText(
              title,
              style: TextStyle(
                color: c.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onAction,
              child: Padding(
                // Easier to tap; the title row gets this space back above.
                padding: const EdgeInsets.fromLTRB(12, 10, 0, 10),
                child: Row(
                  children: [
                    Text(
                      actionLabel!,
                      style: TextStyle(
                        color: AppTheme.accentText(context),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: AppTheme.accentText(context),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Horizontal, swipeable row of tiles.
/// Vertical padding leaves room so card shadows aren't clipped.
class _Carousel extends StatelessWidget {
  final double height;
  final double spacing;
  final List<Widget> children;

  const _Carousel({
    required this.height,
    required this.children,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
        itemCount: children.length,
        separatorBuilder: (_, _) => SizedBox(width: spacing),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

// =====================================================================
// "Start here" card (new users)
// =====================================================================

/// First-time home: a friendly start instead of an empty "Jump back in".
/// Styled like the other home cards so it fits light and dark themes.
class _StartHereCard extends StatelessWidget {
  final VoidCallback onCreate;
  final VoidCallback? onExplore;

  const _StartHereCard({required this.onCreate, this.onExplore});

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Container(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _accent.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Header ----
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _accent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.rocket_launch_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr("Let's get you started"),
                        style: TextStyle(
                          color: c.text,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        tr('Make your first set, or study one others love.'),
                        style: TextStyle(
                          color: c.subtext,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---- Actions ----
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: onCreate,
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded, size: 22),
                      label: AutoText(
                        tr('Create a set'),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                if (onExplore != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: onExplore,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.accentText(context),
                          side: BorderSide(color: c.border, width: 1.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        icon: const Icon(Icons.explore_rounded, size: 20),
                        label: AutoText(
                          tr('Explore'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// "Jump back in"
// =====================================================================

/// "Jump back in" card: icon, title, % mastered pill, one bar
/// split by status (mastered · still learning · not studied), status chips
/// and a big Continue button.
class _JumpBackTile extends StatelessWidget {
  final _JumpBack item;
  final double width;
  final VoidCallback onTap;

  const _JumpBackTile({
    required this.item,
    required this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    final total = item.total;
    final pct = total == 0 ? 0 : (item.mastered * 100 / total).round();
    final grey = c.subtext;

    return SizedBox(
      width: width,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: c.border, width: 1.5),
          color: c.card,
          boxShadow: [
            BoxShadow(
              color: _accent.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ---- Header ----
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: _accent,
                        ),
                        child: const Icon(
                          Icons.style_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.set.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: c.text,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              termsText(total),
                              style: TextStyle(
                                color: c.subtext,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: _masteredGreen.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '$pct%',
                          style: TextStyle(
                            color: AppTheme.readable(Theme.of(context), _masteredGreen),
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),

                  // ---- One bar, split by status ----
                  _ProgressBar(
                    mastered: item.mastered,
                    learning: item.learning,
                    notStudied: item.notStudied,
                    track: c.text.withValues(alpha: 0.08),
                  ),
                  const SizedBox(height: 10),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _StatusChip(_masteredGreen, item.mastered, tr('Mastered')),
                        const SizedBox(width: 6),
                        _StatusChip(_learningOrange, item.learning, tr('Learning')),
                        const SizedBox(width: 6),
                        _StatusChip(grey, item.notStudied, tr('New')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // ---- Big Continue ----
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: onTap,
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 26),
                      label: AutoText(
                        tr('Continue'),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One rounded bar: green (mastered) → orange (learning) → track (new).
class _ProgressBar extends StatelessWidget {
  final int mastered, learning, notStudied;
  final Color track;

  const _ProgressBar({
    required this.mastered,
    required this.learning,
    required this.notStudied,
    required this.track,
  });

  @override
  Widget build(BuildContext context) {
    final total = mastered + learning + notStudied;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 12,
        color: track,
        child: total == 0
            ? null
            : TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (_, t, _) => LayoutBuilder(
                  builder: (_, box) {
                    final w = box.maxWidth * t;
                    return Row(
                      children: [
                        Container(
                          width: w * mastered / total,
                          color: _masteredGreen,
                        ),
                        Container(
                          width: w * learning / total,
                          color: _learningOrange,
                        ),
                      ],
                    );
                  },
                ),
              ),
      ),
    );
  }
}

/// Small tinted chip: ● 12 Mastered
class _StatusChip extends StatelessWidget {
  final Color color;
  final int count;
  final String label;

  const _StatusChip(this.color, this.count, this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          '$count $label',
          style: TextStyle(
            color: AppTheme.readable(Theme.of(context), color),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

// =====================================================================
// Set tiles (What others are studying / Popular flashcard sets)
// =====================================================================

/// Quizlet-style card: big rounded corners; soft shadow in light mode,
/// a thin slate border in dark mode. Ripple clipped to the corners.
class _TileShell extends StatelessWidget {
  final double width;
  final VoidCallback onTap;
  final Widget child;

  const _TileShell({
    required this.width,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    const radius = BorderRadius.all(Radius.circular(24));

    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: radius,
          border: dark
              ? Border.all(color: const Color(0xFF2E3856), width: 1.2)
              : null,
          boxShadow: dark
              ? null
              : [
                  BoxShadow(
                    color: const Color(0xFF282E3E).withValues(alpha: 0.07),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: child),
        ),
      ),
    );
  }
}

/// Set card like Quizlet's: cards icon tile and a pill on top, then the
/// title, "147 cards • by Author" and a ⋮ menu at the bottom.
class _QuizletSetTile extends StatelessWidget {
  final StudySet set;
  final VoidCallback onTap;
  final VoidCallback? onAuthorTap;

  /// Text in the top-right pill (e.g. "Trending", "#Biology").
  final String pill;
  final IconData pillIcon;

  const _QuizletSetTile({
    required this.set,
    required this.onTap,
    this.onAuthorTap,
    required this.pill,
    this.pillIcon = Icons.trending_up_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;

    // Light: pale tiles; dark: slate tiles (like Quizlet).
    final iconTile = dark ? const Color(0xFF2E3856) : const Color(0xFFE6F6FD);
    const iconColor = Color(0xFF29B6F6);
    final pillBg = dark ? const Color(0xFF586380) : const Color(0xFFE8EBFF);
    final pillText = dark ? Colors.white : const Color(0xFF282E3E);

    final author = set.authorName;
    final cards = set.flashcardsCount;

    return _TileShell(
      width: 290,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 22, 10, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- Icon tile + pill ----
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: iconTile,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.style_outlined,
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const Spacer(),
                Flexible(
                  flex: 6,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: pillBg,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(pillIcon, size: 15, color: pillText),
                          const SizedBox(width: 5),
                          Flexible(
                            child: AutoText(
                              pill,
                              style: TextStyle(
                                color: pillText,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Spacer(),

            // ---- Title ----
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Text(
                set.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ),
            const SizedBox(height: 6),

            // ---- "147 cards • by Author" + ⋮ ----
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAuthorTap,
                    child: NameWithTick(
                      author == null
                          ? trf('{0} cards', [cards])
                          : trf('{0} cards • by {1}', [cards, author]),
                      isPremium: author != null && (set.user?.isPremium ?? false),
                      style: TextStyle(
                        color: c.subtext,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: 32,
                  height: 32,
                  child: PopupMenuButton<String>(
                    padding: EdgeInsets.zero,
                    icon: Icon(
                      Icons.more_vert_rounded,
                      color: c.subtext,
                      size: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    onSelected: (v) {
                      if (v == 'open') onTap();
                      if (v == 'author') onAuthorTap?.call();
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'open',
                        child: Text(tr('Open set')),
                      ),
                      if (onAuthorTap != null)
                        PopupMenuItem(
                          value: 'author',
                          child: Text(trf('View {0}', [author ?? 'author'])),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "What others are studying".
class _StudyingTile extends StatelessWidget {
  final StudySet set;
  final VoidCallback onTap;
  final VoidCallback onAuthorTap;

  const _StudyingTile({
    required this.set,
    required this.onTap,
    required this.onAuthorTap,
  });

  @override
  Widget build(BuildContext context) => _QuizletSetTile(
    set: set,
    onTap: onTap,
    onAuthorTap: onAuthorTap,
    pill: set.topics.isNotEmpty ? set.topics.first.hashtag : 'Trending',
  );
}

/// "Popular flashcard sets".
class _SetTile extends StatelessWidget {
  final StudySet set;
  final VoidCallback onTap;
  final VoidCallback? onAuthorTap;

  const _SetTile({required this.set, required this.onTap, this.onAuthorTap});

  @override
  Widget build(BuildContext context) => _QuizletSetTile(
    set: set,
    onTap: onTap,
    onAuthorTap: onAuthorTap,
    pill: set.topics.isNotEmpty ? set.topics.first.hashtag : 'Popular',
    pillIcon: Icons.local_fire_department_rounded,
  );
}

class _CreatorTile extends StatelessWidget {
  final _Creator creator;
  final VoidCallback onTap;

  const _CreatorTile({required this.creator, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(
          children: [
            UserAvatar(user: creator.user, radius: 30),
            const SizedBox(height: 6),
            NameWithTick(
              creator.user.name,
              isPremium: creator.user.isPremium,
              style: TextStyle(
                color: c.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              setsText(creator.setsCount),
              style: TextStyle(
                color: c.subtext,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Floating "back to top" button
// =====================================================================
class _BackToTopButton extends StatelessWidget {
  final bool visible;
  final VoidCallback onTap;

  const _BackToTopButton({required this.visible, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedSlide(
        offset: visible ? Offset.zero : const Offset(0, 0.6),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: Material(
            color: _accent,
            shape: const CircleBorder(),
            elevation: 6,
            shadowColor: _accent.withValues(alpha: 0.4),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: Tooltip(
                message: tr('Back to top'),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Icon(
                    Icons.keyboard_arrow_up_rounded,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// Keep-alive wrapper
// =====================================================================

/// Keeps a game's state when it scrolls off screen, so it doesn't
/// rebuild (and reset) when it comes back.
/// Where an AdMob native ad goes in the feed.
class _NativeSlot {
  final int n;
  const _NativeSlot(this.n);
}

class _KeepAlive extends StatefulWidget {
  final Widget child;

  const _KeepAlive({super.key, required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
