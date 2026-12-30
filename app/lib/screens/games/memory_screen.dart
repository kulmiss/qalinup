import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../dialogs/quit_game_dialog.dart';
import '../../l10n/l10n.dart';
import '../../models/pair_tile.dart';
import '../../models/study_set.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/celebrate.dart';
import '../../widgets/one_time_hint.dart';
import '../../Utils/app_theme.dart';
import '../../widgets/scroll_when_small.dart';

const _indigo = Color(0xFF4255FF);
const _purple = Color(0xFF7B61FF);
const _green = Color(0xFF18AE79);
const _red = Color(0xFFFF4D67);

class MemoryScreen extends StatefulWidget {
  final String title;
  final List<Flashcard> cards;

  /// {cardId: matchedWithoutMistake}, sent when you leave.
  final void Function(Map<int, bool> results, bool finished)? onResults;

  const MemoryScreen({
    super.key,
    required this.title,
    required this.cards,
    this.onResults,
  });

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  static const _pairs = 6;

  final _rng = Random();
  late List<PairTile> _tiles;

  final Set<int> _open = {}; // tile indexes face up right now
  final Set<int> _matched = {}; // card ids already matched
  int? _wrongA, _wrongB; // flashing red before flipping back
  int _moves = 0;
  bool _busy = false;

  final _watch = Stopwatch();
  Timer? _ticker;

  /// Cards in a wrong pair this deal.
  final Set<int> _missed = {};

  /// Every matched card across deals (latest wins), reported on leave.
  final Map<int, bool> _results = {};

  bool get _done => _matched.length == _tiles.length ~/ 2;

  /// Played to the end at least once (unlocks nothing, but marks the
  /// mode as played; leaving early doesn't).
  bool _completedOnce = false;

  @override
  void initState() {
    super.initState();
    _deal();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    if (_results.isNotEmpty) {
      widget.onResults?.call(Map.of(_results), _completedOnce);
    }
    super.dispose();
  }

