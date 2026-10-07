import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/study_set.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/study_set_widgets.dart';

const _wrongRed = Color(0xFFE5484D);

// =====================================================================
// Match: tap a term and its definition to clear them. Beat the clock.
// =====================================================================
class MatchScreen extends StatefulWidget {
  final String title;
  final List<Flashcard> cards;

  const MatchScreen({super.key, required this.title, required this.cards});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _Tile {
  final int cardId;
  final String text;
  final bool isTerm;

  const _Tile(this.cardId, this.text, this.isTerm);
}

class _MatchScreenState extends State<MatchScreen> {
  static const _pairs = 6;

  /// Best time this session, per set title.
  static final Map<String, int> _best = {};

  List<_Tile> _tiles = [];
  final Set<int> _cleared = {};
  Set<int> _flash = {}; // just matched: green for a moment
  int? _selected;
  Set<int> _wrong = {};
  int _wrongTick = 0; // bumps to re-trigger the shake
  final _clock = Stopwatch();
  Timer? _ticker;
  bool _newBest = false;

  bool get _finished => _tiles.isNotEmpty && _cleared.length == _tiles.length;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    final pick = ([...widget.cards]..shuffle()).take(_pairs);
    _tiles = [
      for (final c in pick) ...[
        _Tile(c.id, c.term, true),
        _Tile(c.id, c.definition, false),
      ],
    ]..shuffle();
    _cleared.clear();
    _flash = {};
    _selected = null;
    _wrong = {};
    _newBest = false;
    _clock
      ..reset()
      ..start();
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
    if (a.cardId == b.cardId && a.isTerm != b.isTerm) {
      HapticFeedback.lightImpact();
      setState(() {
        _flash = {sel, k};
        _selected = null;
      });
      Future.delayed(const Duration(milliseconds: 280), () {
        if (!mounted) return;
        setState(() {
          _cleared.addAll([sel, k]);
          _flash = {};
        });
        if (_finished) _finish();
      });
    } else {
      HapticFeedback.heavyImpact();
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
    final ms = _clock.elapsedMilliseconds;
    final best = _best[widget.title];
    if (best == null || ms < best) {
      _best[widget.title] = ms;
      _newBest = best != null;
    }
    setState(() {});
  }

  static String _fmt(int ms) => '${(ms / 1000).toStringAsFixed(1)}s';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: const Text(
          'Match',
          style: TextStyle(fontWeight: FontWeight.w800),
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
      body: SafeArea(child: _finished ? _result(theme) : _board(theme)),
    );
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
              Text(
                '$done / $pairs matched',
                style: TextStyle(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: pairs == 0 ? 0 : done / pairs),
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, __) => LinearProgressIndicator(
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
              'Tap a term, then its definition',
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
    final best = _best[widget.title];

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.4, end: 1),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Container(
                    width: 130,
                    height: 130,
                    decoration: BoxDecoration(
                      color: starGold.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.emoji_events_rounded,
                      size: 72,
                      color: starGold,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _newBest ? 'New best time! 🔥' : 'All matched!',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _StatBox(
                        icon: Icons.timer_outlined,
                        color: scheme.primary,
                        value: _fmt(_clock.elapsedMilliseconds),
                        label: 'Your time',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatBox(
                        icon: Icons.emoji_events_outlined,
                        color: starGold,
                        value: best == null ? '—' : _fmt(best),
                        label: 'Best',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Can you go faster?',
                  style: TextStyle(color: subtext, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        _BottomButtons(
          mainLabel: 'Play again',
          onMain: _start,
          onDone: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

/// One Match tile with enhanced UI badges and feedback animations.
class _MatchTile extends StatelessWidget {
  final _Tile tile;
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
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: (activeColor ?? (tile.isTerm ? scheme.primary : subtextOf(theme))).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tile.isTerm ? 'TERM' : 'DEF',
                    style: TextStyle(
                      color: activeColor ?? (tile.isTerm ? scheme.primary : subtextOf(theme)),
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    tile.text,
                    textAlign: TextAlign.center,
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: activeColor != null ? activeColor : scheme.onSurface,
                      fontSize: tile.isTerm ? 14.5 : 13,
                      fontWeight: tile.isTerm ? FontWeight.w800 : FontWeight.w600,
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
  final String mainLabel;
  final VoidCallback onMain;
  final VoidCallback onDone;

  const _BottomButtons({
    required this.mainLabel,
    required this.onMain,
    required this.onDone,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 54,
              child: OutlinedButton(
                onPressed: onDone,
                style: OutlinedButton.styleFrom(shape: shape),
                child: const Text(
                  'Done',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: SizedBox(
              height: 54,
              child: FilledButton.icon(
                onPressed: onMain,
                style: FilledButton.styleFrom(shape: shape),
                icon: const Icon(Icons.replay_rounded),
                label: Text(
                  mainLabel,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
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
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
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
        borderRadius: BorderRadius.circular(18),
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
                Text(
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