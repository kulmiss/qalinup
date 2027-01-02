import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/constants.dart';
import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';
import '../../services/block_service.dart';
import '../../services/bookmark_service.dart';
import '../../services/card_progress_service.dart';
import '../../services/study_log_service.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/flip_card.dart';
import '../../widgets/one_time_hint.dart';
import '../../widgets/post_card.dart';
import '../../widgets/report_sheet.dart';
import '../../widgets/study_set_widgets.dart';
import 'create_set_screen.dart' show SetDeleted;
import '../../Utils/app_theme.dart';

export '../../widgets/study_set_widgets.dart' show showCardPreview;

/// Quizlet-style set page: card carousel, title/author, study modes,
/// progress, card preview and a sticky "Study" button.
class StudySetDetailScreen extends StatefulWidget {
  final StudySet set;
  final bool canReport;

  /// A challenge: this game ('match' or 'speed_round') starts right away.
  /// [set] must have its cards then.
  final String? play;

  const StudySetDetailScreen({
    super.key,
    required this.set,
    this.canReport = true,
    this.play,
  });

  @override
  State<StudySetDetailScreen> createState() => _StudySetDetailScreenState();
}

class _StudySetDetailScreenState extends State<StudySetDetailScreen>
    with TickerProviderStateMixin, ClosesWhenBlocked {
  static const _tag = 'StudySetDetail';

  final _pages = PageController(viewportFraction: 0.88);
  final _scroll = ScrollController();
  final _cardsKey = GlobalKey();
  bool _showStudyButton = false;

  // Tab controller for the cards section tabs (All / Bookmarked)
  late final TabController _cardsTabController;

  /// The set as opened, then the server's latest version (it can be
  /// edited from here).
  late StudySet _set = widget.set;

  @override
  int get authorId => _set.userId;

  List<Flashcard> _cards = [];
  bool _loading = true;
  String? _error;
  int _page = 0;

  /// Cards section order: false = original, true = A–Z by term.
  bool _alphabetic = false;

  /// cardId -> 'mastered' | 'learning'; missing = not studied.
  Map<int, String> _status = {};
  Set<int> _starred = {};

  /// Whether you saved this whole set to your library.
  bool _saved = false;

  /// Being sent right now. A second tap waits for the answer (like the heart
  /// on a post): two at once could arrive in the wrong order.
  bool _savingSet = false;
  final Set<int> _starring = {};

  /// When the current game (Test, True/False, Memory, Speed Round) opened.
  DateTime _gameStarted = DateTime.now();

  /// Modes you've ever played on this set: 'flashcards', 'match', …
  /// Free users get one play per game, so this drives the 🔒.
  Set<String> _played = {};

  /// Modes played since your last "Reset progress": the ✓ on each mode.
  Set<String> _done = {};

  /// Players on each game's leaderboard: {'match': 34, 'speed_round': 5}.
  Map<String, int> _boardPlayers = {};

  @override
  void initState() {
    super.initState();
    _cardsTabController = TabController(length: 2, vsync: this);
    _scroll.addListener(_checkStudyButton);
    if (widget.play != null) {
      _cards = widget.set.flashcards;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.play == 'match' ? _match() : _speedRound();
      });
    }
    _load();
  }

  @override
  void dispose() {
    _cardsTabController.dispose();
    _scroll.dispose();
    _pages.dispose();
    super.dispose();
  }

  // ----------------------------------------------------------------- logic

  void _checkStudyButton() {
    final box = _cardsKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    final screen = MediaQuery.sizeOf(context).height;
    // Hysteresis so it doesn't flicker at the edge.
    final show = _showStudyButton ? top < screen - 20 : top < screen - 120;
    if (show != _showStudyButton) setState(() => _showStudyButton = show);
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    AppLogger.i('Loading cards for set ${_set.id}', _tag);
    try {
      final res = await ApiService().get(
        'study-sets/${_set.id}',
        requireAuth: true,
        forceRefresh: true, // sets can be edited
      );
      final raw = (res as Map<String, dynamic>)['flashcards'] as List? ?? [];
      final cards = raw
          .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
          .toList();

      // {"12": "mastered"}; an empty one may arrive as [].
      final p = res['progress'];
      final status = <int, String>{
        for (final e in (p is Map ? p : const {}).entries)
          if (int.tryParse('${e.key}') != null)
            int.parse('${e.key}'): '${e.value}',
      };
      final b = res['bookmarks'];
      final starred = <int>{
        if (b is List)
          for (final id in b)
            if (int.tryParse('$id') != null) int.parse('$id'),
      };
      AppLogger.i(
        'Loaded ${cards.length} cards for set ${_set.id} '
        '(${status.length} with progress)',
        _tag,
      );

      if (mounted) {
        setState(() {
          _set = StudySet.fromJson(res);
          _cards = cards;
          if (_page >= cards.length) _page = 0; // cards were removed
          _status = status;
          _starred = starred;
          _saved = res['is_saved'] == true;
          _canEdit = res['can_edit'] == true;
          _played = {
            for (final m in (res['modes_played'] as List? ?? [])) '$m',
          };
          // Older servers don't send modes_done: same as played.
          _done = {
            for (final m in (res['modes_done'] ?? res['modes_played'] ?? []) as List) '$m',
          };
          final lb = res['leaderboards'];
          _boardPlayers = {
            if (lb is Map)
              for (final e in lb.entries)
                '${e.key}': int.tryParse('${e.value}') ?? 0,
          };
        });
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _checkStudyButton(),
        );
      }
    } catch (e) {
      AppLogger.e('Cards load failed for set ${_set.id}: $e', tag: _tag);
      if (mounted) setState(() => _error = AppErrors.friendly(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Cards in the chosen order (original or A–Z).
  List<Flashcard> get _sortedCards {
    if (!_alphabetic) return _cards;
    return [..._cards]
      ..sort((a, b) => a.term.toLowerCase().compareTo(b.term.toLowerCase()));
  }

  /// Optimistic save/unsave of the whole set, rolled back if it fails.
  Future<void> _toggleSaved() async {
    if (_savingSet) return;
    _savingSet = true;
    final next = !_saved;
    HapticFeedback.selectionClick();
    setState(() => _saved = next);

    final ok = await BookmarkService.saveSet(_set.id, next);
    _savingSet = false;
    if (!mounted) return;
    if (!ok) setState(() => _saved = !next);

    if (!ok) {
      AppToast.error(context, tr("Couldn't update. Try again."));
    } else {
      AppToast.success(context, next ? tr('Saved to your library') : tr('Removed from saved'));
    }
  }

  void _report() {
    AppLogger.i('Report tapped for set ${_set.id}', _tag);
    showReportSheet(context, type: ReportTarget.set, id: _set.id);
  }

  /// Public link to this set (web page with a preview for social apps).
  String get _shareUrl => _set.shareUrl;

  /// "Only me" sets have no public page, so they can't be shared.
  bool get _canShare => _set.visibleTo != 'just_me';

  /// Yours, or the owner lets anyone who can see it edit (from the server).
  bool _canEdit = false;

  Future<void> _edit() async {
    AppLogger.i('Editing set ${_set.id} from its page', _tag);
    final result = await AppRoutes.openCreateSet(context, set: _set);
    if (!mounted) return;
    if (result is SetDeleted) {
      Navigator.of(context).pop(result);
    } else if (result != null) {
      _load(); // fresh cards after the edit
    }
  }

  Future<void> _share() async {
    final set = _set;
    final count = _cards.isNotEmpty ? _cards.length : set.flashcardsCount;
    final text = [
      '${set.title} · $count cards',
      if (set.authorName != null) 'by ${set.authorName} on ${Constants.appNameStill}',
      _shareUrl,
    ].join('\n');

    AppLogger.i('Sharing set ${set.id}', _tag);
    try {
      final result = await SharePlus.instance.share(
        ShareParams(text: text, subject: set.title),
      );
      AppLogger.i('Share set ${set.id}: ${result.status.name}', _tag);
    } catch (e) {
      AppLogger.e('Share failed for set ${set.id}: $e', tag: _tag);
      await Clipboard.setData(ClipboardData(text: _shareUrl));
      if (!mounted) return;
      AppToast.success(context, tr('Link copied'));
    }
  }

  void _openAuthor() {
    final set = _set;
    AppLogger.i('Opening author ${set.userId} of set ${set.id}', _tag);
    AppRoutes.openUserProfile(
      context,
      userId: set.userId,
      initialUser: set.user,
    );
  }

  /// Optimistic star toggle, rolled back if saving fails.
  Future<void> _toggleStar(int cardId) async {
    if (!_starring.add(cardId)) return;
    final star = !_starred.contains(cardId);
    HapticFeedback.selectionClick();
    setState(() => star ? _starred.add(cardId) : _starred.remove(cardId));

    final ok = await BookmarkService.set(cardId, star);
    _starring.remove(cardId);
    if (!ok && mounted) {
      setState(() => star ? _starred.remove(cardId) : _starred.add(cardId));
      AppToast.error(context, tr("Couldn't save. Try again."));
    }
  }

  CardGroup _groupOf(Flashcard c) => CardGroup.of(c, _status);

  int _countOf(CardGroup g) => CardGroup.count(_cards, _status, g);

  void _openStudy(List<Flashcard> deck, String why) {
    if (deck.isEmpty) return;
    AppLogger.i(
      'Study set ${_set.id} ($why, ${deck.length} cards)',
      _tag,
    );
    AppRoutes.openFlashcards(
      context,
      setId: _set.id,
      title: _set.title,
      cards: deck,
      onResults: (r, finished) {
        _applyResults(r);
        if (finished) _markPlayed('flashcards');
      },
    );
  }

  void _study({bool shuffle = false, CardGroup? only}) {
    final deck = only == null
        ? [..._cards]
        : _cards.where((c) => _groupOf(c) == only).toList();
    if (shuffle) deck.shuffle();
    _openStudy(deck, trf('shuffle: {0}, only: {1}', [shuffle, only?.name ?? "all"]));
  }

  void _test() {
    if (_cards.length < 2) return _needMore(tr('Test'));
    AppLogger.i('Test for set ${_set.id}', _tag);
    _gameStarted = DateTime.now();
    AppRoutes.openTest(
      context,
      title: _set.title,
      cards: _cards,
      onResults: (r, finished) => _gameResults(r, 'test', finished),
      roundItems: (r, finished) => [
        CardProgressService.item(r),
        StudyLogService.item(
          setId: _set.id,
          cardsStudied: r.length,
          duration: DateTime.now().difference(_gameStarted),
          mode: finished ? 'test' : null,
        ),
      ],
    );
  }

  void _match() {
    if (_cards.length < 2) return _needMore(tr('Match'));
    AppLogger.i('Match for set ${_set.id}', _tag);
    AppRoutes.openMatch(
      context,
      setId: _set.id,
      title: _set.title,
      cards: _cards,
      shareKey: _set.shareKey,
      onResults: (r, finished) {
        _applyResults(r);
        if (finished) _markPlayed('match');
      },
    );
  }

  void _trueFalse() {
    if (_cards.length < 2) return _needMore(tr('True or False'));
    AppLogger.i('True/False for set ${_set.id}', _tag);
    _gameStarted = DateTime.now();
    AppRoutes.openTrueFalse(
      context,
      title: _set.title,
      cards: _cards,
      onResults: (r, finished) => _gameResults(r, 'true_false', finished),
    );
  }

  void _speedRound() {
    if (_cards.length < 2) return _needMore(tr('Speed Round'));
    AppLogger.i('Speed Round for set ${_set.id}', _tag);
    _gameStarted = DateTime.now();
    AppRoutes.openSpeedRound(
      context,
      setId: _set.id,
      title: _set.title,
      cards: _cards,
      shareKey: _set.shareKey,
      onResults: (r, finished) => _gameResults(r, 'speed_round', finished),
    );
  }

  void _memory() {
    if (_cards.length < 3) {
      AppToast.warning(context, tr('Memory needs at least 3 cards'));
      return;
    }
    AppLogger.i('Memory for set ${_set.id}', _tag);
    _gameStarted = DateTime.now();
    AppRoutes.openMemory(
      context,
      title: _set.title,
      cards: _cards,
      onResults: (r, finished) => _gameResults(r, 'memory', finished),
    );
  }

  /// Full image of a card: pinch to zoom, rounded corners.
  void _showImage(Flashcard card) {
    final url = card.imageUrl;
    if (url == null) return;
    AppLogger.i('Image of card ${card.id} opened', _tag);
    HapticFeedback.selectionClick();

    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.fromLTRB(16, 60, 16, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: InteractiveViewer(
                maxScale: 4,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: url,
                    fit: BoxFit.contain,
                    placeholder: (_, _) => const SizedBox(
                      width: 200,
                      height: 200,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                    errorWidget: (_, _, _) => const SizedBox(
                      width: 200,
                      height: 200,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white70,
                        size: 40,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              card.term,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            IconButton.filledTonal(
  tooltip: tr('Close'),
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }

  void _needMore(String mode) => AppToast.warning(context, trf('{0} needs at least 2 cards', [mode]));

  void _applyResults(Map<int, bool> results) {
    if (results.isEmpty) return;
    // Called while the study screen is disposing: update next microtask.
    Future.microtask(() {
      if (!mounted) return;
      setState(() {
        for (final e in results.entries) {
          _status[e.key] = e.value
              ? CardProgressService.mastered
              : CardProgressService.learning;
        }
      });
    });
    CardProgressService.save(results);
  }

  /// Results from a game: saved as card progress (so the set shows in
  /// "Jump back in") and as a study session (Recent, streaks), like
  /// Flashcards. Match logs its own session, so it uses _applyResults.
  /// Progress and the study session always count. Only a game played
  /// to the end marks the mode as played (✓, and 🔒 for free users).
  void _gameResults(Map<int, bool> results, String mode, bool finished) {
    if (results.isEmpty) return;
    _applyResults(results);
    if (finished) _markPlayed(mode);
    StudyLogService.log(
      setId: _set.id,
      cardsStudied: results.length,
      duration: DateTime.now().difference(_gameStarted),
      mode: finished ? mode : null,
    );
  }

  /// Free users get one play per game per set; Plus is unlimited.
  /// Flashcards always stays free.
  bool _locked(String mode) =>
      _played.contains(mode) && !context.read<UserProvider>().isPremium;

  /// Tapping a locked game: "You've finished your free …" screen,
  /// with an upgrade button that opens Ilays Plus.
  void _openPremium(String mode) {
    AppLogger.i('Locked mode $mode tapped on set ${_set.id}', _tag);
    HapticFeedback.selectionClick();
    final (title, icon) = switch (mode) {
      'test' => (tr('Test'), Icons.quiz_rounded),
      'match' => (tr('Match'), Icons.extension_rounded),
      'true_false' => (tr('True or False'), Icons.thumbs_up_down_rounded),
      'memory' => (tr('Memory'), Icons.grid_view_rounded),
      'speed_round' => (tr('Speed Round'), Icons.bolt_rounded),
      _ => ('game', Icons.lock_rounded),
    };
    AppRoutes.openModeLocked(context, modeTitle: title, modeIcon: icon).then((
      _,
    ) {
      if (mounted) setState(() {}); // just upgraded: unlock right away
    });
  }

  /// Ticks a mode right away (the server knows it after the next load).
  void _markPlayed(String mode) {
    Future.microtask(() {
      if (mounted) {
        setState(() {
          _played.add(mode);
          _done.add(mode);
        });
      }
    });
  }

  Future<void> _resetProgress() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Reset progress?')),
        content: Text(
          tr('All cards in this set will go back to "Not studied".'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(tr('Reset')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final done = await CardProgressService.reset(_set.id);
    if (!mounted) return;
    if (done) {
      // Cards back to "Not studied" and the ✓ on the modes cleared.
      // (Free plays already used stay used.)
      setState(() {
        _status = {};
        _done = {};
      });
    } else {
      AppToast.error(context, tr("Couldn't reset. Try again."));
    }
  }

  void _openCards({CardGroup? filter, bool starredOnly = false}) {
    AppLogger.i(
      'Opening cards of set ${_set.id} (${filter?.name ?? "all"})',
      _tag,
    );
    AppRoutes.openSetCards(
      context,
      title: _set.title,
      cards: _sortedCards,
      status: Map.of(_status),
      starred: _starred,
      onToggleStar: _toggleStar,
      initialFilter: filter,
      initialStarredOnly: starredOnly,
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  // ----------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final count = _cards.isNotEmpty
        ? _cards.length
        : _set.flashcardsCount;

    // Whole page inside the safe area (status bar, notch, nav bar).
    return ColoredBox(
      color: bg,
      child: SafeArea(
        child: Scaffold(
          backgroundColor: bg,
          // Banner under the page (free users only).
          bottomNavigationBar: const BannerAdBox(),
          appBar: CustomAppBar(
            backgroundColor: bg,
            showBackButton: true,
            trailing: [
              if (_canEdit)
                AppBarCircularButton(
                  icon: Icons.edit_outlined,
                  iconSize: 20,
                  tooltip: tr('Edit set'),
                  onPressed: _edit,
                ),
              if (_canShare)
                AppBarCircularButton(
                  icon: Icons.ios_share_rounded,
                  iconSize: 20,
                  tooltip: tr('Share set'),
                  onPressed: _share,
                ),

              // Not on your own sets (opened from "Flashcard sets").
              if (widget.canReport)
                AppBarCircularButton(
                  icon: _saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  iconSize: 20,
                  tooltip: _saved ? tr('Unsave set') : tr('Save set'),
                  onPressed: _toggleSaved,
                ),
              if (widget.canReport)
                AppBarCircularButton(
                  icon: Icons.flag_outlined,
                  iconSize: 20,
                  tooltip: tr('Report set'),
                  onPressed: _report,
                ),
            ],
          ),
          body: Stack(
            children: [
              RefreshIndicator(
                color: theme.colorScheme.primary,
                backgroundColor: cardColorOf(theme),
                onRefresh: _load,
                child: ListView(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 110),
                  children: [
                    _carousel(theme),
                    SetHeader(
                      set: _set,
                      count: count,
                      onAuthorTap: _openAuthor,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 22, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // First-time tip, pointing at the study modes.
                          OneTimeHint(
                            id: 'study_modes',
                            message:
                                tr('Pick a way to learn: flip cards, take a test or play a game'),
                            verticalOffset: 6,
                            delay: const Duration(milliseconds: 900),
                            child: const SizedBox(height: 1),
                          ),
                          ModeGroup(
                            enabled: _cards.isNotEmpty,
                            modes: _modes(),
                          ),
                        ],
                      ),
                    ),
                    if (!_loading && _cards.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: ProgressCard(
                          total: _cards.length,
                          notStudied: _countOf(CardGroup.notStudied),
                          learning: _countOf(CardGroup.learning),
                          mastered: _countOf(CardGroup.mastered),
                          onSelect: (g) => _openCards(filter: g),
                          onStudy: (g) => _study(only: g),
                          onReset: _status.isEmpty ? null : _resetProgress,
                        ),
                      ),
                    _cardsSectionWithTabs(theme),
                  ],
                ),
              ),
              if (_cards.isNotEmpty)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: StickyStudyButton(
                    visible: _showStudyButton,
                    count: count,
                    onPressed: () => _study(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _carousel(ThemeData theme) {
    final subtext = subtextOf(theme);
    // Taller when the set has pictures, so they fit on the back.
    final hasImages = _cards.any((c) => c.hasImage);

    return Column(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: SizedBox(
            height: hasImages ? 300 : 240,
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    child: ImageSkeleton(radius: 20, showIcon: false),
                  )
                : _cards.isEmpty
                ? const SizedBox.shrink()
                : PageView.builder(
                    controller: _pages,
                    itemCount: _cards.length,
                    onPageChanged: (i) => setState(() => _page = i),
                    itemBuilder: (_, i) {
                      final card = _cards[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: FlipCard(
                                key: ValueKey(card.id),
                                front: card.term,
                                back: card.definition,
                                backImageUrl: card.imageUrl,
                                // Our own image button sits there instead.
                                showImageHint: false,
                              ),
                            ),

                            // Image button: the full picture, top right.
                            if (card.hasImage)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: _ImageButton(
                                  onTap: () => _showImage(card),
                                ),
                              ),

                            Positioned(
                              right: 10,
                              bottom: 10,
                              child: IconButton(
                                tooltip: tr('Full screen'),
                                onPressed: () => _study(),
                                icon: Icon(
                                  Icons.open_in_full_rounded,
                                  size: 20,
                                  color: subtext,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
        if (!_loading && _cards.isNotEmpty) ...[
          const SizedBox(height: 12),
          PageDots(
            count: _cards.length,
            index: _page,
            color: theme.colorScheme.primary,
          ),
        ],
      ],
    );
  }

  /// "🏆 34" on games with a leaderboard ("🏆 Be #1" while empty).
  String _boardBadge(String mode) {
    final n = _boardPlayers[mode] ?? 0;
    return n == 0 ? tr('🏆 Be #1') : '🏆 $n';
  }

  List<StudyMode> _modes() => [
    StudyMode(
      icon: Icons.style_rounded,
      title: tr('Flashcards'),
      subtitle: tr('Know it or still learning — go card by card'),
      onTap: () => _study(),
      done: _done.contains('flashcards'),
    ),
    StudyMode(
      icon: Icons.quiz_rounded,
      title: tr('Test'),
      subtitle: tr('Pick the right definition for each term'),
      onTap: _locked('test') ? () => _openPremium('test') : _test,
      done: _done.contains('test'),
      locked: _locked('test'),
    ),
    StudyMode(
      icon: Icons.extension_rounded,
      title: tr('Match'),
      subtitle: tr('Pair terms and definitions against the clock'),
      onTap: _locked('match') ? () => _openPremium('match') : _match,
      done: _done.contains('match'),
      locked: _locked('match'),
      badge: _boardBadge('match'),
    ),
    StudyMode(
      icon: Icons.thumbs_up_down_rounded,
      title: tr('True or False'),
      subtitle: tr('Does the definition match? Tap True or False'),
      onTap: _locked('true_false')
          ? () => _openPremium('true_false')
          : _trueFalse,
      done: _done.contains('true_false'),
      locked: _locked('true_false'),
    ),
    StudyMode(
      icon: Icons.grid_view_rounded,
      title: tr('Memory'),
      subtitle: tr('Flip cards to find matching pairs'),
      onTap: _locked('memory') ? () => _openPremium('memory') : _memory,
      done: _done.contains('memory'),
      locked: _locked('memory'),
    ),
    StudyMode(
      icon: Icons.bolt_rounded,
      title: tr('Speed Round'),
      subtitle: tr('Beat the clock, answer fast and build combos'),
      onTap: _locked('speed_round')
          ? () => _openPremium('speed_round')
          : _speedRound,
      done: _done.contains('speed_round'),
      locked: _locked('speed_round'),
      badge: _boardBadge('speed_round'),
    ),
  ];

  /// "Original" / "Alphabetical" picker for the cards section.
  Widget _sortButton(ThemeData theme) {
    final onSurface = theme.colorScheme.onSurface;

    return PopupMenuButton<bool>(
      tooltip: tr('Sort cards'),
      initialValue: _alphabetic,
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (v) {
        AppLogger.i('Cards sorted ${v ? "A–Z" : "original"}', _tag);
        setState(() => _alphabetic = v);
      },
      itemBuilder: (_) => [
        for (final e in const {false: 'Original', true: 'Alphabetical'}.entries)
          PopupMenuItem(
            value: e.key,
            child: Text(
              e.value,
              style: TextStyle(
                color: onSurface,
                fontWeight: e.key == _alphabetic
                    ? FontWeight.w800
                    : FontWeight.w500,
              ),
            ),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _alphabetic ? tr('Alphabetical') : tr('Original'),
                style: TextStyle(
                  color: onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.sort_rounded, size: 20, color: subtextOf(theme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cardsSectionWithTabs(ThemeData theme) {
    final sorted = _sortedCards;
    final starredCards = sorted.where((c) => _starred.contains(c.id)).toList();

    return Column(
      key: _cardsKey,
      children: [
        const SizedBox(height: 28),
        if (!_loading && _cards.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.4,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                controller: _cardsTabController,
                dividerColor: Colors.transparent,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                labelColor: theme.colorScheme.onPrimary,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                tabs: [
                  Tab(
                    child: AutoText(
                      trf('All ({0})', [_cards.length]),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Tab(
                    child: AutoText(
                      trf('Bookmarked ({0})', [starredCards.length]),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        // "Cards" title + sort picker, under the tabs.
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  tr('Cards'),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (_cards.isNotEmpty) _sortButton(theme),
            ],
          ),
        ),
        // Sized to its content (no fixed height), so nothing gets cut off.
        AnimatedBuilder(
          animation: _cardsTabController,
          builder: (_, _) => _cardsTabController.index == 0
              ? _buildCardsPreviewList(theme, sorted)
              : _buildCardsPreviewList(theme, starredCards, isStarredTab: true),
        ),
      ],
    );
  }

  Widget _buildCardsPreviewList(
    ThemeData theme,
    List<Flashcard> list, {
    bool isStarredTab = false,
  }) {
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            ImageSkeleton(height: 96, radius: 16, showIcon: false),
            SizedBox(height: 10),
            ImageSkeleton(height: 96, radius: 16, showIcon: false),
          ],
        ),
      );
    }
    if (_error != null) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          children: [
            Icon(
              Icons.wifi_off_rounded,
              size: 44,
              color: AppTheme.accentText(context),
            ),
            const SizedBox(height: 10),
            Text(
              tr("Couldn't load the cards"),
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _load, child: Text(tr('Try again'))),
          ],
        ),
      );
    }
    if (list.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Center(
          child: Text(
            isStarredTab ? tr('No bookmarked cards yet') : tr('No cards in this set'),
            style: TextStyle(color: subtextOf(theme)),
          ),
        ),
      );
    }
    return Column(
      children: [
        for (final c in list.take(3))
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TermTile(
                card: c,
                color: theme.colorScheme.surfaceContainerHighest,
                group: _groupOf(c),
                starred: _starred.contains(c.id),
                onStar: () => _toggleStar(c.id),
                onTap: () => showCardPreview(context, c),
              ),
            ),
          ),
        if (list.length > 3)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => _openCards(starredOnly: isStarredTab),
                icon: const Icon(Icons.view_agenda_outlined, size: 20),
                label: AutoText(trf('View all {0} cards', [list.length])),
              ),
            ),
          ),
      ],
    );
  }
}

/// Small round "photo" button on a carousel card.
class _ImageButton extends StatelessWidget {
  final VoidCallback onTap;

  const _ImageButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Tooltip(
      message: tr('See image'),
      child: Material(
        color: scheme.primary.withValues(alpha: 0.12),
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(Icons.image_rounded, size: 18, color: AppTheme.accentText(context)),
          ),
        ),
      ),
    );
  }
}
