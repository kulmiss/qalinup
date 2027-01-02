import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../services/card_progress_service.dart';
import '../../services/offline_queue.dart';
import '../../services/study_log_service.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/flip_card.dart';
import '../../widgets/keeps_round.dart';
import '../../Utils/app_theme.dart';
import '../../l10n/counts.dart';

/// Full-screen flashcards mode, Quizlet-style:
///  • swipe the card right = Know, left = Still learning
///  • tap the card to flip it (a card's image shows on the definition side)
///  • counters on both sides, undo, and a summary at the end
///
/// Logs the session (for achievements) and reports every answer back
/// through [onResults] when it closes: {cardId: knewIt}.
/// Quizlet's "Still learning" orange and "Know" green.
const _learnOrange = Color(0xFFFF8A00);
const _knowGreen = Color(0xFF18AE79);

class FlashcardsStudyScreen extends StatefulWidget {
  final int setId;
  final String title;
  final List<Flashcard> cards;

  /// Called when the screen closes with {cardId: knewIt} (last answer wins).
  final void Function(Map<int, bool> results, bool finished) onResults;

  /// False when the caller logs the study session itself (a review round
  /// mixes cards from several sets).
  final bool logSession;

  /// With [logSession] false: what the caller would save for these answers.
  final List<StudyItem> Function(Map<int, bool> results)? roundItems;

  /// Text of the button that closes the summary. Null = "Back to set".
  final String? closeLabel;

  const FlashcardsStudyScreen({
    super.key,
    required this.setId,
    required this.title,
    required this.cards,
    required this.onResults,
    this.logSession = true,
    this.roundItems,
    this.closeLabel,
  });

  @override
  State<FlashcardsStudyScreen> createState() => _FlashcardsStudyScreenState();
}

