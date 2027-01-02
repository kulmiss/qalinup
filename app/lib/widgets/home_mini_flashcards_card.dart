import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/app_logger.dart';
import '../l10n/counts.dart';
import '../l10n/l10n.dart';
import '../models/study_set.dart';
import 'auto_text.dart';
import 'flip_card.dart';
import '../Utils/app_theme.dart';

// =====================================================================
// Mini flashcards, like the full flashcards screen:
// swipe right = Know, left = Still learning, tap to flip.
// =====================================================================

const _accent = Color(0xFF4255FF);
const _knowGreen = Color(0xFF18AE79);
const _learnOrange = Color(0xFFFF8A00);

/// Theme colours used by the card.
class _Colors {
  final Color card, text, subtext, border;

  const _Colors(this.card, this.text, this.subtext, this.border);

  static _Colors of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _Colors(
      theme.cardTheme.color ?? scheme.surface,
      scheme.onSurface,
      theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant,
      theme.dividerTheme.color ?? scheme.outlineVariant,
    );
  }
}

/// A short flashcards round (up to 10 cards) from one set.
class FlashDeck {
  final StudySet set;
  final List<Flashcard> cards;

  const FlashDeck(this.set, this.cards);
}

class MiniFlashcardsCard extends StatefulWidget {
  final FlashDeck deck;

  /// {cardId: knewIt}, sent when a round ends.
  final void Function(Map<int, bool> results) onResults;
  final VoidCallback onOpenSet;

  const MiniFlashcardsCard({
    super.key,
    required this.deck,
    required this.onResults,
    required this.onOpenSet,
  });

  @override
  State<MiniFlashcardsCard> createState() => _MiniFlashcardsCardState();
}

class _MiniFlashcardsCardState extends State<MiniFlashcardsCard> {
  static const _tag = 'MiniFlashcards';

  /// The cards of this round, and the ones still to do.
  late List<Flashcard> _cards = widget.deck.cards;
  late List<Flashcard> _deck = _cards;
  int _index = 0;
  final _know = <int>{};
  final _learning = <int>{};
  final _results = <int, bool>{};

  bool get _finished => _index >= _deck.length;

  /// Home was refreshed. The same set can come with other cards: a round that
  /// is being played stays as it is, they are for the next one.
  @override
  void didUpdateWidget(MiniFlashcardsCard old) {
    super.didUpdateWidget(old);
    if (_index == 0 && _know.isEmpty && _learning.isEmpty) {
      _deck = _cards = widget.deck.cards;
    }
  }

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
      if (onlyLearning) {
        _deck = _cards.where((c) => _learning.contains(c.id)).toList();
      } else {
        _deck = _cards = widget.deck.cards;
        _know.clear();
        _learning.clear();
      }
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _Colors.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(20),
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

  /// Minimal header: set title, "3 / 10", undo.
  Widget _top(_Colors c) {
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
                      widget.deck.set.title,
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
          if (!_finished) ...[
            const SizedBox(width: 8),
            Text(
              '${_index + 1} / ${_deck.length}',
              style: TextStyle(
                color: c.subtext,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (_index > 0)
              IconButton(
                tooltip: tr('Undo'),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: _undo,
                icon: Icon(Icons.undo_rounded, color: c.subtext, size: 18),
              ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------- studying

  Widget _deckView(_Colors c) {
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
            builder: (_, v, _) => LinearProgressIndicator(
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
            // Each side gets half the width; long labels shrink or scroll.
            Expanded(
              child: _CountBubble(
                value: _learning.length,
                color: _learnOrange,
                label: tr('Still learning'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _CountBubble(
                value: _know.length,
                color: _knowGreen,
                label: tr('Know'),
                alignEnd: true,
              ),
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
                  cardKey: ValueKey('card-${card.id}-$_index'),
                  card: card,
                  onSwiped: _answer,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Hint
        Text(
          tr('Tap to flip · swipe right if you know it'),
          textAlign: TextAlign.center,
          style: TextStyle(color: c.subtext, fontSize: 12),
        ),
      ],
    );
  }

  // ---------------------------------------------------------- summary

  Widget _summary(_Colors c) {
    final total = _cards.length;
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
              ? tr('Way to go! You know everything 🎉')
              : tr("You're doing brilliantly!"),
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
              ? tr('Try another round to lock it in.')
              : tr('Keep focusing on the tough terms.'),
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
                        builder: (_, v, _) => CircularProgressIndicator(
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
                    _SummaryRow(label: tr('Know'), value: known, color: _knowGreen),
                    const SizedBox(height: 10),
                    _SummaryRow(
                      label: tr('Still learning'),
                      value: learning,
                      color: _learnOrange,
                    ),
                    const SizedBox(height: 10),
                    _SummaryRow(label: tr('Cards'), value: total, color: c.subtext),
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
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: AutoText(
                trf('Keep reviewing {0}', [termsText(learning)]),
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
              foregroundColor: AppTheme.accentText(context),
              side: BorderSide(color: c.border, width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: AutoText(
              tr('Restart flashcards'),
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

/// The swipeable card. Horizontal drags only, so the page still scrolls.
class _MiniSwipeCard extends StatefulWidget {
  final Key cardKey;
  final Flashcard card;
  final ValueChanged<bool> onSwiped; // true = know

  const _MiniSwipeCard({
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

  /// Fly off to the side after a swipe.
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
                          knowing ? tr('Know') : tr('Still learning'),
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
    final text = Flexible(
      child: AutoText(
        label,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13),
      ),
    );

    return Row(
      mainAxisAlignment: alignEnd ? MainAxisAlignment.end : MainAxisAlignment.start,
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
