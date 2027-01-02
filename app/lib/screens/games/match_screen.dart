import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../Utils/app_logger.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/constants.dart';
import '../../dialogs/quit_game_dialog.dart';
import '../../l10n/l10n.dart';
import '../../models/pair_tile.dart';
import '../../models/study_set.dart';
import '../../models/user_summary.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';
import '../../services/card_progress_service.dart';
import '../../services/study_log_service.dart';
import '../../widgets/celebrate.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/one_time_hint.dart';
import '../../widgets/post_card.dart';
import '../../widgets/study_set_widgets.dart';
import '../../widgets/auto_text.dart';
import '../../Utils/app_theme.dart';

const _wrongRed = Color(0xFFFF4D67);
const _silver = Color(0xFF9AA3B5);
const _bronze = Color(0xFFCD7F32);

// =====================================================================
// Match: tap a term and its definition to clear them. Beat the clock.
// Scores go to a per-set leaderboard; friends can be challenged.
// =====================================================================
class MatchScreen extends StatefulWidget {
  final int setId;
  final String title;
  final List<Flashcard> cards;

  /// What goes after /s/ in the challenge link (share code, or the id).
  final String? shareKey;

  /// Card results {cardId: knewIt}, like the other study modes.
  /// When null (e.g. opened from a challenge link) they're saved here.
  final void Function(Map<int, bool> results, bool finished)? onResults;

  const MatchScreen({
    super.key,
    required this.setId,
    required this.title,
    required this.cards,
    this.shareKey,
    this.onResults,
  });

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

/// One leaderboard row.
class _Score {
  final int rank;
  final int timeMs;
  final bool isMe;
  final UserSummary user;

  const _Score({
    required this.rank,
    required this.timeMs,
    required this.isMe,
    required this.user,
  });

  factory _Score.fromJson(Map<String, dynamic> j) => _Score(
    rank: j['rank'] as int,
    timeMs: j['time_ms'] as int,
    isMe: j['is_me'] == true,
    user: UserSummary.fromJson(Map<String, dynamic>.from(j['user'])),
  );
}

class _MatchScreenState extends State<MatchScreen> {
  static const _tag = 'MatchScreen';
  static const _pairs = 6;

  List<PairTile> _tiles = [];
  final Set<int> _cleared = {};
  final Set<int> _flash = {}; // just matched: green for a moment
  int? _selected;
  Set<int> _wrong = {};
  int _wrongTick = 0; // bumps to re-trigger the shake
  final _clock = Stopwatch();
  Timer? _ticker;

  /// This round was already saved as a study session.
  bool _logged = false;

  /// Played to the end at least once (unlocks nothing, but marks the
  /// mode as played; leaving early doesn't).
  bool _completedOnce = false;

  /// Cards you got wrong at least once this round.
  final Set<int> _missed = {};

  /// cardId -> matched first try (true) or after a miss (false).
  /// Saved as card progress so the set shows in "Jump back in".
  final Map<int, bool> _results = {};

  // ---- Result / leaderboard ----
  int _lastMs = 0;
  int? _bestMs; // your best on this set (from the server)
  bool _newBest = false;
  List<_Score> _scores = [];
  int? _myRank;
  int _players = 0;
  bool _boardLoading = false;
  bool _boardError = false;

  final _meKey = GlobalKey();

  bool get _finished => _tiles.isNotEmpty && _cleared.length == _tiles.length;

  String get _challengeLink =>
      '${Constants.baseUrl}/s/${widget.shareKey ?? widget.setId}?play=match';

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    // Left mid-game: still counts once a few pairs were matched,
    // like Flashcards does.
    final pairs = _cleared.length ~/ 2;
    final minPairs = math.min(3, _tiles.length ~/ 2);
    if (!_logged && pairs >= minPairs && pairs > 0) {
      _logStudy(pairs, _clock.elapsed);
    }
    _saveProgress();
    super.dispose();
  }

