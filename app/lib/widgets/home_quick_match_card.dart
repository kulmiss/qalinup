import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/app_logger.dart';
import '../l10n/l10n.dart';
import '../models/study_set.dart';
import '../services/card_progress_service.dart';
import 'auto_text.dart';
import '../Utils/app_theme.dart';

/// "Quick match" on the Discover tab, Quizlet-style.
/// Styled like MiniFlashcardsCard / QuickQuizCard: same shell, minimal
/// header, thin progress bar, same summary layout.

/// Right-answer green and best-time gold (the theme has no such colours).
const _green = Color(0xFF18AE79);
const _gold = Color(0xFFFFB300);

class _MatchColors {
  final Color accent;
  final Color card;
  final Color text, subtext, border;
  final Color wrong;

  const _MatchColors({
    required this.accent,
    required this.card,
    required this.text,
    required this.subtext,
    required this.border,
    required this.wrong,
  });

  static _MatchColors of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _MatchColors(
      accent: scheme.primary,
      card: theme.cardTheme.color ?? scheme.surface,
      text: scheme.onSurface,
      subtext: theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant,
      border: theme.dividerTheme.color ?? scheme.outlineVariant,
      wrong: scheme.error,
    );
  }
}

// =====================================================================
// Data
// =====================================================================
/// One term/definition pair.
class MatchPair {
  final int id;
  final String term;
  final String definition;

  const MatchPair(this.id, this.term, this.definition);
}

/// A match game: a few pairs from one set.
class MatchGame {
  final StudySet set;
  final List<MatchPair> pairs;

  const MatchGame(this.set, this.pairs);

  /// Up to [count] pairs with unique terms and definitions, cards you
  /// haven't mastered first. [status] is cardId -> 'mastered' | 'learning'.
  /// Null if the set has fewer than 3 usable pairs.
  static MatchGame? fromCards(
    StudySet set,
    List<Flashcard> cards, {
    Map<int, String> status = const {},
    int count = 4,
    Random? random,
  }) {
    final r = random ?? Random();
    final usable = cards
        .where(
          (c) => c.term.trim().isNotEmpty && c.definition.trim().isNotEmpty,
        )
        .toList();
    final weak =
        usable
            .where((c) => status[c.id] != CardProgressService.mastered)
            .toList()
          ..shuffle(r);
    final strong =
        usable
            .where((c) => status[c.id] == CardProgressService.mastered)
            .toList()
          ..shuffle(r);

    final terms = <String>{};
    final defs = <String>{};
    final pairs = <MatchPair>[];
    for (final c in [...weak, ...strong]) {
      if (!terms.add(c.term.trim()) || !defs.add(c.definition.trim())) {
        continue;
      }
      pairs.add(MatchPair(c.id, c.term.trim(), c.definition.trim()));
      if (pairs.length == count) break;
    }
    return pairs.length < 3 ? null : MatchGame(set, pairs);
  }
}

// =====================================================================
// Quick match card
// =====================================================================
class _MatchTileData {
  final int pairId;
  final bool isTerm;
  final String text;

  const _MatchTileData(this.pairId, this.isTerm, this.text);
}

/// Inline match game: terms and definitions mixed in one grid.
/// Tap two that belong together; matched pairs vanish. Shows a timer,
/// pair progress and a best time (per set, for this app session).
class QuickMatchCard extends StatefulWidget {
  final MatchGame game;
  final VoidCallback onOpenSet;

  const QuickMatchCard({
    super.key,
    required this.game,
    required this.onOpenSet,
  });

  @override
  State<QuickMatchCard> createState() => _QuickMatchCardState();
}

class _QuickMatchCardState extends State<QuickMatchCard> {
  static const _tag = 'QuickMatch';

  /// Best time per set, for this app session.
  static final Map<int, double> _best = {};

  late List<_MatchTileData> _tiles;
  final Set<int> _cleared = {}; // pair ids gone from the board
  int? _selected; // tile index
  final Set<int> _flash = {}; // pair ids glowing green before they vanish
  int? _wrongA, _wrongB; // tile indexes shaking red
  int _shakeTick = 0;
  int _mistakes = 0;
  bool _started = false;
  bool _newBest = false;

  final _watch = Stopwatch();
  Timer? _ticker;

  int get _pairs => _tiles.length ~/ 2;

  bool get _done => _cleared.length == _pairs;

  double get _seconds => _watch.elapsedMilliseconds / 1000;

  double? get _bestTime => _best[widget.game.set.id];

