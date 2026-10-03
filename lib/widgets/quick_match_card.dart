import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/app_logger.dart';
import '../models/study_set.dart';
import '../services/card_progress_service.dart';

/// "Quick match" on the Discover tab, Quizlet-style.

/// Right-answer green and best-time gold (the theme has no such colours).
/// Everything else comes from AppTheme.
const _green = Color(0xFF18AE79);
const _gold = Color(0xFFFFB300);

class _MatchColors {
  /// colorScheme.primary (Constants.appAccent).
  final Color accent;

  /// Whole card: cardTheme.color, like every card in the app.
  final Color card;

  /// Tiles, raised on the card: surfaceContainerLowest / surfaceContainerHigh.
  final Color tile;

  final Color text, subtext, border;

  /// Wrong picks: colorScheme.error.
  final Color wrong;

  const _MatchColors({
    required this.accent,
    required this.card,
    required this.tile,
    required this.text,
    required this.subtext,
    required this.border,
    required this.wrong,
  });

  static _MatchColors of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return _MatchColors(
      accent: scheme.primary,
      card: theme.cardTheme.color ?? scheme.surface,
      tile: dark ? scheme.surfaceContainerHigh : scheme.surfaceContainerLowest,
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
  int? _flashPair; // pair id glowing green before it vanishes
  int? _wrongA, _wrongB; // tile indexes shaking red
  int _shakeTick = 0;
  int _mistakes = 0;
  bool _started = false;
  bool _newBest = false;

  final _watch = Stopwatch();
  Timer? _ticker;

  int get _pairs => widget.game.pairs.length;

  bool get _done => _cleared.length == _pairs;

  double get _seconds => _watch.elapsedMilliseconds / 1000;

  double? get _bestTime => _best[widget.game.set.id];

  @override
  void initState() {
    super.initState();
    _deal();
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
      _selected = _flashPair = _wrongA = _wrongB = null;
      _mistakes = 0;
      _newBest = false;
      _deal();
    });
  }

  void _tap(int i) {
    final t = _tiles[i];
    if (!_started || _cleared.contains(t.pairId) || _wrongA != null) return;
    if (_flashPair == t.pairId) return;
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
        _flashPair = t.pairId;
      });
      Future.delayed(const Duration(milliseconds: 260), () {
        if (!mounted) return;
        setState(() {
          _cleared.add(t.pairId);
          if (_flashPair == t.pairId) _flashPair = null;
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

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: c.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(c),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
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
              child: _done && _started ? _result(c) : _board(c),
            ),
          ),
        ],
      ),
    );
  }

  /// Minimal top line: ⚡ set title on the left, timer on the right.
  Widget _header(_MatchColors c) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: [
          Icon(Icons.bolt_rounded, size: 18, color: c.accent),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              widget.game.set.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.subtext,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (_started) ...[
            const SizedBox(width: 8),
            Text(
              '${_seconds.toStringAsFixed(1)}s',
              style: TextStyle(
                color: c.subtext,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 2-column grid of mixed terms and definitions. Before you start it's
  /// dimmed under a Start button.
  Widget _board(_MatchColors c) {
    final grid = LayoutBuilder(
      builder: (_, box) {
        const gap = 12.0;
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

    if (_started)
      return KeyedSubtree(key: const ValueKey('board'), child: grid);

    final best = _bestTime;
    return Stack(
      key: const ValueKey('intro'),
      alignment: Alignment.center,
      children: [
        IgnorePointer(child: Opacity(opacity: 0.18, child: grid)),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Match $_pairs pairs',
              style: TextStyle(
                color: c.text,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              best == null
                  ? 'As fast as you can'
                  : 'Your best: ${best.toStringAsFixed(1)}s',
              style: TextStyle(color: c.subtext, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _start,
              style: FilledButton.styleFrom(
                backgroundColor: c.accent,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              icon: const Icon(Icons.play_arrow_rounded, size: 26),
              label: const Text(
                'Start',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _tile(_MatchColors c, int i) {
    final t = _tiles[i];
    final gone = _cleared.contains(t.pairId);
    final glow = _flashPair == t.pairId;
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
        color: tone?.withValues(alpha: 0.12) ?? c.tile,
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

  Widget _result(_MatchColors c) {
    final perfect = _mistakes == 0;
    return Column(
      key: const ValueKey('result'),
      children: [
        const SizedBox(height: 6),
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (_newBest ? _gold : _green).withValues(alpha: 0.15),
          ),
          child: Icon(
            _newBest ? Icons.emoji_events_rounded : Icons.check_rounded,
            color: _newBest ? _gold : _green,
            size: 36,
          ),
        ),
        const SizedBox(height: 10),
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: _seconds.toStringAsFixed(1),
                style: const TextStyle(fontSize: 34),
              ),
              const TextSpan(text: 's', style: TextStyle(fontSize: 20)),
            ],
          ),
          style: TextStyle(color: c.text, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            if (_newBest) _chip(_gold, Icons.star_rounded, 'New best'),
            _chip(
              perfect ? _green : c.wrong,
              perfect ? Icons.verified_rounded : Icons.close_rounded,
              perfect
                  ? 'No mistakes'
                  : '$_mistakes ${_mistakes == 1 ? 'mistake' : 'mistakes'}',
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: widget.onOpenSet,
                style: OutlinedButton.styleFrom(
                  foregroundColor: c.accent,
                  side: BorderSide(color: c.border, width: 1.5),
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Study set',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: _start,
                style: FilledButton.styleFrom(
                  backgroundColor: c.accent,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.replay_rounded),
                label: const Text(
                  'Play again',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _chip(Color color, IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