  /// Card progress (mastered / learning), like Flashcards and Test.
  void _saveProgress() {
    if (_results.isEmpty) return;
    final results = Map.of(_results);
    AppLogger.i('Match progress for ${results.length} cards', _tag);
    if (widget.onResults != null) {
      widget.onResults!(results, _completedOnce);
    } else {
      CardProgressService.save(results);
    }
  }

  /// Saves a study session, so the set shows in "Recent"
  /// (and counts for streaks/achievements).
  void _logStudy(int pairs, Duration took, {bool finished = false}) {
    _logged = true;
    AppLogger.i(
      'Logging Match session: $pairs pairs, ${took.inSeconds}s',
      _tag,
    );
    StudyLogService.log(
      setId: widget.setId,
      cardsStudied: pairs,
      duration: took,
      // Only a finished game counts as "played" (✓ / lock).
      mode: finished ? 'match' : null,
    );
  }

  // ----------------------------------------------------------------- game

  void _start() {
    final pick = ([...widget.cards]..shuffle()).take(_pairs);
    _tiles = [
      for (final c in pick) ...[
        PairTile(c.id, c.term, true),
        PairTile(c.id, c.definition, false),
      ],
    ]..shuffle();
    _cleared.clear();
    _flash.clear();
    _selected = null;
    _wrong = {};
    _newBest = false;
    _logged = false;
    _missed.clear();
    _clock
      ..reset()
      ..start();
    _run = _startRun({'mode': 'match'});
    _ticker?.cancel();
    _ticker = Timer.periodic(
      const Duration(milliseconds: 100),
      (_) => mounted ? setState(() {}) : null,
    );
    setState(() {});
  }

