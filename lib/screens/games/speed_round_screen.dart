import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/study_set.dart';
import '../../widgets/ad_widgets.dart';

const _indigo = Color(0xFF4255FF);
const _purple = Color(0xFF7B61FF);
const _green = Color(0xFF18AE79);
const _red = Color(0xFFFF4D67);
const _gold = Color(0xFFFFB300);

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

  /// {cardId: answeredRight}, sent when you leave.
  final void Function(Map<int, bool> results, bool finished)? onResults;

  const SpeedRoundScreen({
    super.key,
    required this.setId,
    required this.title,
    required this.cards,
    this.onResults,
  });

  @override
  State<SpeedRoundScreen> createState() => _SpeedRoundScreenState();
}

enum _Phase { ready, playing, done }

class _SpeedRoundScreenState extends State<SpeedRoundScreen> {
  /// Round lengths the player can pick, in seconds.
  static const _durations = [30, 60, 90, 120];
  static const _penaltySeconds = 2;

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

  /// Every answer across rounds (latest wins), reported on leave.
  final Map<int, bool> _results = {};

  /// The clock ran out at least once (backing out early doesn't count).
  bool _completedOnce = false;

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
    if (_results.isNotEmpty) {
      widget.onResults?.call(Map.of(_results), _completedOnce);
    }
    super.dispose();
  }

  static String _label(int s) => s < 60
      ? '${s}s'
      : s % 60 == 0
      ? '${s ~/ 60} min'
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

    // 3 wrong terms with different text.
    final wrong =
        _pool
            .where((c) => c.id != card.id && c.term.trim() != card.term.trim())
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
    });
  }

  // ------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _phase != _Phase.playing,
      onPopInvokedWithResult: (didPop, _) {
        // Back during a round: end it instead of leaving.
        if (!didPop) _finish(early: true);
      },
      child: Scaffold(
        // Banner on the results only, never while playing.
        bottomNavigationBar: _phase == _Phase.done ? const BannerAdBox() : null,
        appBar: AppBar(
          title: Text(
            widget.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: switch (_phase) {
              _Phase.ready => _options(context),
              _Phase.playing => _playing(context),
              _Phase.done => _summary(context),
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
                  'Speed Round',
                  style: TextStyle(
                    color: text,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pick the right term for each definition.\n'
                  'Get 3 in a row for a combo. Wrong answers cost '
                  '$_penaltySeconds seconds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: sub, fontSize: 14.5, height: 1.4),
                ),
                const SizedBox(height: 30),

                // Timer picker
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Round length',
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
                        ? 'No best yet for ${_label(_seconds)}'
                        : 'Best for ${_label(_seconds)}: $best',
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
            child: Text(
              'Start · ${_label(_seconds)}',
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
            onTap: () => _pick(i),
          ),
          if (i < _q.options.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }

  // ---------- Summary ----------
  Widget _summary(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);
    final answered = _correct + _wrong;
    final accuracy = answered == 0 ? 0 : (_correct * 100 / answered).round();

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          _newBest ? Icons.emoji_events_rounded : Icons.bolt_rounded,
          color: _newBest ? _gold : _indigo,
          size: 64,
        ),
        const SizedBox(height: 12),
        Text(
          _newBest ? 'New best score! 🎉' : "Time's up!",
          style: TextStyle(
            color: text,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '${_label(_seconds)} round',
          style: TextStyle(color: sub, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: _score.toDouble()),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutCubic,
          builder: (_, v, _) => Text(
            '${v.round()}',
            style: TextStyle(
              color: text,
              fontSize: 56,
              fontWeight: FontWeight.w900,
              height: 1,
            ),
          ),
        ),
        Text('points', style: TextStyle(color: sub, fontSize: 14)),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _StatBox(
                label: 'Correct',
                value: '$_correct',
                color: _green,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatBox(
                label: 'Accuracy',
                value: '$accuracy%',
                color: _indigo,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _StatBox(
                label: 'Best combo',
                value: '$_bestStreak',
                color: _gold,
              ),
            ),
          ],
        ),
        if (!_newBest && _bestScore != null) ...[
          const SizedBox(height: 14),
          Text(
            'Your best for ${_label(_seconds)}: $_bestScore',
            style: TextStyle(color: sub, fontWeight: FontWeight.w700),
          ),
        ],
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: _start,
            style: FilledButton.styleFrom(
              backgroundColor: _indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Play again',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        TextButton(
          // Back to the options to pick another length.
          onPressed: () => setState(() => _phase = _Phase.ready),
          child: const Text(
            'Change time',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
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
        height: 64,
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
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : theme.colorScheme.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w900,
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

  const _OptionButton({
    required this.text,
    required this.state,
    required this.onTap,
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        constraints: const BoxConstraints(minHeight: 54),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: edge, width: 2),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final sub = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: sub, fontSize: 12.5)),
        ],
      ),
    );
  }
}