  void _deal() {
    final cards =
        widget.cards
            .where(
              (c) => c.term.trim().isNotEmpty && c.definition.trim().isNotEmpty,
            )
            .toList()
          ..shuffle(_rng);

    _tiles = [
      for (final c in cards.take(_pairs)) ...[
        PairTile(c.id, c.term, true),
        PairTile(c.id, c.definition, false),
      ],
    ]..shuffle(_rng);

    _open.clear();
    _matched.clear();
    _missed.clear();
    _wrongA = _wrongB = null;
    _moves = 0;
    _busy = false;

    _ticker?.cancel();
    _watch
      ..reset()
      ..start();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && !_done) setState(() {});
    });
  }

  Future<void> _tap(int i) async {
    final t = _tiles[i];
    if (_busy || _open.contains(i) || _matched.contains(t.cardId)) return;

    HapticFeedback.selectionClick();
    setState(() => _open.add(i));
    if (_open.length < 2) return;

    // Second tile: check the pair.
    _moves++;
    final [a, b] = _open.toList();
    final ta = _tiles[a], tb = _tiles[b];

    if (PairTile.isPair(_tiles, a, b)) {
      HapticFeedback.lightImpact();
      setState(() {
        _matched.add(ta.cardId);
        _open.clear();
      });
      _results[ta.cardId] = !_missed.contains(ta.cardId);
      if (_done) {
        _watch.stop();
        _ticker?.cancel();
        HapticFeedback.mediumImpact();
        setState(() {});
      }
      return;
    }

    // Wrong: flash red, then flip both back.
    HapticFeedback.heavyImpact();
    _missed.addAll([ta.cardId, tb.cardId]);
    _busy = true;
    setState(() {
      _wrongA = a;
      _wrongB = b;
    });
    await Future.delayed(const Duration(milliseconds: 850));
    if (!mounted) return;
    setState(() {
      _open.clear();
      _wrongA = _wrongB = null;
      _busy = false;
    });
  }

  String get _time {
    final s = _watch.elapsed.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    // Reached the end at least once: counts as a finished game.
    if (_done) _completedOnce = true;
    return PopScope(
      // Mid-game back asks before leaving.
      canPop: !(_moves > 0 && !_done),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmQuitGame(context);
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
      // Banner on the results only, never while playing.
      bottomNavigationBar: _done ? const BannerAdBox() : null,
      appBar: AppBar(
        title: OneTimeHint(
          id: 'game_memory',
          message: tr('Flip two cards at a time. Find each term and its matching definition.'),
          child: AutoText(widget.title),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _done ? CelebrateOnShow(child: _summary(context)) : _board(context),
        ),
      ),
    ));
  }

  // ------------------------------------------------------------ board

  Widget _board(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);

    return Column(
      children: [
        // Stats
        Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown, // big letters on a small phone
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  children: [
                    _Stat(icon: Icons.timer_outlined, value: _time),
                    const SizedBox(width: 10),
                    _Stat(icon: Icons.touch_app_outlined, value: trf('{0} moves', [_moves])),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '${_matched.length} / ${_tiles.length ~/ 2}',
              style: TextStyle(color: sub, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Grid
        Expanded(
          child: LayoutBuilder(
            builder: (_, box) {
              const cols = 3;
              final rows = (_tiles.length / cols).ceil();
              const gap = 10.0;
              final w = (box.maxWidth - gap * (cols - 1)) / cols;
              final h = (box.maxHeight - gap * (rows - 1)) / rows;

              return GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _tiles.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  mainAxisSpacing: gap,
                  crossAxisSpacing: gap,
                  childAspectRatio: w / h,
                ),
                itemBuilder: (_, i) => _tile(context, i),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Text(
          tr('Find each term and its definition'),
          style: TextStyle(color: sub, fontSize: 13),
        ),
      ],
    );
  }

  Widget _tile(BuildContext context, int i) {
    final theme = Theme.of(context);
    final t = _tiles[i];
    final matched = _matched.contains(t.cardId);
    final open = matched || _open.contains(i);
    final wrong = i == _wrongA || i == _wrongB;
    final card = theme.cardTheme.color ?? theme.colorScheme.surface;

    final Color? tone = matched
        ? _green
        : wrong
        ? _red
        : null;

    return Semantics(
      button: true,
      label: open ? null : trf('Card {0}', [i + 1]),
      child: GestureDetector(
        onTap: () => _tap(i),
        child: AnimatedScale(
          scale: matched ? 0.94 : 1,
          duration: const Duration(milliseconds: 250),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: open
                // Face up
                ? Container(
                    key: ValueKey('open-$i'),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: tone?.withValues(alpha: 0.12) ?? card,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: tone ?? _indigo, width: 2),
                    ),
                    child: FitWords(
                      t.text,
                      textAlign: TextAlign.center,
                      maxLines: 5,
                      style: TextStyle(
                        color: tone ?? theme.colorScheme.onSurface,
                        fontSize: t.isTerm ? 15 : 12.5,
                        fontWeight: t.isTerm ? FontWeight.w800 : FontWeight.w500,
                        height: 1.25,
                      ),
                    ),
                  )
                // Face down
                : Container(
                    key: ValueKey('closed-$i'),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_indigo, _purple],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.question_mark_rounded,
                      color: Colors.white54,
                      size: 30,
                    ),
                  ),
          ),
        ),
        ),
    );
  }

  // ------------------------------------------------------------ summary

  Widget _summary(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);
    final pairs = _tiles.length ~/ 2;
    final perfect = _moves == pairs;

    return ScrollWhenSmall(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _green.withValues(alpha: 0.14),
          ),
          child: Icon(
            perfect ? Icons.emoji_events_rounded : Icons.check_rounded,
            color: perfect ? const Color(0xFFFFB300) : _green,
            size: 56,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          perfect ? tr('Perfect memory! 🎉') : tr('All pairs found!'),
          style: TextStyle(
            color: text,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        FittedBox(
          fit: BoxFit.scaleDown, // big letters on a small phone
          child: Row(
            children: [
              _Stat(icon: Icons.timer_outlined, value: _time),
              const SizedBox(width: 10),
              _Stat(icon: Icons.touch_app_outlined, value: trf('{0} moves', [_moves])),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          trf('Best possible: {0} moves', [pairs]),
          style: TextStyle(color: sub, fontSize: 13),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: () => setState(_deal),
            style: FilledButton.styleFrom(
              backgroundColor: _indigo,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: AutoText(
              tr('Play again'),
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            tr('Done'),
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ));
  }
}

/// Small pill: icon + value.
class _Stat extends StatelessWidget {
  final IconData icon;
  final String value;

  const _Stat({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: _indigo.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.accentText(context)),
          const SizedBox(width: 6),
          Text(
            value,
            style: TextStyle(
              color: AppTheme.accentText(context),
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