  void _tap(int k) {
    if (_cleared.contains(k) || _flash.contains(k) || _wrong.isNotEmpty) {
      return;
    }
    final sel = _selected;
    if (sel == null) {
      HapticFeedback.selectionClick();
      setState(() => _selected = k);
      return;
    }
    if (sel == k) {
      setState(() => _selected = null);
      return;
    }
    final a = _tiles[sel], b = _tiles[k];
    if (PairTile.isPair(_tiles, sel, k)) {
      HapticFeedback.lightImpact();
      setState(() {
        _flash.addAll([sel, k]);
        _selected = null;
      });
      Future.delayed(const Duration(milliseconds: 280), () {
        if (!mounted) return;
        setState(() {
          // Only this pair: the next one may already be glowing.
          _cleared.addAll([sel, k]);
          _flash.removeAll([sel, k]);
        });
        _results[a.cardId] = !_missed.contains(a.cardId);
        if (_finished) _finish();
      });
    } else {
      HapticFeedback.heavyImpact();
      _missed.addAll([a.cardId, b.cardId]);
      setState(() {
        _wrong = {sel, k};
        _wrongTick++;
        _selected = null;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrong = {});
      });
    }
  }

  void _finish() {
    _clock.stop();
    _ticker?.cancel();
    _lastMs = _clock.elapsedMilliseconds;
    AppLogger.i('Match done on set ${widget.setId} in ${_lastMs}ms', _tag);
    setState(() {});

    _completedOnce = true;
    _logStudy(
      _tiles.length ~/ 2,
      Duration(milliseconds: _lastMs),
      finished: true,
    );

    _submitScore();
    WidgetsBinding.instance.addPostFrameCallback((_) => _showChallengeDialog());
  }


  // ------------------------------------------------------------ game run

  /// The server's "run" for the game being played. Asked for the moment the
  /// clock starts, so the server can check the score against its own clock.
  /// Null when it couldn't be started (no internet): the score isn't saved.
  Future<String?>? _run;

  Future<String?> _startRun(Map<String, dynamic> body) async {
    try {
      final res = await ApiService().post(
        'study-sets/${widget.setId}/game-runs',
        body,
        requireAuth: true,
        timeout: const Duration(seconds: 15),
      );
      return res is Map ? res['run']?.toString() : null;
    } catch (e) {
      AppLogger.w('Game run not started for set ${widget.setId}: $e', _tag);
      return null;
    }
  }

  // ----------------------------------------------------------- leaderboard

  Future<void> _submitScore() async {
    // Slow internet: "Play again" can be done before this answer comes. By
    // then it's about an older game.
    final run = _run, ms = _lastMs;
    bool current() => mounted && identical(run, _run);
    setState(() {
      _boardLoading = true;
      _boardError = false;
    });
    try {
      final res = await ApiService().post(
        'study-sets/${widget.setId}/match-scores',
        {'time_ms': ms, 'run': await run},
        requireAuth: true,
      );
      if (current()) _applyBoard(Map<String, dynamic>.from(res));
    } catch (e) {
      AppLogger.e('Score submit failed for set ${widget.setId}: $e', tag: _tag);
      if (current()) setState(() => _boardError = true);
    } finally {
      if (current()) setState(() => _boardLoading = false);
    }
  }

  void _applyBoard(Map<String, dynamic> data) {
    if (!mounted) return;
    final scores = (data['scores'] as List? ?? [])
        .map((e) => _Score.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    setState(() {
      _scores = scores;
      _myRank = data['my_rank'] as int?;
      _bestMs = data['my_best_ms'] as int?;
      _newBest = data['new_best'] == true;
      _players = data['total'] as int? ?? scores.length;
    });
    _logBoard(scores);
    // Bring your row into view.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _meKey.currentContext;
      if (ctx == null) return;
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.5,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  /// Writes the leaderboard exactly as it's drawn on screen (rank, name,
  /// time, you) plus checks for numbering problems, so a log shows what
  /// the phone shows. Filter Logcat by "MatchBoard".
  void _logBoard(List<_Score> scores) {
    const tag = 'MatchBoard';
    final me = scores.where((s) => s.isMe).toList();

    AppLogger.i(
      'Set ${widget.setId}: ${scores.length} rows | header "#${_myRank ?? '—'}" '
      '"of $_players players" | this run ${_fmt(_lastMs)} ($_lastMs ms) | '
      'best ${_bestMs == null ? '—' : '${_fmt(_bestMs!)} ($_bestMs ms)'} | '
      'new best $_newBest',
      tag,
    );

    // Every row as drawn: "⋯" where ranks jump (your row below the top).
    final lines = <String>[];
    for (final (i, s) in scores.indexed) {
      if (i > 0 && s.rank > scores[i - 1].rank + 1) lines.add('   ⋯');
      lines.add(
        '${s.rank.toString().padLeft(4)}  ${s.isMe ? 'You' : s.user.name}'
        '  ${_fmt(s.timeMs)} (${s.timeMs} ms)'
        '${s.isMe ? '  <- YOU (user ${s.user.id})' : ''}',
      );
    }
    AppLogger.i('Rows on screen:\n${lines.join('\n')}', tag);

    // Numbering checks.
    final problems = <String>[];
    for (var i = 1; i < scores.length; i++) {
      final a = scores[i - 1], b = scores[i];
      if (b.rank == a.rank) {
        problems.add('duplicate rank ${b.rank} (rows ${i - 1} and $i)');
      } else if (b.rank < a.rank) {
        problems.add('rank goes down: ${a.rank} -> ${b.rank} (row $i)');
      }
      if (b.timeMs < a.timeMs) {
        problems.add(
          'faster time below slower: #${a.rank} ${a.timeMs}ms, #${b.rank} ${b.timeMs}ms',
        );
      }
    }
    if (scores.isNotEmpty && scores.first.rank != 1) {
      problems.add('first row is #${scores.first.rank}, not #1');
    }
    if (me.length > 1) problems.add('you appear ${me.length} times');
    if (me.isEmpty && _myRank != null) {
      problems.add('header says #$_myRank but your row is missing');
    }
    if (me.isNotEmpty && me.first.rank != _myRank) {
      problems.add('your row is #${me.first.rank}, header says #$_myRank');
    }
    if (me.isNotEmpty && _bestMs != null && me.first.timeMs != _bestMs) {
      problems.add(
        'your row time ${me.first.timeMs}ms != your best $_bestMs ms',
      );
    }
    if (_players < scores.length) {
      problems.add('"$_players players" is fewer than the rows shown');
    }
    if (scores.any((s) => s.rank > 99)) {
      problems.add('a rank has 3+ digits (rank column is narrow)');
    }

    if (problems.isEmpty) {
      AppLogger.i('Numbering OK', tag);
    } else {
      AppLogger.w('Numbering problems:\n- ${problems.join('\n- ')}', tag);
    }
  }

  // ------------------------------------------------------------- challenge

  Future<void> _challenge() async {
    final text = [
      '⚡ I matched "${widget.title}" in ${_fmt(_lastMs)} on ${Constants.appNameStill}.',
      'Can you beat my time?',
      _challengeLink,
    ].join('\n');

    AppLogger.i('Challenge shared for set ${widget.setId}', _tag);
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: 'Beat my Match time on ${Constants.appNameStill}'),
      );
    } catch (e) {
      AppLogger.e('Challenge share failed: $e', tag: _tag);
      await Clipboard.setData(ClipboardData(text: _challengeLink));
      if (!mounted) return;
      AppToast.success(context, tr('Challenge link copied'));
    }
  }

  void _showChallengeDialog() {
    if (!mounted) return;
    final p = context.read<UserProvider>();
    final me = UserSummary(
      id: 0,
      name: p.name.isEmpty ? tr('You') : p.name,
      photo: p.photo.isEmpty ? null : p.photo,
    );

    showDialog(
      context: context,
      builder: (ctx) => _ChallengeDialog(
        me: me,
        time: _fmt(_lastMs),
        onChallenge: () {
          Navigator.pop(ctx);
          _challenge();
        },
        onSkip: () => Navigator.pop(ctx),
      ),
    );
  }

  static String _fmt(int ms) => '${(ms / 1000).toStringAsFixed(1)}s';

  // -------------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;

    return PopScope(
      // Mid-game back asks before leaving.
      canPop: !(_cleared.isNotEmpty && !_finished),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmQuitGame(context);
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
      // Banner on the results only, never while playing.
      bottomNavigationBar: _finished ? const BannerAdBox() : null,
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: OneTimeHint(
          id: 'game_match',
          message:
              tr('Tap a term, then tap its matching definition. Clear the board as fast as you can!'),
          child: AutoText(
            tr('Match'),
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        trailing: [
          if (!_finished)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _Pill(
                icon: Icons.timer_outlined,
                text: _fmt(_clock.elapsedMilliseconds),
                color: theme.colorScheme.primary,
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: _finished ? CelebrateOnShow(child: _result(theme)) : _board(theme),
      ),
    ));
  }

  Widget _board(ThemeData theme) {
    final scheme = theme.colorScheme;
    final pairs = _tiles.length ~/ 2;
    final done = _cleared.length ~/ 2;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 6),
          child: Row(
            children: [
              // Big font sizes: leaves room for the bar.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - 120),
                child: AutoText(
                  trf('{0} / {1} matched', [done, pairs]),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: pairs == 0 ? 0 : done / pairs),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      color: masteredGreen,
                      backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              tr('Tap a term, then its definition'),
              style: TextStyle(
                color: subtextOf(theme),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 0.82,
            ),
            itemCount: _tiles.length,
            itemBuilder: (_, k) => _MatchTile(
              tile: _tiles[k],
              cleared: _cleared.contains(k),
              matched: _flash.contains(k),
              selected: _selected == k,
              wrong: _wrong.contains(k),
              shakeKey: _wrongTick,
              onTap: () => _tap(k),
            ),
          ),
        ),
      ],
    );
  }

  Widget _result(ThemeData theme) {
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);

    return Column(
      children: [
        Expanded(
          child: CustomScrollView(
            slivers: [
              // ---- Your result ----
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Column(
                    children: [
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.4, end: 1),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.elasticOut,
                        builder: (_, v, child) =>
                            Transform.scale(scale: v, child: child),
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: starGold.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.emoji_events_rounded,
                            size: 54,
                            color: starGold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _newBest ? tr('New best time! 🔥') : tr('All matched!'),
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatBox(
                              icon: Icons.timer_outlined,
                              color: scheme.primary,
                              value: _fmt(_lastMs),
                              label: tr('Your time'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatBox(
                              icon: Icons.leaderboard_rounded,
                              color: starGold,
                              value: _myRank == null ? '—' : '#$_myRank',
                              label: _players > 0
                                  ? trf('of {0} players', [_players])
                                  : tr('Your rank'),
                            ),
                          ),
                        ],
                      ),
                      if (_bestMs != null && _bestMs != _lastMs) ...[
                        const SizedBox(height: 10),
                        Text(
                          trf('Your best: {0}', [_fmt(_bestMs!)]),
                          style: TextStyle(
                            color: subtext,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              tr('Leaderboard'),
                              style: TextStyle(
                                color: scheme.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_boardLoading)
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),

              // ---- Everyone who played ----
              if (_boardError)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          tr("Couldn't load the leaderboard"),
                          style: TextStyle(color: subtext),
                        ),
                        TextButton(
                          onPressed: _submitScore,
                          child: Text(tr('Try again')),
                        ),
                      ],
                    ),
                  ),
                )
              else
                // Not lazy (max ~50 rows), so your row always exists
                // and can be scrolled to.
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Column(
                      children: [
                        for (final (i, s) in _scores.indexed) ...[
                          if (i > 0)
                            // "⋯" when your row is far below the top list.
                            s.rank > _scores[i - 1].rank + 1
                                ? Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                    ),
                                    child: Icon(
                                      Icons.more_horiz_rounded,
                                      size: 20,
                                      color: subtext,
                                    ),
                                  )
                                : Divider(
                                    height: 1,
                                    thickness: 1,
                                    indent: 52,
                                    color: borderOf(theme),
                                  ),
                          _ScoreRow(
                            key: s.isMe ? _meKey : null,
                            score: s,
                            time: _fmt(s.timeMs),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        _BottomButtons(onChallenge: _challenge, onPlayAgain: _start),
      ],
    );
  }
}