class _FlashcardsStudyScreenState extends State<FlashcardsStudyScreen>
    with KeepsRound {
  final _started = DateTime.now();

  late List<Flashcard> _deck = widget.cards;
  int _index = 0;
  final _know = <int>{}; // card ids
  final _learning = <int>{}; // card ids
  int _answered = 0; // across rounds, for the study log
  final _results = <int, bool>{}; // cardId -> knew it (latest answer)

  /// What each answered card of this round was before (null = no answer
  /// yet), so Undo can put it back.
  final _before = <bool?>[];

  bool get _finished => _index >= _deck.length;

  /// Played to the end at least once (unlocks nothing, but marks the
  /// mode as played; leaving early doesn't).
  bool _completedOnce = false;

  /// Counts once a few cards were answered (or all of a small set).
  bool get _countsAsSession =>
      widget.logSession && _answered >= (widget.cards.length < 3 ? widget.cards.length : 3);

  @override
  List<StudyItem> get openRound {
    if (_results.isEmpty) return const [];
    return widget.roundItems?.call(_results) ?? [
      CardProgressService.item(_results),
      if (_countsAsSession)
        StudyLogService.item(
          setId: widget.setId,
          cardsStudied: _answered,
          duration: DateTime.now().difference(_started),
          mode: _completedOnce ? 'flashcards' : null,
        ),
    ];
  }

  @override
  void dispose() {
    widget.onResults(Map.of(_results), _completedOnce);

    if (_countsAsSession) {
      StudyLogService.log(
        setId: widget.setId,
        cardsStudied: _answered,
        duration: DateTime.now().difference(_started),
        mode: _completedOnce ? 'flashcards' : null,
      );
    }
    super.dispose();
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
      _before.add(_results[id]);
      _results[id] = known;
      _answered++;
      _index++;
    });
  }

  void _undo() {
    if (_index == 0) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index--;
      final id = _deck[_index].id;
      final before = _before.removeLast();
      _know.remove(id);
      _learning.remove(id);
      if (before == null) {
        _results.remove(id);
      } else {
        _results[id] = before;
        // "Keep reviewing" goes on counting on top of the last round.
        if (_onlyLearning) (before ? _know : _learning).add(id);
      }
      _answered--;
    });
  }

  /// This round only has the cards that were still being learned.
  bool _onlyLearning = false;

  void _restart({bool onlyLearning = false}) {
    setState(() {
      _onlyLearning = onlyLearning;
      _before.clear();
      _deck = onlyLearning
          ? widget.cards.where((c) => _learning.contains(c.id)).toList()
          : widget.cards;
      if (!onlyLearning) {
        _know.clear();
        _learning.clear();
      }
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Reached the end at least once: counts as a finished game.
    if (_finished) _completedOnce = true;
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    final total = _deck.length;

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        leading: AppBarCircularButton(
          icon: Icons.close_rounded,
          iconSize: 20,
          tooltip: tr('Close'),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _finished ? widget.title : '${_index + 1} / $total',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: [
          if (!_finished && _index > 0)
            AppBarCircularButton(
              icon: Icons.undo_rounded,
              iconSize: 20,
              tooltip: tr('Undo'),
              onPressed: _undo,
            ),
        ],
      ),
      // Keep everything above the system navigation bar.
      body: SafeArea(
        top: false,
        child: _finished ? _summary(context) : _deckView(context, total),
      ),
    );
  }

  // =================================================================
  // Studying
  // =================================================================
  Widget _deckView(BuildContext context, int total) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    const learnColor = _learnOrange;
    const knowColor = _knowGreen;
    final next = _index + 1 < _deck.length ? _deck[_index + 1] : null;

    return Column(
      children: [
        // Thin progress bar
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _index / total),
              duration: const Duration(milliseconds: 250),
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 4,
                color: scheme.primary,
                backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
              ),
            ),
          ),
        ),

        // Counters: still learning (left) · know (right)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
          child: Row(
            children: [
              Expanded(
                child: _CountBubble(
                  value: _learning.length,
                  color: learnColor,
                  label: tr('Still learning'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _CountBubble(
                  value: _know.length,
                  color: knowColor,
                  label: tr('Know'),
                  alignEnd: true,
                ),
              ),
            ],
          ),
        ),

        // Card stack: next card peeks underneath the swipeable one
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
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
                          fontSize: 18,
                          radius: 36,
                        ),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: _SwipeCard(
                    // New key per card so each starts centred on the term.
                    cardKey: ValueKey('card-${_deck[_index].id}-$_index'),
                    card: _deck[_index],
                    knowColor: knowColor,
                    learnColor: learnColor,
                    onSwiped: _answer,
                  ),
                ),
              ],
            ),
          ),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            tr('Tap to flip · swipe right if you know it'),
            textAlign: TextAlign.center,
            style: TextStyle(color: subtext, fontSize: 12),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  // =================================================================
  // Summary
  // =================================================================
  Widget _summary(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;

    final total = widget.cards.length;
    final known = _know.length;
    final learningCount = _learning.length;
    final pct = total == 0 ? 0.0 : known / total;
    final allKnown = learningCount == 0;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        children: [
          Text(
            allKnown
                ? tr('Way to go! You know everything 🎉')
                : tr("You're doing brilliantly!"),
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            allKnown
                ? tr('Try another round to lock it in.')
                : tr('Keep focusing on the tough terms.'),
            style: TextStyle(color: subtext, fontSize: 14),
          ),
          const SizedBox(height: 28),

          // Ring + breakdown
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 112,
                  height: 112,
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
                            strokeWidth: 10,
                            strokeCap: StrokeCap.round,
                            color: _knowGreen,
                            backgroundColor: _learnOrange.withValues(
                              alpha: 0.25,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        '${(pct * 100).round()}%',
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 21,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: [
                      _SummaryRow(
                        label: tr('Know'),
                        value: known,
                        color: _knowGreen,
                      ),
                      const SizedBox(height: 10),
                      _SummaryRow(
                        label: tr('Still learning'),
                        value: learningCount,
                        color: _learnOrange,
                      ),
                      const SizedBox(height: 10),
                      _SummaryRow(label: tr('Cards'), value: total, color: subtext),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          if (!allKnown) ...[
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: () => _restart(onlyLearning: true),
                child: AutoText(
                  trf('Keep reviewing {0}', [termsText(learningCount)]),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: () => _restart(),
              child: AutoText(tr('Restart flashcards')),
            ),
          ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(widget.closeLabel ?? tr('Back to set')),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// The swipeable card
// =====================================================================
class _SwipeCard extends StatefulWidget {
  final Key cardKey;
  final Flashcard card;
  final Color knowColor;
  final Color learnColor;
  final ValueChanged<bool> onSwiped; // true = know

  const _SwipeCard({
    required this.cardKey,
    required this.card,
    required this.knowColor,
    required this.learnColor,
    required this.onSwiped,
  });

  @override
  State<_SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<_SwipeCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  Animation<Offset>? _tween;
  Offset _drag = Offset.zero;
  bool _throwing = false;

  static const _threshold = 100.0;

  @override
  void didUpdateWidget(_SwipeCard old) {
    super.didUpdateWidget(old);
    // Next card arrived: start centred.
    if (old.cardKey != widget.cardKey) {
      _anim.stop();
      _tween = null;
      _drag = Offset.zero;
      _throwing = false;
    }
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  Offset get _offset => _tween?.value ?? _drag;

  void _animateTo(
      Offset target, {
        required Curve curve,
        required Duration duration,
        VoidCallback? then,
      }) {
    _anim.duration = duration;
    _tween = Tween(begin: _offset, end: target).animate(
      CurvedAnimation(parent: _anim, curve: curve),
    )..addListener(() => setState(() {}));
    _anim.forward(from: 0).whenComplete(() {
      _drag = target;
      _tween = null;
      then?.call();
    });
  }

  /// Fly off the screen after a swipe.
  void throwCard(bool know, {Offset velocity = Offset.zero}) {
    if (_throwing) return;
    _throwing = true;
    final size = MediaQuery.sizeOf(context);
    // Keep the flick's vertical direction so it feels thrown, not slid.
    final dy =
        _offset.dy + (velocity.dy / 4).clamp(-size.height / 2, size.height / 2);
    _animateTo(
      Offset(know ? size.width * 1.5 : -size.width * 1.5, dy),
      curve: Curves.easeOut,
      duration: const Duration(milliseconds: 280),
      then: () => widget.onSwiped(know),
    );
  }

  void _onStart(DragStartDetails d) {
    _anim.stop();
    _drag = _offset; // catch it mid-spring
    _tween = null;
    setState(() {});
  }

  void _onEnd(DragEndDetails d) {
    final v = d.velocity.pixelsPerSecond;
    if (_drag.dx > _threshold || v.dx > 700) {
      throwCard(true, velocity: v);
    } else if (_drag.dx < -_threshold || v.dx < -700) {
      throwCard(false, velocity: v);
    } else {
      // Bouncy spring back to the middle.
      _animateTo(
        Offset.zero,
        curve: Curves.elasticOut,
        duration: const Duration(milliseconds: 650),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final o = _offset;
    final w = MediaQuery.sizeOf(context).width;
    final t = (o.dx / _threshold).clamp(-1.0, 1.0); // -1 learn … +1 know
    // Lean toward where it's going: drag right → top tips right.
    final angle = (o.dx / w) * 0.18;
    final knowing = t > 0;
    final tint = knowing ? widget.knowColor : widget.learnColor;
    final strength = t.abs();
    final theme = Theme.of(context);
    final cardColor = theme.cardTheme.color ?? theme.colorScheme.surface;

    return GestureDetector(
      onPanStart: _throwing ? null : _onStart,
      // Follows your finger 1:1 in every direction.
      onPanUpdate: _throwing ? null : (d) => setState(() => _drag += d.delta),
      onPanEnd: _throwing ? null : _onEnd,
      child: Transform.translate(
        offset: o,
        child: Transform.rotate(
          angle: angle,
          alignment: Alignment.bottomCenter, // pivot at the bottom
          child: Stack(
            children: [
              Positioned.fill(
                child: FlipCard(
                  key: widget.cardKey,
                  front: widget.card.term,
                  back: widget.card.definition,
                  backImageUrl: widget.card.imageUrl,
                  fontSize: 18,
                  radius: 36,
                ),
              ),

              // While dragging: dim the term/definition, coloured border
              if (strength > 0.05)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(36),
                        border: Border.all(
                          color: tint.withValues(alpha: strength),
                          width: 1.5,
                        ),
                        // Same colour as the card, so only the text fades —
                        // the card background itself never changes.
                        color: cardColor.withValues(alpha: 0.78 * strength),
                      ),
                    ),
                  ),
                ),

              // "Know" / "Still learning" in the centre — just text
              if (strength > 0.05)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Center(
                      child: Opacity(
                        opacity: strength,
                        child: Text(
                          knowing ? tr('Know') : tr('Still learning'),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: tint,
                            fontSize: 27,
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

// =====================================================================
// Small pieces
// =====================================================================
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
    final textColor = AppTheme.readable(Theme.of(context), color);
    final bubble = Container(
      constraints: const BoxConstraints(minWidth: 40),
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 1.5),
        color: color.withValues(alpha: 0.08),
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: Text(
          '$value',
          key: ValueKey(value),
          style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
        ),
      ),
    );
    final text = Flexible(
      child: Text(
        label,
        textAlign: alignEnd ? TextAlign.end : TextAlign.start,
        style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 12),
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