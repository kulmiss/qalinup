import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilays_flutter/Providers/user_provider.dart';
import 'package:provider/provider.dart';

import '../Utils/app_logger.dart';
import '../models/feed_item.dart';
import '../models/study_set.dart';
import '../models/topic.dart';
import '../models/user_summary.dart';
import '../services/api_service.dart';
import '../services/card_progress_service.dart';
import '../widgets/feed_set_card.dart';
import '../widgets/flip_card.dart';
import '../widgets/quick_quiz_card.dart';
import '../widgets/post_card.dart';
import '../widgets/quick_match_card.dart';
import 'posts_feed_screen.dart';
import 'study_set_detail_screen.dart';
import 'user_profile_screen.dart';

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
enum _Module {
  // Playable games: a first round near the top, a second further down.
  match,
  quiz,
  flashcards,
  match2,
  quiz2,
  flashcards2,
  // Browse rows.
  othersStudying,
  popularSets,
  creators,
}

/// A short flashcards round (up to 10 cards) from one of your sets.
class _FlashDeck {
  final StudySet set;
  final List<Flashcard> cards;

  const _FlashDeck(this.set, this.cards);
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
_FlashDeck? _deckFrom(
  StudySet set,
  List<Flashcard> cards,
  Map<int, String> status,
  Random r,
) {
  final deck = _weakFirst(cards, status, r).take(10).toList();
  return deck.length < 2 ? null : _FlashDeck(set, deck);
}

/// Builds a 3-question quiz from one of your sets, favouring cards you
/// haven't mastered. Null if the set is too small.
QuickQuiz? _quizFrom(
  StudySet set,
  List<Flashcard> cards,
  Map<int, String> status,
  Random r,
) {
  final ordered = _weakFirst(cards, status, r);
  if (ordered.length < 4) return null;

  final questions = <QuizQuestion>[];
  for (final c in ordered.take(3)) {
    final wrong =
        ordered
            .where((o) => o.id != c.id && o.definition != c.definition)
            .map((o) => o.definition)
            .toSet()
            .toList()
          ..shuffle(r);
    if (wrong.isEmpty) continue;
    final options = [c.definition, ...wrong.take(3)]..shuffle(r);
    questions.add(QuizQuestion(c.term, options, options.indexOf(c.definition)));
  }
  return questions.isEmpty ? null : QuickQuiz(set, questions);
}

/// Home tab, Quizlet-style and personalized: "Jump back in" first, then
/// your feed (posts + sets ranked by what you study) with shuffled
/// sections and quizzes mixed in.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with AutomaticKeepAliveClientMixin {
  static const _tag = 'DiscoverScreen';

  /// Feed pages load as you scroll, up to this many items.
  static const _maxFeedItems = 60;

  /// Items per horizontal row.
  static const _maxRowItems = 10;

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

  /// One of each game, built from your started sets.
  List<MatchGame> _matches = [];
  List<QuickQuiz> _myQuizzes = [];
  List<_FlashDeck> _decks = [];

  /// The module shown first, titled "Recommended for you".
  _Module? _firstModule;

  /// What you study: topic slugs and authors of your started sets.
  Set<String> _interests = {};
  Set<int> _studiedAuthors = {};

  // Community feed (from GET /feed), ranked for you.
  List<FeedItem> _items = [];

  /// Feed items with modules mixed in: each entry is a FeedItem or _Module.
  List<Object> _blocks = [];