// =====================================================================
// End-of-game dialog: your photo + time, challenge a friend
// =====================================================================
class _ChallengeDialog extends StatelessWidget {
  final UserSummary me;
  final String time;
  final VoidCallback onChallenge;
  final VoidCallback onSkip;

  const _ChallengeDialog({
    required this.me,
    required this.time,
    required this.onChallenge,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Dialog(
      backgroundColor: cardColorOf(theme),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 28, 22, 18),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Your photo with the time badge on it
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: starGold, width: 3),
                    ),
                    child: UserAvatar(user: me, radius: 46),
                  ),
                  Positioned(
                    bottom: -14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.timer_outlined,
                            size: 15,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            time,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              Text(
                trf('Nice one, {0}!', [me.name.split(' ').first]),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 21,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                trf('You matched everything in {0}.\nChallenge a friend to beat your time!', [time]),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: subtextOf(theme),
                  height: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: onChallenge,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(Icons.bolt_rounded),
                  label: AutoText(
                    tr('Challenge a friend'),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: onSkip,
                child: Text(
                  tr('Not now'),
                  style: TextStyle(
                    color: subtextOf(theme),
                    fontWeight: FontWeight.w700,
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

// =====================================================================
// Leaderboard row: rank, avatar, name, time. Yours is softly tinted.
// =====================================================================
class _ScoreRow extends StatelessWidget {
  final _Score score;
  final String time;

  const _ScoreRow({super.key, required this.score, required this.time});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final me = score.isMe;

    final rankColor = switch (score.rank) {
      1 => starGold,
      2 => _silver,
      3 => _bronze,
      _ => subtextOf(theme),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: me ? scheme.primary.withValues(alpha: 0.08) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            // 3+ digit ranks shrink to fit instead of wrapping.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
              '${score.rank}',
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: rankColor,
                fontWeight: FontWeight.w800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            ),
          ),
          const SizedBox(width: 12),
          UserAvatar(user: score.user, radius: 15),
          const SizedBox(width: 12),
          Expanded(
            child: NameWithTick(
              me ? tr('You') : score.user.name,
              isPremium: score.user.isPremium,
              style: TextStyle(
                color: me ? AppTheme.accentText(context) : scheme.onSurface,
                fontWeight: me ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          Text(
            time,
            style: TextStyle(
              color: me ? AppTheme.accentText(context) : subtextOf(theme),
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// One Match tile with enhanced UI badges and feedback animations.
class _MatchTile extends StatelessWidget {
  final PairTile tile;
  final bool cleared, matched, selected, wrong;
  final int shakeKey;
  final VoidCallback onTap;

  const _MatchTile({
    required this.tile,
    required this.cleared,
    required this.matched,
    required this.selected,
    required this.wrong,
    required this.shakeKey,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final activeColor = matched
        ? masteredGreen
        : wrong
        ? _wrongRed
        : selected
        ? scheme.primary
        : null;

    final baseCardColor = cardColorOf(theme);

    final BoxDecoration decoration = BoxDecoration(
      color: activeColor != null
          ? activeColor.withValues(alpha: 0.12)
          : baseCardColor,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: activeColor ?? borderOf(theme),
        width: selected || matched || wrong ? 2.2 : 1.2,
      ),
      boxShadow: selected || matched
          ? [
              BoxShadow(
                color: (activeColor ?? scheme.primary).withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ]
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
    );

    final body = Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: cleared ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: decoration,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color:
                        (activeColor ??
                                (tile.isTerm
                                    ? scheme.primary
                                    : subtextOf(theme)))
                            .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    tile.isTerm ? tr('TERM') : tr('DEF'),
                    style: TextStyle(
                      color:
                          activeColor ??
                          (tile.isTerm ? AppTheme.accentText(context) : subtextOf(theme)),
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: FitWords(
                    tile.text,
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    style: TextStyle(
                      color: activeColor ?? scheme.onSurface,
                      fontSize: tile.isTerm ? 14.5 : 13,
                      fontWeight: tile.isTerm
                          ? FontWeight.w800
                          : FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    return AnimatedScale(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      scale: cleared
          ? 0.4
          : selected || matched
          ? 1.04
          : 1,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: cleared ? 0 : 1,
        child: wrong
            ? TweenAnimationBuilder<double>(
                key: ValueKey(shakeKey),
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 400),
                builder: (_, v, child) => Transform.translate(
                  offset: Offset(math.sin(v * math.pi * 5) * 8 * (1 - v), 0),
                  child: child,
                ),
                child: body,
              )
            : body,
      ),
    );
  }
}

// =====================================================================
// Shared helper widgets
// =====================================================================

class _BottomButtons extends StatelessWidget {
  final VoidCallback onChallenge;
  final VoidCallback onPlayAgain;

  const _BottomButtons({required this.onChallenge, required this.onPlayAgain});

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 54,
              child: OutlinedButton.icon(
                onPressed: onChallenge,
                style: OutlinedButton.styleFrom(shape: shape),
                icon: const Icon(Icons.bolt_rounded),
                label: AutoText(
                  tr('Challenge'),
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: onPlayAgain,
                style: FilledButton.styleFrom(shape: shape),
                icon: const Icon(Icons.replay_rounded),
                label: AutoText(
                  tr('Play again'),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Pill({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppTheme.readable(Theme.of(context), color)),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: AppTheme.readable(Theme.of(context), color),
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ),
  );
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;

  const _StatBox({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                AutoText(
                  label,
                  style: TextStyle(
                    color: subtextOf(theme),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