  @override
  void initState() {
    super.initState();
    _deal();
  }

  /// Home was refreshed. The same set can come with other pairs: a round that
  /// is being played stays as it is, they are for the next one.
  @override
  void didUpdateWidget(QuickMatchCard old) {
    super.didUpdateWidget(old);
    if (!_started && !identical(old.game, widget.game)) _deal();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _deal() {
    _tiles = [
      for (final p in widget.game.pairs) ...[
        _MatchTileData(p.id, true, p.term),
        _MatchTileData(p.id, false, p.definition),
      ],
    ]..shuffle(Random());
  }

  void _start() {
    AppLogger.i('Match started on set ${widget.game.set.id}', _tag);
    HapticFeedback.mediumImpact();
    _ticker?.cancel();
    _watch
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) setState(() {});
    });
    setState(() {
      _started = true;
      _cleared.clear();
      _flash.clear();
      _selected = _wrongA = _wrongB = null;
      _mistakes = 0;
      _newBest = false;
      _deal();
    });
  }

  void _tap(int i) {
    final t = _tiles[i];
    if (!_started || _cleared.contains(t.pairId) || _wrongA != null) return;
    if (_flash.contains(t.pairId)) return;
    HapticFeedback.selectionClick();

    final first = _selected;
    if (first == null) return setState(() => _selected = i);
    if (first == i) return setState(() => _selected = null);

    final a = _tiles[first];
    if (a.pairId == t.pairId && a.isTerm != t.isTerm) {
      // Right: glow green, then vanish.
      HapticFeedback.lightImpact();
      setState(() {
        _selected = null;
        _flash.add(t.pairId);
      });
      Future.delayed(const Duration(milliseconds: 260), () {
        if (!mounted) return;
        setState(() {
          _cleared.add(t.pairId);
          _flash.remove(t.pairId);
        });
        if (_done) _finish();
      });
    } else {
      // Wrong: both shake red.
      HapticFeedback.heavyImpact();
      setState(() {
        _mistakes++;
        _selected = null;
        _wrongA = first;
        _wrongB = i;
        _shakeTick++;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongA = _wrongB = null);
      });
    }
  }

  void _finish() {
    _watch.stop();
    _ticker?.cancel();
    final time = _seconds;
    final best = _bestTime;
    _newBest = best == null || time < best;
    if (_newBest) _best[widget.game.set.id] = time;
    HapticFeedback.mediumImpact();
    AppLogger.i(
      'Match set ${widget.game.set.id} done in ${time.toStringAsFixed(1)}s, '
      '$_mistakes mistakes${_newBest ? ' (new best)' : ''}',
      _tag,
    );
    setState(() {});
  }

  // ---------------------------------------------------------------- UI

  @override
  Widget build(BuildContext context) {
    final c = _MatchColors.of(context);
    final showResult = _done && _started;

    // Same shell as MiniFlashcardsCard.
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.border),
        boxShadow: [
          BoxShadow(
            color: c.accent.withValues(alpha: 0.10),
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
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: ScaleTransition(
                  scale: Tween(begin: 0.96, end: 1.0).animate(anim),
                  child: child,
                ),
              ),
              child: showResult ? _result(c) : _board(c),
            ),
          ),
        ],
      ),
    );
  }

  /// Minimal header: set title, then timer (while playing) or pair count.
  Widget _top(_MatchColors c) {
    final playing = _started && !_done;
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          Expanded(
            // Tap the set name to open the full set.
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.onOpenSet,
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      widget.game.set.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: c.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: c.subtext,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
          if (!_done || !_started) ...[
            const SizedBox(width: 8),
            Text(
              playing ? '${_seconds.toStringAsFixed(1)}s' : trf('{0} pairs', [_pairs]),
              style: TextStyle(
                color: c.subtext,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Progress bar + 2-column grid of mixed terms and definitions.
  /// Before you start it's dimmed under a Start button.
  Widget _board(_MatchColors c) {
    final grid = LayoutBuilder(
      builder: (_, box) {
        const gap = 10.0;
        final w = (box.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < _tiles.length; i++)
              SizedBox(width: w, child: _tile(c, i)),
          ],
        );
      },
    );

    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: _pairs == 0 ? 0 : _cleared.length / _pairs),
        duration: const Duration(milliseconds: 250),
        builder: (_, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: 4,
          color: c.accent,
          backgroundColor: c.text.withValues(alpha: 0.08),
        ),
      ),
    );

    if (_started) {
      return Column(
        key: const ValueKey('board'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          bar,
          const SizedBox(height: 14),
          grid,
          const SizedBox(height: 12),
          Text(
            tr('Tap a term, then its definition'),
            textAlign: TextAlign.center,
            style: TextStyle(color: c.subtext, fontSize: 12),
          ),
        ],
      );
    }

    final best = _bestTime;
    return Column(
      key: const ValueKey('intro'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar,
        const SizedBox(height: 14),
        Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(child: Opacity(opacity: 0.15, child: grid)),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  trf('Match {0} pairs', [_pairs]),
                  style: TextStyle(
                    color: c.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  best == null
                      ? tr('As fast as you can')
                      : trf('Your best: {0}s', [best.toStringAsFixed(1)]),
                  style: TextStyle(color: c.subtext, fontSize: 14),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 50,
                  width: 160,
                  child: FilledButton(
                    onPressed: _start,
                    style: FilledButton.styleFrom(
                      backgroundColor: c.accent,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: AutoText(
                      tr('Start game'),
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _tile(_MatchColors c, int i) {
    final t = _tiles[i];
    final gone = _cleared.contains(t.pairId);
    final glow = _flash.contains(t.pairId);
    final wrong = i == _wrongA || i == _wrongB;
    final picked = _selected == i;

    final Color? tone = wrong
        ? c.wrong
        : glow
        ? _green
        : picked
        ? c.accent
        : null;

    Widget box = AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 96,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        // Same as the quiz options: card colour, outlined.
        color: tone?.withValues(alpha: 0.12) ?? c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: tone ?? c.border,
          width: tone == null ? 1.5 : 2,
        ),
      ),
      child: Text(
        t.text,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: tone ?? c.text,
          fontSize: t.isTerm ? 16 : 14.5,
          height: 1.25,
          fontWeight: t.isTerm ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
    );

    // Shake left-right on a wrong pick.
    if (wrong) {
      box = TweenAnimationBuilder<double>(
        key: ValueKey('shake-$i-$_shakeTick'),
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 380),
        builder: (_, v, child) => Transform.translate(
          offset: Offset(sin(v * pi * 5) * 6 * (1 - v), 0),
          child: child,
        ),
        child: box,
      );
    }

    return IgnorePointer(
      ignoring: gone,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 220),
        opacity: gone ? 0 : 1,
        child: AnimatedScale(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutBack,
          scale: gone
              ? 0.6
              : picked
              ? 1.04
              : 1,
          child: GestureDetector(onTap: () => _tap(i), child: box),
        ),
      ),
    );
  }

  // ---- Result: same layout as the flashcards / quiz summary ----
  Widget _result(_MatchColors c) {
    final perfect = _mistakes == 0;
    final best = _bestTime ?? _seconds;
    final ringColor = _newBest ? _gold : _green;
    final (title, msg) = _newBest
        ? (tr('New best time! 🎉'), tr('You beat your record on this set.'))
        : perfect
        ? (tr('No mistakes!'), tr('Try again to beat your best time.'))
        : (tr('Nice work!'), tr('Play again to go faster.'));

    return Column(
      key: const ValueKey('result'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(
            color: c.text,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 4),
        Text(msg, style: TextStyle(color: c.subtext, fontSize: 14)),
        const SizedBox(height: 16),

        // Time ring + breakdown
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
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 900),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 9,
                          strokeCap: StrokeCap.round,
                          color: ringColor,
                          backgroundColor: ringColor.withValues(alpha: 0.2),
                        ),
                      ),
                    ),
                    Text(
                      '${_seconds.toStringAsFixed(1)}s',
                      style: TextStyle(
                        color: c.text,
                        fontSize: 20,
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
                    _SummaryRow(
                      label: tr('Pairs'),
                      value: '$_pairs',
                      color: _green,
                    ),
                    const SizedBox(height: 10),
                    _SummaryRow(
                      label: tr('Mistakes'),
                      value: '$_mistakes',
                      color: perfect ? c.subtext : c.wrong,
                    ),
                    const SizedBox(height: 10),
                    _SummaryRow(
                      label: tr('Best'),
                      value: '${best.toStringAsFixed(1)}s',
                      color: _gold,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: _start,
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: AutoText(
              tr('Play again'),
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
        TextButton(
          onPressed: widget.onOpenSet,
          child: Text(
            tr('Open full set'),
            style: TextStyle(color: AppTheme.accentText(context), fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

/// Dot + label + value, same as the flashcards summary.
class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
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
          value,
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