  bool _loading = true;
  bool _loadingMore = false;
  String? _nextBefore;
  String? _error;
  bool _showTop = false; // "back to top" button

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 800) _loadMore();
      final show = _scroll.offset > 800;
      if (show != _showTop) setState(() => _showTop = show);
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // ---------------- Personalization ----------------

  bool _isMine(int userId) => _studiedAuthors.contains(userId);

  int _topicHits(List<Topic> topics) =>
      topics.where((t) => _interests.contains(t.slug)).length;

  /// Sets sharing your topics or authors first, with a bit of randomness.
  List<StudySet> _rankSets(List<StudySet> sets) {
    final scored = [
      for (final s in sets)
        (
          s,
          _topicHits(s.topics) * 2 +
              (_isMine(s.userId) ? 1.5 : 0) +
              _rng.nextDouble() * 1.5,
        ),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final e in scored) e.$1];
  }

  /// Ranks a feed page for you, then spreads posts and sets so the same
  /// kind never shows more than twice in a row (when possible).
  List<FeedItem> _rankFeed(List<FeedItem> items) {
    final scored = [
      for (final it in items)
        (
          it,
          (it.type == 'post'
                  ? _topicHits(it.post!.topics) * 2 +
                        (_isMine(it.post!.userId) ? 1.5 : 0)
                  : _topicHits(it.set!.topics) * 2 +
                        (_isMine(it.set!.userId) ? 1.5 : 0)) +
              _rng.nextDouble() * 2,
        ),
    ]..sort((a, b) => b.$2.compareTo(a.$2));

    final pool = [for (final e in scored) e.$1];
    final out = <FeedItem>[];
    while (pool.isNotEmpty) {
      var k = 0;
      final n = out.length;
      if (n >= 2 && out[n - 1].type == out[n - 2].type) {
        final j = pool.indexWhere((x) => x.type != out.last.type);
        if (j >= 0) k = j;
      }
      out.add(pool.removeAt(k));
    }
    return out;
  }

  /// Mixes the modules (in a shuffled order) between feed items:
  /// A game first, then 2–4 feed items between each module.
  void _rebuildBlocks() {
    final r = Random(_seed);
    // A random game first, then the other games and rows shuffled.
    final games = [_Module.match, _Module.quiz, _Module.flashcards]..shuffle(r);
    final rest = [
      ...games.skip(1),
      _Module.othersStudying,
      _Module.popularSets,
      _Module.creators,
    ]..shuffle(r);
    // Second round of games goes lower down.
    final more = [_Module.match2, _Module.quiz2, _Module.flashcards2]
      ..shuffle(r);
    final modules = [games.first, ...rest, ...more];
    _firstModule = games.first;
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
    _blocks = blocks;
  }

  // ---------------- Data ----------------

  Future<void> _fetchHome({required bool fresh, bool games = false}) async {
    final res = await ApiService().get(
      'home',
      requireAuth: true,
      forceRefresh: fresh,
    );
    final data = Map<String, dynamic>.from(res);

    List<Map<String, dynamic>> raw(String key) => (data[key] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    List<StudySet> sets(String key) => raw(key).map(StudySet.fromJson).toList();

    // Only sets you've actually started studying.
    final jump = raw('jump_back_in')
        .map(_JumpBack.fromJson)
        .where((j) => j.started)
        .toList();

    _interests = {
      for (final j in jump)
        for (final t in j.set.topics) t.slug,
    };
    _studiedAuthors = {for (final j in jump) j.set.userId};

    final studying = _rankSets(sets('others_studying'))
        .take(_maxRowItems)
        .toList();
    final popular = _rankSets(sets('popular_sets')).take(_maxRowItems).toList();
    final creators =
        raw('creators')
            .map(
              (m) => _Creator(
                UserSummary.fromJson(m),
                m['sets_count'] as int? ?? 0,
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

    AppLogger.i(
      'Home sections: jump ${jump.length}, '
      'studying ${studying.length}, popular ${popular.length}, '
      'creators ${creators.length}, quiz ${quiz?.set.id}, '
      'interests ${_interests.length}',
      _tag,
    );

    if (!mounted) return;
    setState(() {
      _jumpBackIn = jump;
      _othersStudying = studying;
      _popularSets = popular;
      _creators = creators;
      _quiz = quiz;
    });

    if (games) _loadGames(jump);
  }

  /// Builds one match, one quiz and one flashcards round from up to 3 of
  /// your started sets (in the background), each from a different set
  /// when possible.
  Future<void> _loadGames(List<_JumpBack> jump) async {
    final r = Random(_seed);
    final picks = jump.where((j) => j.total >= 2).toList()..shuffle(r);
    final loaded = <(StudySet, List<Flashcard>, Map<int, String>)>[];

    for (final j in picks.take(5)) {
      try {
        final res = await ApiService().get(
          'study-sets/${j.set.id}',
          requireAuth: true,
        );
        final data = Map<String, dynamic>.from(res);
        final cards = (data['flashcards'] as List? ?? [])
            .map((e) => Flashcard.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        final p = data['progress'];
        final status = <int, String>{
          for (final e in (p is Map ? p : const {}).entries)
            if (int.tryParse('${e.key}') != null)
              int.parse('${e.key}'): '${e.value}',
        };
        loaded.add((j.set, cards, status));
      } catch (e) {
        AppLogger.w('Game load failed for set ${j.set.id}: $e', _tag);
      }
    }

    // Up to 2 of each game, each from its own set, preferring sets no
    // other game used yet.
    final used = <int>{};
    List<T> pick<T>(
      T? Function(StudySet, List<Flashcard>, Map<int, String>) make,
    ) {
      final out = <T>[];
      final mine = <int>{};
      for (final fresh in [true, false]) {
        for (final (set, cards, status) in loaded) {
          if (out.length == 2) return out;
          if (mine.contains(set.id) || (fresh && used.contains(set.id))) {
            continue;
          }
          final g = make(set, cards, status);
          if (g != null) {
            used.add(set.id);
            mine.add(set.id);
            out.add(g);
          }
        }
      }
      return out;
    }

    final matches = pick(
      (s, c, st) => MatchGame.fromCards(s, c, status: st, random: r),
    );
    final quizzes = pick((s, c, st) => _quizFrom(s, c, st, r));
    final decks = pick((s, c, st) => _deckFrom(s, c, st, r));

    AppLogger.i(
      'Games from ${loaded.length} sets: ${matches.length} match, '
      '${quizzes.length} quiz, ${decks.length} flashcards',
      _tag,
    );
    if (!mounted) return;
    setState(() {
      _matches = matches;
      _myQuizzes = quizzes;
      _decks = decks;
    });
  }

  /// Save a home flashcards round, then refresh "Jump back in".
  void _saveResults(Map<int, bool> results) {
    if (results.isEmpty) return;
    CardProgressService.save(results).then((_) => _refreshProgress());
  }

  Future<FeedPage> _fetchFeed({String? before}) async {
    final endpoint = before == null
        ? 'feed'
        : 'feed?before=${Uri.encodeQueryComponent(before)}';
    final res = await ApiService().get(
      endpoint,
      requireAuth: true,
      forceRefresh: true,
    );
    return FeedPage.fromJson(Map<String, dynamic>.from(res));
  }

  Future<void> _load({bool refresh = false}) async {
    if (refresh) {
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
      if (!mounted) return;
      setState(() {
        _items = _rankFeed(page.items).take(_maxFeedItems).toList();
        _nextBefore = page.nextBefore;
        _error = null;
        _rebuildBlocks();
      });
    } catch (e) {
      AppLogger.e('Home load failed (refresh: $refresh): $e', tag: _tag);
      if (!mounted) return;
      if (refresh && _items.isNotEmpty) {
        _snack("Couldn't refresh. Try again.");
      } else {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted && !refresh) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _nextBefore == null) return;
    if (_items.length >= _maxFeedItems) return;

    setState(() => _loadingMore = true);
    AppLogger.i('Loading more feed before $_nextBefore', _tag);

    try {
      final page = await _fetchFeed(before: _nextBefore);
      AppLogger.i('Feed page: +${page.items.length} items', _tag);
      if (!mounted) return;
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
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  /// You may have studied: refresh progress-based sections.
  void _refreshProgress() {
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

  void _openProfile(UserSummary? user, int userId) {
    AppLogger.i('Opening profile of user $userId', _tag);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserProfileScreen(userId: userId, initialUser: user),
      ),
    );
  }

  void _openSet(StudySet set) {
    AppLogger.i('Opening set ${set.id} from home', _tag);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StudySetDetailScreen(set: set)),
    ).then((_) => _refreshProgress());
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _openPostsFeed() {
    AppLogger.i('Opening posts feed', _tag);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PostsFeedScreen()),
    );
  }

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = _HomeColors.of(context);
    final firstName = context
        .watch<UserProvider>()
        .name
        .trim()
        .split(' ')
        .first;

    if (_loading) return ColoredBox(color: c.bg, child: _skeleton());

    if (_error != null) {
      return ColoredBox(
        color: c.bg,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 56, color: _accent),
                const SizedBox(height: 14),
                Text(
                  "Couldn't load home",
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
                  child: const Text('Try again'),
                ),
              ],
            ),
          ),
        ),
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
            child: _BackToTopButton(visible: _showTop, onTap: _scrollToTop),
          ),
        ],
      ),
    );
  }

  Widget _feed(_HomeColors c, String firstName) {
    return RefreshIndicator(
      color: _accent,
      onRefresh: () => _load(refresh: true),
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: _blocks.length + 2,
        itemBuilder: (context, i) {
          if (i == 0) return _header(c, firstName);
          if (i == _blocks.length + 1) return _footer(c);

          final block = _blocks[i - 1];
          if (block is _Module) {
            return KeyedSubtree(
              key: ValueKey('module-${block.name}'),
              child: _module(block, c),
            );
          }
          return _feedCard(block as FeedItem, isFirstFeed: i == 1);
        },
      ),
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

  /// Greeting + "Jump back in": always on top.
  Widget _header(_HomeColors c, String first) {
    final wide = MediaQuery.sizeOf(context).width - 32;
    final inProgress = _jumpBackIn.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                first.isEmpty ? _greeting() : '${_greeting()}, $first',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.text,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                inProgress == 0
                    ? "Here's something good to study today"
                    : 'You have ${_plural(inProgress, 'set')} in progress',
                style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        if (_jumpBackIn.isNotEmpty) ...[
          _SectionTitle('Jump back in', c),
          _Carousel(
            height: 244,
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
        ],
      ],
    );
  }

  /// One shuffled section. Empty ones take no space.
  Widget _module(_Module m, _HomeColors c) {
    const none = SizedBox.shrink();
    Widget section(String title, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [_SectionTitle(title, c), child],
      ),
    );
    Widget quiz(QuickQuiz q, String title, String keyPrefix) => section(
      title,
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: QuickQuizCard(
          // Same set = keep progress across rebuilds.
          key: ValueKey('$keyPrefix-${q.set.id}'),
          quiz: q,
          onOpenSet: () => _openSet(q.set),
        ),
      ),
    );

    String titled(String fallback) =>
        m == _firstModule ? 'Recommended for you' : fallback;

    switch (m) {
      case _Module.match:
      case _Module.match2:
        final slot = m == _Module.match ? 0 : 1;
        if (_matches.length <= slot) return none;
        final g = _matches[slot];
        return section(
          titled(slot == 0 ? 'Beat the clock' : 'One more match?'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: QuickMatchCard(
              key: ValueKey('match-$slot-${g.set.id}'),
              game: g,
              onOpenSet: () => _openSet(g.set),
            ),
          ),
        );

      case _Module.quiz:
      case _Module.quiz2:
        // Your quizzes first; the server's pick fills the remaining slot.
        final pool = [..._myQuizzes, if (_quiz != null) _quiz!];
        final slot = m == _Module.quiz ? 0 : 1;
        if (pool.length <= slot) return none;
        final q = pool[slot];
        final mine = slot < _myQuizzes.length;
        return quiz(
          q,
          titled(mine ? 'Test yourself' : 'Quick quiz'),
          'quiz-$slot',
        );

      case _Module.flashcards:
      case _Module.flashcards2:
        final slot = m == _Module.flashcards ? 0 : 1;
        if (_decks.length <= slot) return none;
        final d = _decks[slot];
        return section(
          titled(slot == 0 ? 'Review your cards' : 'Keep the streak going'),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: _MiniFlashcardsCard(
              key: ValueKey('deck-$slot-${d.set.id}'),
              deck: d,
              onResults: _saveResults,
              onOpenSet: () => _openSet(d.set),
            ),
          ),
        );

      case _Module.othersStudying:
        if (_othersStudying.isEmpty) return none;
        return section(
          'What others are studying',
          _Carousel(
            height: 172,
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
              ? 'Popular flashcard sets'
              : 'Popular sets for you',
          _Carousel(
            height: 164,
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
          'Top creators',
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
            const Icon(Icons.travel_explore_rounded, size: 48, color: _accent),
            const SizedBox(height: 10),
            Text(
              'Public posts and sets from others will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
            ),
          ],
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
            "You're all caught up",
            style: TextStyle(
              color: c.text,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pull down for a fresh mix',
            style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: _openPostsFeed,
            style: OutlinedButton.styleFrom(
              foregroundColor: _accent,
              side: const BorderSide(color: _accent, width: 1.5),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.dynamic_feed_rounded),
            label: const Text(
              'Browse all posts',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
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

  const _SectionTitle(this.title, this.c) : onAction = null, actionLabel = null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: _accent,
                    size: 20,
                  ),
                ],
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
        separatorBuilder: (_, __) => SizedBox(width: spacing),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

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
              blurRadius: 16,
              offset: const Offset(0, 6),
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
                              _termsLabel(total),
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
                          style: const TextStyle(
                            color: _masteredGreen,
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
                  Row(
                    children: [
                      _StatusChip(_masteredGreen, item.mastered, 'Mastered'),
                      const SizedBox(width: 6),
                      _StatusChip(_learningOrange, item.learning, 'Learning'),
                      const SizedBox(width: 6),
                      _StatusChip(grey, item.notStudied, 'New'),
                    ],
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
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded, size: 26),
                      label: const Text(
                        'Continue',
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
                builder: (_, t, __) => LayoutBuilder(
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
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

// =====================================================================
// Mini flashcards, like the full flashcards screen:
// swipe right = Know, left = Still learning, tap to flip.
// =====================================================================
const _learnOrange = _learningOrange;
const _knowGreen = _masteredGreen;

class _MiniFlashcardsCard extends StatefulWidget {
  final _FlashDeck deck;

  /// {cardId: knewIt}, sent when a round ends.
  final void Function(Map<int, bool> results) onResults;
  final VoidCallback onOpenSet;

  const _MiniFlashcardsCard({
    super.key,
    required this.deck,
    required this.onResults,
    required this.onOpenSet,
  });

  @override
  State<_MiniFlashcardsCard> createState() => _MiniFlashcardsCardState();
}

class _MiniFlashcardsCardState extends State<_MiniFlashcardsCard> {
  static const _tag = 'MiniFlashcards';

  final _swipeKey = GlobalKey<_MiniSwipeCardState>();

  late List<Flashcard> _deck = widget.deck.cards;
  int _index = 0;
  final _know = <int>{};
  final _learning = <int>{};
  final _results = <int, bool>{};

  bool get _finished => _index >= _deck.length;

  void _answer(bool known) {
    HapticFeedback.lightImpact();
    final id = _deck[_index].id;
    setState(() {
      if (known) {
        _know.add(id);
        _learning.remove(id);
      } else {
        _learning.add(id);
        _know.remove(id);
      }
      _results[id] = known;
      _index++;
    });
    if (_finished) {
      AppLogger.i(
        'Home flashcards on set ${widget.deck.set.id}: '
        '${_know.length} know, ${_learning.length} learning',
        _tag,
      );
      widget.onResults(Map.of(_results));
      _results.clear();
    }
  }

  void _undo() {
    if (_index == 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index--;
      final id = _deck[_index].id;
      _know.remove(id);
      _learning.remove(id);
      _results.remove(id);
    });
  }

  void _restart({bool onlyLearning = false}) {
    setState(() {
      _deck = onlyLearning
          ? widget.deck.cards.where((c) => _learning.contains(c.id)).toList()
          : widget.deck.cards;
      if (!onlyLearning) {
        _know.clear();
        _learning.clear();
      }
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: _accent.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _top(c),
          const SizedBox(height: 12),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            child: _finished ? _summary(c) : _deckView(c),
          ),
        ],
      ),
    );
  }

  /// Set name, "3 / 10" and undo.
  Widget _top(_HomeColors c) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: _accent,
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(Icons.style_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Flashcards',
                style: TextStyle(
                  color: c.text,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                widget.deck.set.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: c.subtext,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (!_finished) ...[
          Text(
            '${_index + 1} / ${_deck.length}',
            style: TextStyle(
              color: c.text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (_index > 0)
            IconButton(
              tooltip: 'Undo',
              visualDensity: VisualDensity.compact,
              onPressed: _undo,
              icon: Icon(Icons.undo_rounded, color: c.subtext, size: 20),
            ),
        ],
      ],
    );
  }

  // ---------------------------------------------------------- studying

  Widget _deckView(_HomeColors c) {
    final next = _index + 1 < _deck.length ? _deck[_index + 1] : null;
    final card = _deck[_index];

    return Column(
      key: const ValueKey('deck'),
      children: [
        // Thin progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: _index / _deck.length),
            duration: const Duration(milliseconds: 250),
            builder: (_, v, __) => LinearProgressIndicator(
              value: v,
              minHeight: 4,
              color: _accent,
              backgroundColor: c.text.withValues(alpha: 0.08),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Still learning (left) · Know (right)
        Row(
          children: [
            _CountBubble(
              value: _learning.length,
              color: _learnOrange,
              label: 'Still learning',
            ),
            const Spacer(),
            _CountBubble(
              value: _know.length,
              color: _knowGreen,
              label: 'Know',
              alignEnd: true,
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Card stack: next card peeks underneath.
        SizedBox(
          height: 380,
          child: Stack(
            children: [
              if (next != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Opacity(
                      opacity: 0.6,
                      child: FlipCard(
                        key: ValueKey('peek-${next.id}-$_index'),
                        front: next.term,
                        back: next.definition,
                        backImageUrl: next.imageUrl,
                        fontSize: 24,
                        radius: 28,
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: _MiniSwipeCard(
                  key: _swipeKey,
                  cardKey: ValueKey('card-${card.id}-$_index'),
                  card: card,
                  onSwiped: _answer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ✕ hint ✓
        Row(
          children: [
            _RoundAnswer(
              icon: Icons.close_rounded,
              color: _learnOrange,
              tooltip: 'Still learning',
              onTap: () => _swipeKey.currentState?.throwCard(false),
            ),
            Expanded(
              child: Text(
                'Tap to flip · swipe right if you know it',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.subtext, fontSize: 12),
              ),
            ),
            _RoundAnswer(
              icon: Icons.check_rounded,
              color: _knowGreen,
              tooltip: 'Know',
              onTap: () => _swipeKey.currentState?.throwCard(true),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------- summary

  Widget _summary(_HomeColors c) {
    final total = widget.deck.cards.length;
    final known = _know.length;
    final learning = _learning.length;
    final pct = total == 0 ? 0.0 : known / total;
    final allKnown = learning == 0;

    return Column(
      key: const ValueKey('summary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          allKnown
              ? 'Way to go! You know everything 🎉'
              : "You're doing brilliantly!",
          style: TextStyle(
            color: c.text,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          allKnown
              ? 'Try another round to lock it in.'
              : 'Keep focusing on the tough terms.',
          style: TextStyle(color: c.subtext, fontSize: 14),
        ),
        const SizedBox(height: 16),

        // Ring + breakdown
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: pct),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, __) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 9,
                          strokeCap: StrokeCap.round,
                          color: _knowGreen,
                          backgroundColor: _learnOrange.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    Text(
                      '${(pct * 100).round()}%',
                      style: TextStyle(
                        color: c.text,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  children: [
                    _SummaryRow(label: 'Know', value: known, color: _knowGreen),
                    const SizedBox(height: 10),
                    _SummaryRow(
                      label: 'Still learning',
                      value: learning,
                      color: _learnOrange,
                    ),
                    const SizedBox(height: 10),
                    _SummaryRow(label: 'Cards', value: total, color: c.subtext),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        if (!allKnown) ...[
          SizedBox(
            height: 50,
            child: FilledButton(
              onPressed: () => _restart(onlyLearning: true),
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'Keep reviewing ${_plural(learning, 'term')}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: 50,
          child: OutlinedButton(
            onPressed: () => _restart(),
            style: OutlinedButton.styleFrom(
              foregroundColor: _accent,
              side: BorderSide(color: c.border, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Restart flashcards',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        TextButton(
          onPressed: widget.onOpenSet,
          child: const Text(
            'Open full set',
            style: TextStyle(color: _accent, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// The swipeable card. Horizontal drags only, so the page still scrolls.
class _MiniSwipeCard extends StatefulWidget {
  final Key cardKey;
  final Flashcard card;
  final ValueChanged<bool> onSwiped; // true = know

  const _MiniSwipeCard({
    super.key,
    required this.cardKey,
    required this.card,
    required this.onSwiped,
  });

  @override
  State<_MiniSwipeCard> createState() => _MiniSwipeCardState();
}

class _MiniSwipeCardState extends State<_MiniSwipeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  Animation<double>? _tween;
  double _drag = 0;
  bool _throwing = false;

  static const _threshold = 90.0;

  @override
  void didUpdateWidget(_MiniSwipeCard old) {
    super.didUpdateWidget(old);
    // Next card arrived: start centred.
    if (old.cardKey != widget.cardKey) {
      _anim.stop();
      _tween = null;
      _drag = 0;
      _throwing = false;
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  double get _dx => _tween?.value ?? _drag;

  void _animateTo(
    double target, {
    required Curve curve,
    required Duration duration,
    VoidCallback? then,
  }) {
    _anim.duration = duration;
    _tween = Tween(begin: _dx, end: target).animate(
      CurvedAnimation(parent: _anim, curve: curve),
    )..addListener(() => setState(() {}));
    _anim.forward(from: 0).whenComplete(() {
      _drag = target;
      _tween = null;
      then?.call();
    });
  }

  /// Fly off to the side (swipe or ✓ / ✕ buttons).
  void throwCard(bool know) {
    if (_throwing) return;
    _throwing = true;
    final w = MediaQuery.sizeOf(context).width;
    _animateTo(
      know ? w * 1.3 : -w * 1.3,
      curve: Curves.easeOut,
      duration: const Duration(milliseconds: 260),
      then: () => widget.onSwiped(know),
    );
  }

  void _onStart(DragStartDetails d) {
    _anim.stop();
    _drag = _dx; // catch it mid-spring
    _tween = null;
    setState(() {});
  }

  void _onEnd(DragEndDetails d) {
    final v = d.velocity.pixelsPerSecond.dx;
    if (_drag > _threshold || v > 700) {
      throwCard(true);
    } else if (_drag < -_threshold || v < -700) {
      throwCard(false);
    } else {
      // Bouncy spring back to the middle.
      _animateTo(
        0,
        curve: Curves.elasticOut,
        duration: const Duration(milliseconds: 650),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dx = _dx;
    final w = MediaQuery.sizeOf(context).width;
    final t = (dx / _threshold).clamp(-1.0, 1.0); // -1 learn … +1 know
    final knowing = t > 0;
    final tint = knowing ? _knowGreen : _learnOrange;
    final strength = t.abs();
    final theme = Theme.of(context);
    final cardColor = theme.cardTheme.color ?? theme.colorScheme.surface;

    return GestureDetector(
      onHorizontalDragStart: _throwing ? null : _onStart,
      onHorizontalDragUpdate: _throwing
          ? null
          : (d) => setState(() => _drag += d.delta.dx),
      onHorizontalDragEnd: _throwing ? null : _onEnd,
      child: Transform.translate(
        offset: Offset(dx, dx.abs() * 0.05),
        child: Transform.rotate(
          angle: (dx / w) * 0.18,
          alignment: Alignment.bottomCenter,
          child: Stack(
            children: [
              Positioned.fill(
                child: FlipCard(
                  key: widget.cardKey,
                  front: widget.card.term,
                  back: widget.card.definition,
                  backImageUrl: widget.card.imageUrl,
                  fontSize: 24,
                  radius: 28,
                ),
              ),
              if (strength > 0.05)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: tint.withValues(alpha: strength),
                          width: 1.5,
                        ),
                        color: cardColor.withValues(alpha: 0.78 * strength),
                      ),
                      alignment: Alignment.center,
                      child: Opacity(
                        opacity: strength,
                        child: Text(
                          knowing ? 'Know' : 'Still learning',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: tint,
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small round ✕ / ✓ button next to the hint.
class _RoundAnswer extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  const _RoundAnswer({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Material(
      color: color.withValues(alpha: 0.10),
      shape: CircleBorder(side: BorderSide(color: color, width: 1.5)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: color, size: 24),
        ),
      ),
    ),
  );
}

class _CountBubble extends StatelessWidget {
  final int value;
  final Color color;
  final String label;
  final bool alignEnd;

  const _CountBubble({
    required this.value,
    required this.color,
    required this.label,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      constraints: const BoxConstraints(minWidth: 40),
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1.5),
        color: color.withValues(alpha: 0.08),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: Text(
          '$value',
          key: ValueKey(value),
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ),
    );
    final text = Text(
      label,
      style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: alignEnd
          ? [text, const SizedBox(width: 8), bubble]
          : [bubble, const SizedBox(width: 8), text],
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final int value;
  final Color color;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Text(
          '$value',
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

// =====================================================================
// Set tiles (What others are studying / Popular flashcard sets)
// =====================================================================

/// Per-set colors, picked from the set id so each card stays the same color.
const _tilePalette = [
  [Color(0xFF4255FF), Color(0xFF7B8CFF)],
  [Color(0xFF18AE79), Color(0xFF5BD6A8)],
  [Color(0xFFFF8A00), Color(0xFFFFB55C)],
  [Color(0xFFE94E77), Color(0xFFFF8FAB)],
  [Color(0xFF7E57C2), Color(0xFFB39DDB)],
  [Color(0xFF0097A7), Color(0xFF4DD0E1)],
];

List<Color> _paletteFor(Object id) =>
    _tilePalette[id.hashCode.abs() % _tilePalette.length];

String _termsLabel(int n) => '$n ${n == 1 ? 'term' : 'terms'}';

/// Rounded card with border, soft shadow and ripple, clipped to its corners.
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
    return SizedBox(
      width: width,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, child: child),
        ),
      ),
    );
  }
}

/// Avatar + author name, tappable to open the profile.
class _AuthorRow extends StatelessWidget {
  final StudySet set;
  final VoidCallback? onTap;
  final bool showChevron;

  const _AuthorRow({required this.set, this.onTap, this.showChevron = false});

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          UserAvatar(user: set.user, radius: 11),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              set.authorName ?? 'Unknown',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (showChevron)
            Icon(Icons.chevron_right_rounded, color: c.subtext, size: 20),
        ],
      ),
    );
  }
}

/// "What others are studying": colored cover + title + author.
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
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    final colors = _paletteFor(set.id);

    return _TileShell(
      width: 220,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Cover ----
          Container(
            height: 62,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _termsLabel(set.flashcardsCount),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---- Body ----
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    set.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const Spacer(),
                  _AuthorRow(set: set, onTap: onAuthorTap),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Popular flashcard sets": Quizlet-style card.
class _SetTile extends StatelessWidget {
  final StudySet set;
  final VoidCallback onTap;
  final VoidCallback? onAuthorTap;

  const _SetTile({required this.set, required this.onTap, this.onAuthorTap});

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    final colors = _paletteFor(set.id);

    return _TileShell(
      width: 260,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 4,
                  height: 38,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: colors,
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    set.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: c.text,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: colors.first.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.style_rounded, size: 13, color: colors.first),
                  const SizedBox(width: 4),
                  Text(
                    _termsLabel(set.flashcardsCount),
                    style: TextStyle(
                      color: colors.first,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Divider(height: 1, color: c.border),
            const SizedBox(height: 10),
            _AuthorRow(set: set, onTap: onAuthorTap, showChevron: true),
          ],
        ),
      ),
    );
  }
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
            Text(
              creator.user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${creator.setsCount} ${creator.setsCount == 1 ? 'set' : 'sets'}',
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
              child: const Tooltip(
                message: 'Back to top',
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
