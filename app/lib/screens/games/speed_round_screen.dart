import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../Utils/app_logger.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/constants.dart';
import '../../dialogs/quit_game_dialog.dart';
import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../models/user_summary.dart';
import '../../services/api_service.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/celebrate.dart';
import '../../widgets/dashed_border.dart';
import '../../widgets/one_time_hint.dart';
import '../../widgets/post_card.dart';
import '../../widgets/study_set_widgets.dart';
import '../../Utils/app_theme.dart';

const _indigo = Color(0xFF4255FF);
const _purple = Color(0xFF7B61FF);
const _green = Color(0xFF18AE79);
const _red = Color(0xFFFF4D67);
const _gold = Color(0xFFFFB300);
const _silver = Color(0xFF9AA3B5);
const _bronze = Color(0xFFCD7F32);

/// One leaderboard row.
class _Entry {
  final int rank;
  final int score;
  final bool isMe;
  final UserSummary user;

  const _Entry({
    required this.rank,
    required this.score,
    required this.isMe,
    required this.user,
  });

  factory _Entry.fromJson(Map<String, dynamic> j) => _Entry(
    rank: (j['rank'] as num).toInt(),
    score: (j['score'] as num).toInt(),
    isMe: j['is_me'] == true,
    user: UserSummary.fromJson(Map<String, dynamic>.from(j['user'])),
  );
}

/// One question: a definition and 4 terms to pick from.
class _Question {
  final Flashcard card;
  final List<String> options;
  final int answer;

  const _Question(this.card, this.options, this.answer);
}

class SpeedRoundScreen extends StatefulWidget {
  final int setId;
  final String title;
  final List<Flashcard> cards;

  /// What goes after /s/ in the challenge link (share code, or the id).
  final String? shareKey;

  /// {cardId: answeredRight}, sent when you leave.
  final void Function(Map<int, bool> results, bool finished)? onResults;

  const SpeedRoundScreen({
    super.key,
    required this.setId,
    required this.title,
    required this.cards,
    this.shareKey,
    this.onResults,
  });

  @override
  State<SpeedRoundScreen> createState() => _SpeedRoundScreenState();
}

enum _Phase { ready, playing, done }

class _SpeedRoundScreenState extends State<SpeedRoundScreen> {
  static const _tag = 'SpeedRound';

  /// Round lengths the player can pick, in seconds.
  static const _durations = [30, 60, 90, 120];
  static const _penaltySeconds = 2;

  /// The question and its 4 answers need this much room.
  static const _minPlayHeight = 460.0;

  /// Best score per set and round length ("12-60"), for this app session.
  static final Map<String, int> _best = {};

  /// Last length picked, remembered for the session.
  static int _lastSeconds = 60;

  final _rng = Random();
  _Phase _phase = _Phase.ready;
  int _seconds = _lastSeconds;

  late _Question _q;
  int? _picked; // option tapped (feedback colour)
  int _score = 0;
  int _correct = 0;
  int _wrong = 0;
  int _streak = 0;
  int _bestStreak = 0;
  bool _newBest = false;

  double _timeLeft = 0;
  Timer? _ticker;

  /// Results buttons stay off for a moment after the round ends, so the
  /// fast taps from the game don't hit "Play again" by mistake.
  static const _resultLock = Duration(milliseconds: 1500);
  bool _resultLocked = false;
  Timer? _lockTimer;

  /// Every answer across rounds (latest wins), reported on leave.
  final Map<int, bool> _results = {};

  /// The clock ran out at least once (backing out early doesn't count).
  bool _completedOnce = false;

  // ---- Leaderboard (this set + this round length) ----
  List<_Entry> _board = [];
  int? _myRank;
  int _players = 0;
  bool _boardLoading = false;
  bool _boardError = false;
  final _meKey = GlobalKey();

  int get _multiplier => min(1 + _streak ~/ 3, 4);

  String get _bestKey => '${widget.setId}-$_seconds';

  int? get _bestScore => _best[_bestKey];

  /// Cards usable as questions (need a term and a definition).
  late final List<Flashcard> _pool = widget.cards
      .where((c) => c.term.trim().isNotEmpty && c.definition.trim().isNotEmpty)
      .toList();

  @override
  void dispose() {
    _ticker?.cancel();
    _lockTimer?.cancel();
    if (_results.isNotEmpty) {
      widget.onResults?.call(Map.of(_results), _completedOnce);
    }
    super.dispose();
  }

  static String _label(int s) => s < 60
      ? '${s}s'
      : s % 60 == 0
      ? trf('{0} min', [s ~/ 60])
      : '${s}s';

  // ------------------------------------------------------------ game

  void _start() {
    HapticFeedback.mediumImpact();
    _lastSeconds = _seconds;
    setState(() {
      _phase = _Phase.playing;
      _score = _correct = _wrong = _streak = _bestStreak = 0;
      _newBest = false;
      _picked = null;
      _timeLeft = _seconds.toDouble();
      _q = _nextQuestion(null);
    });
    _run = _startRun({'mode': 'speed', 'seconds': _seconds});

    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() => _timeLeft -= 0.1);
      if (_timeLeft <= 0) _finish();
    });
  }

  _Question _nextQuestion(Flashcard? last) {
    // A different card than the last one, when possible.
    final choices = _pool.length > 1
        ? _pool.where((c) => c.id != last?.id).toList()
        : _pool;
    final card = choices[_rng.nextInt(choices.length)];

    // 3 wrong terms with different text. Not the terms of cards with the
    // same definition: those would be right too.
    final wrong =
        _pool
            .where(
              (c) =>
                  c.id != card.id &&
                  c.term.trim() != card.term.trim() &&
                  c.definition.trim() != card.definition.trim(),
            )
            .map((c) => c.term.trim())
            .toSet()
            .toList()
          ..shuffle(_rng);

    final options = [card.term.trim(), ...wrong.take(3)]..shuffle(_rng);
    return _Question(card, options, options.indexOf(card.term.trim()));
  }

  Future<void> _pick(int i) async {
    if (_phase != _Phase.playing || _picked != null) return;
    final right = i == _q.answer;
    _results[_q.card.id] = right;

    setState(() {
      _picked = i;
      if (right) {
        _correct++;
        _streak++;
        _bestStreak = max(_bestStreak, _streak);
        _score += 10 * _multiplier;
        HapticFeedback.lightImpact();
      } else {
        _wrong++;
        _streak = 0;
        _timeLeft = max(0, _timeLeft - _penaltySeconds);
        HapticFeedback.heavyImpact();
      }
    });

    await Future.delayed(Duration(milliseconds: right ? 250 : 500));
    if (!mounted || _phase != _Phase.playing) return;
    setState(() {
      _picked = null;
      _q = _nextQuestion(_q.card);
    });
  }

  /// [early]: ended with Back before the clock ran out.
  void _finish({bool early = false}) {
    if (_phase != _Phase.playing) return;
    if (!early) _completedOnce = true;
    _ticker?.cancel();
    final best = _bestScore;
    _newBest = _score > 0 && (best == null || _score > best);
    if (_newBest) _best[_bestKey] = _score;
    HapticFeedback.mediumImpact();
    setState(() {
      _phase = _Phase.done;
      _timeLeft = 0;
      _board = [];
      _myRank = null;
      _resultLocked = true;
    });
    _lockTimer?.cancel();
    _lockTimer = Timer(_resultLock, () {
      if (mounted) setState(() => _resultLocked = false);
    });

    // A full round with points goes on the board; ending early only
    // shows it.
    if (!early && _score > 0) {
      _submitScore();
    } else {
      _loadBoard();
    }
  }

  // ------------------------------------------------------------ challenge

  /// Opens the set straight into Speed Round for whoever taps it.
  String get _challengeLink =>
      '${Constants.baseUrl}/s/${widget.shareKey ?? widget.setId}?play=speed';

  Future<void> _challenge() async {
    final text = [
      '⚡ I scored $_score points in a ${_label(_seconds)} Speed Round on "${widget.title}" on ${Constants.appNameStill}.',
      _myRank == null ? 'Can you beat me?' : "I'm #$_myRank. Can you beat me?",
      _challengeLink,
    ].join('\n');

    AppLogger.i('Speed Round challenge shared for set ${widget.setId}', _tag);
    try {
      await SharePlus.instance.share(
        ShareParams(text: text, subject: 'Beat my Speed Round score on ${Constants.appNameStill}'),
      );
    } catch (e) {
      AppLogger.e('Challenge share failed: $e', tag: _tag);
      await Clipboard.setData(ClipboardData(text: _challengeLink));
      if (!mounted) return;
      AppToast.success(context, tr('Challenge link copied'));
    }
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

  // ------------------------------------------------------------ leaderboard

  String get _boardPath => 'study-sets/${widget.setId}/speed-round-scores';

  Future<void> _submitScore() => _boardRequest(
    () async => ApiService().post(_boardPath, {
      'seconds': _seconds,
      'score': _score,
      'correct': _correct,
      'wrong': _wrong,
      'best_streak': _bestStreak,
      'run': await (_run ?? Future.value(null)),
    }, requireAuth: true),
    'submit',
  );

  Future<void> _loadBoard() => _boardRequest(
    () => ApiService().get(
      '$_boardPath?seconds=$_seconds',
      requireAuth: true,
      forceRefresh: true,
    ),
    'load',
  );

  Future<void> _boardRequest(Future<dynamic> Function() call, String what) async {
    // Slow internet: "Play again" can be done before this answer comes. By
    // then it's about an older round.
    final run = _run;
    bool current() => mounted && identical(run, _run);
    setState(() {
      _boardLoading = true;
      _boardError = false;
    });
    try {
      final res = await call();
      if (current()) _applyBoard(Map<String, dynamic>.from(res as Map));
    } catch (e) {
      AppLogger.e('Leaderboard $what failed for set ${widget.setId}: $e', tag: _tag);
      if (current()) setState(() => _boardError = true);
    } finally {
      if (current()) setState(() => _boardLoading = false);
    }
  }

  void _applyBoard(Map<String, dynamic> data) {
    if (!mounted || _phase != _Phase.done) return;
    final rows = (data['scores'] as List? ?? [])
        .map((e) => _Entry.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    final myBest = (data['my_best'] as num?)?.toInt();

    setState(() {
      _board = rows;
      _myRank = (data['my_rank'] as num?)?.toInt();
      _players = (data['total'] as num?)?.toInt() ?? rows.length;
      // The server knows your real best (across app restarts).
      if (myBest != null) _best[_bestKey] = myBest;
      // Server decides (it knows your best from earlier sessions too).
      _newBest = data['new_best'] == true;
    });

    AppLogger.i(
      'Set ${widget.setId}, ${_label(_seconds)}: ${rows.length} rows, '
      'you #${_myRank ?? '—'} of $_players, score $_score, best $myBest, '
      'new best ${data['new_best']}',
      'SpeedBoard',
    );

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

  // ------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase != _Phase.playing,
      onPopInvokedWithResult: (didPop, _) async {
        // Back during a round asks first, like the other games.
        if (didPop) return;
        final leave = await confirmQuitGame(context);
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        // Banner on the results only, never while playing.
        bottomNavigationBar: _phase == _Phase.done ? const BannerAdBox() : null,
        appBar: AppBar(
          title: OneTimeHint(
            id: 'game_speed',
            message:
                tr('Answer as many as you can before time runs out. Quick answers build combos!'),
            child: AutoText(
              widget.title,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: switch (_phase) {
              _Phase.ready => _options(context),
              // A low window (two apps on one screen): it scrolls.
              _Phase.playing => LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  physics: box.maxHeight < _minPlayHeight ? null : const NeverScrollableScrollPhysics(),
                  child: SizedBox(
                    height: max(box.maxHeight, _minPlayHeight),
                    child: _playing(context),
                  ),
                ),
              ),
              _Phase.done => CelebrateOnShow(
                enabled: _score > 0,
                child: _summary(context),
              ),
            },
          ),
        ),
      ),
    );
  }

  // ---------- Options (before start) ----------
  Widget _options(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);
    final best = _bestScore;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 100,
                  height: 100,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [_indigo, _purple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.bolt_rounded,
                    color: Colors.white,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  tr('Speed Round'),
                  style: TextStyle(
                    color: text,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  trf('Pick the right term for each definition.\nGet 3 in a row for a combo. Wrong answers cost {0} seconds.', [_penaltySeconds]),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: sub, fontSize: 14.5, height: 1.4),
                ),
                const SizedBox(height: 30),

                // Timer picker
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    tr('Round length'),
                    style: TextStyle(
                      color: text,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var i = 0; i < _durations.length; i++) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _DurationChip(
                          label: _label(_durations[i]),
                          selected: _durations[i] == _seconds,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _seconds = _durations[i]);
                          },
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 20),

                // Best for the picked length
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _Pill(
                    key: ValueKey(_bestKey),
                    icon: Icons.emoji_events_rounded,
                    text: best == null
                        ? trf('No best yet for {0}', [_label(_seconds)])
                        : trf('Best for {0}: {1}', [_label(_seconds), best]),
                    color: _gold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: _start,
            style: FilledButton.styleFrom(
              backgroundColor: _indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: AutoText(
              trf('Start · {0}', [_label(_seconds)]),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Playing ----------
  Widget _playing(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);
    final card = theme.cardTheme.color ?? theme.colorScheme.surface;
    final border = theme.dividerTheme.color ?? theme.colorScheme.outlineVariant;
    final lowTime = _timeLeft <= 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Score + combo + time
        Row(
          children: [
            Text(
              '$_score',
              style: TextStyle(
                color: text,
                fontSize: 30,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(width: 10),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
              child: _multiplier > 1
                  ? _Pill(
                      key: ValueKey(_multiplier),
                      icon: Icons.local_fire_department_rounded,
                      text: '×$_multiplier',
                      color: _gold,
                    )
                  : const SizedBox.shrink(),
            ),
            const Spacer(),
            Icon(Icons.timer_rounded, color: lowTime ? _red : sub, size: 20),
            const SizedBox(width: 4),
            Text(
              '${_timeLeft.ceil()}s',
              style: TextStyle(
                color: lowTime ? _red : text,
                fontSize: 18,
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Time bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: (_timeLeft / _seconds).clamp(0, 1),
            minHeight: 8,
            color: lowTime ? _red : _indigo,
            backgroundColor: text.withValues(alpha: 0.08),
          ),
        ),
        const SizedBox(height: 18),

        // Definition
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border, width: 2),
            ),
            child: LayoutBuilder(
              builder: (_, box) => SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 40),
                  child: Center(
                    child: Text(
                      _q.card.definition,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: text,
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Options
        for (var i = 0; i < _q.options.length; i++) ...[
          _OptionButton(
            text: _q.options[i],
            state: _picked == null
                ? _OptionState.idle
                : i == _q.answer
                ? _OptionState.right
                : i == _picked
                ? _OptionState.wrong
                : _OptionState.dimmed,
            // Right answer after a wrong pick: dashed border.
            revealed: _picked != null && _picked != i && i == _q.answer,
            onTap: () => _pick(i),
          ),
          if (i < _q.options.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  // ---------- Summary ----------
  Widget _summary(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);
    final answered = _correct + _wrong;
    final accuracy = answered == 0 ? 0 : (_correct * 100 / answered).round();

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _ScoreHero(
                score: _score,
                newBest: _newBest,
                roundLabel: trf('{0} round', [_label(_seconds)]),
                rank: _myRank == null
                    ? null
                    : trf('🏆 #{0} of {1} {2}', [
                        _myRank,
                        _players,
                        tr(_players == 1 ? 'player' : 'players'),
                      ]),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _StatBox(
                      icon: Icons.check_circle_rounded,
                      label: tr('Correct'),
                      value: '$_correct',
                      color: _green,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatBox(
                      icon: Icons.track_changes_rounded,
                      label: tr('Accuracy'),
                      value: '$accuracy%',
                      color: _indigo,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _StatBox(
                      icon: Icons.local_fire_department_rounded,
                      label: tr('Best combo'),
                      value: 'x$_bestStreak',
                      color: _gold,
                    ),
                  ),
                ],
              ),
              if (!_newBest && _bestScore != null) ...[
                const SizedBox(height: 12),
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: text.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      trf('Your best for {0}: {1}', [_label(_seconds), _bestScore]),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: sub, fontWeight: FontWeight.w700, fontSize: 13),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
                decoration: BoxDecoration(
                  color: cardColorOf(theme),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderOf(theme), width: 1.5),
                ),
                child: _leaderboard(context),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // Buttons wake up after a short moment (thin bar fills meanwhile),
        // so a late tap from the game can't restart it by accident.
        if (_resultLocked)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: _resultLock,
            builder: (_, v, _) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: v,
                  minHeight: 3,
                  color: _indigo,
                  backgroundColor: _indigo.withValues(alpha: 0.12),
                ),
              ),
            ),
          ),
        AbsorbPointer(
          absorbing: _resultLocked,
          child: AnimatedOpacity(
            opacity: _resultLocked ? 0.45 : 1,
            duration: const Duration(milliseconds: 250),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _resultLocked ? null : _start,
                    icon: const Icon(Icons.replay_rounded),
                    label: AutoText(
                      tr('Play again'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: _indigo,
                      disabledBackgroundColor: _indigo,
                      disabledForegroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    // Challenge a friend with this score (only when you scored).
                    if (_score > 0) ...[
                      Expanded(
                        child: _SecondaryButton(
                          icon: Icons.emoji_events_outlined,
                          label: tr('Challenge a friend'),
                          color: _gold,
                          onPressed: _resultLocked ? null : _challenge,
                        ),
                      ),
                      const SizedBox(width: 10),
                    ],
                    Expanded(
                      child: _SecondaryButton(
                        icon: Icons.timer_outlined,
                        label: tr('Change time'),
                        color: text,
                        // Back to the options to pick another length.
                        onPressed: _resultLocked
                            ? null
                            : () => setState(() => _phase = _Phase.ready),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Best scores for this set and round length; your row is tinted.
  Widget _leaderboard(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final sub = subtextOf(theme);

    Widget message(String msg, {VoidCallback? retry}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Text(msg, textAlign: TextAlign.center, style: TextStyle(color: sub)),
          if (retry != null)
            TextButton(onPressed: retry, child: Text(tr('Try again'))),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            // On two lines when it doesn't fit (Somali, big font size).
            Expanded(
              child: Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    tr('Leaderboard'),
                    style: TextStyle(
                      color: text,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    trf('{0} rounds', [_label(_seconds)]),
                    style: TextStyle(color: sub, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (_boardLoading)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else if (_players > 0)
              Text(
                '$_players ${tr(_players == 1 ? 'player' : 'players')}',
                style: TextStyle(color: sub, fontWeight: FontWeight.w600),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (_boardError && _board.isEmpty)
          message(tr("Couldn't load the leaderboard"), retry: _loadBoard)
        else if (!_boardLoading && _board.isEmpty)
          message(tr('No scores yet. Finish a full round to get on the board!'))
        else
          for (final (i, e) in _board.indexed) ...[
            if (i > 0)
              // "⋯" when your row is far below the top list.
              e.rank > _board[i - 1].rank + 1
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Icon(Icons.more_horiz_rounded, size: 20, color: sub),
                    )
                  : Divider(
                      height: 1,
                      thickness: 1,
                      indent: 56,
                      color: borderOf(theme),
                    ),
            _EntryRow(key: e.isMe ? _meKey : null, entry: e),
          ],
      ],
    );
  }
}

// =====================================================================
// Pieces
// =====================================================================
class _DurationChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _DurationChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = theme.cardTheme.color ?? theme.colorScheme.surface;
    final border = theme.dividerTheme.color ?? theme.colorScheme.outlineVariant;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        height: 44 + MediaQuery.textScalerOf(context).scale(20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? null : card,
          gradient: selected
              ? const LinearGradient(
                  colors: [_indigo, _purple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? Colors.transparent : border,
            width: 2,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: _indigo.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.timer_outlined,
              size: 18,
              color: selected
                  ? Colors.white
                  : theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: AutoText(
                label,
                minScale: 0.6,
                style: TextStyle(
                  color: selected ? Colors.white : theme.colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _OptionState { idle, right, wrong, dimmed }

class _OptionButton extends StatelessWidget {
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  /// Right answer you didn't pick: dashed green border instead of solid.
  final bool revealed;

  const _OptionButton({
    required this.text,
    required this.state,
    required this.onTap,
    this.revealed = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = theme.cardTheme.color ?? theme.colorScheme.surface;
    final border = theme.dividerTheme.color ?? theme.colorScheme.outlineVariant;
    final onSurface = theme.colorScheme.onSurface;

    final (Color bg, Color edge, Color fg) = switch (state) {
      _OptionState.right => (_green.withValues(alpha: 0.12), _green, _green),
      _OptionState.wrong => (_red.withValues(alpha: 0.12), _red, _red),
      _OptionState.dimmed => (card, border, onSurface.withValues(alpha: 0.4)),
      _OptionState.idle => (card, border, onSurface),
    };

    return GestureDetector(
      onTap: onTap,
      child: DashedBorder(
        enabled: revealed,
        color: edge,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: revealed ? Colors.transparent : edge, width: 2),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Pill({
    super.key,
    required this.icon,
    required this.text,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = AppTheme.readable(Theme.of(context), color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: textColor),
            const SizedBox(width: 4),
            Text(
              text,
              style: TextStyle(color: textColor, fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final sub = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: sub, fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

/// Big score card at the top of the results: gradient, counting score,
/// round length, "NEW BEST" badge and your rank.
class _ScoreHero extends StatelessWidget {
  final int score;
  final bool newBest;
  final String roundLabel;
  final String? rank;

  const _ScoreHero({
    required this.score,
    required this.newBest,
    required this.roundLabel,
    this.rank,
  });

  @override
  Widget build(BuildContext context) {
    Widget pill(String text, {Color? bg, Color fg = Colors.white}) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg ?? Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontSize: 12.5, fontWeight: FontWeight.w800),
      ),
    );

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [_indigo, _purple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _indigo.withValues(alpha: 0.35),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Flexible(child: pill('⚡ $roundLabel')),
              const Spacer(),
              if (newBest) pill(tr('NEW BEST'), bg: _gold, fg: const Color(0xFF3A2A00)),
            ],
          ),
          const SizedBox(height: 14),
          Icon(
            newBest ? Icons.emoji_events_rounded : Icons.bolt_rounded,
            color: newBest ? _gold : Colors.white,
            size: 48,
          ),
          const SizedBox(height: 6),
          Text(
            newBest ? tr('New best score! 🎉') : tr("Time's up!"),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: score.toDouble()),
            duration: const Duration(milliseconds: 1100),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '${v.round()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 68,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          Text(
            tr('points'),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (rank != null) ...[
            const SizedBox(height: 14),
            pill(rank!, bg: Colors.white.withValues(alpha: 0.22)),
          ],
        ],
      ),
    );
  }
}

/// Half-width outlined button under "Play again".
class _SecondaryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  const _SecondaryButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 18),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          disabledForegroundColor: color,
          side: BorderSide(color: color.withValues(alpha: 0.5), width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

// Leaderboard row: rank, avatar, name, points. Yours is softly tinted.
class _EntryRow extends StatelessWidget {
  final _Entry entry;

  const _EntryRow({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final me = entry.isMe;

    final rankColor = switch (entry.rank) {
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
                '${entry.rank}',
                maxLines: 1,
                style: TextStyle(
                  color: rankColor,
                  fontWeight: FontWeight.w800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          UserAvatar(user: entry.user, radius: 15),
          const SizedBox(width: 12),
          Expanded(
            child: NameWithTick(
              me ? tr('You') : entry.user.name,
              isPremium: entry.user.isPremium,
              style: TextStyle(
                color: me ? AppTheme.accentText(context) : scheme.onSurface,
                fontWeight: me ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          Text(
            trf('{0} pts', [entry.score]),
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
