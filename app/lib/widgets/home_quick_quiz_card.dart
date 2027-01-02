import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/app_logger.dart';
import '../l10n/l10n.dart';
import '../models/study_set.dart';
import 'auto_text.dart';
import 'dashed_border.dart';
import '../Utils/app_theme.dart';

/// "Quick quiz" on the Discover tab: 3 multiple-choice questions taken
/// from one flashcard set (data comes from GET /home → quick_quiz).
/// Styled like MiniFlashcardsCard: same shell, minimal header, thin bar.

/// Right-answer green (same as "Mastered" across the app; the theme has no
/// success colour). Wrong answers use the theme's error colour.
const _green = Color(0xFF18AE79);

/// Every colour comes from AppTheme, so the quiz restyles with the app.
class _QuizColors {
  final Color accent;
  final Color text, subtext;
  final Color border;
  final Color section;
  final Color panel;
  final Color wrong;

  const _QuizColors({
    required this.accent,
    required this.text,
    required this.subtext,
    required this.border,
    required this.section,
    required this.panel,
    required this.wrong,
  });

  static _QuizColors of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final section = theme.cardTheme.color ?? scheme.surface;
    final text = scheme.onSurface;

    return _QuizColors(
      accent: scheme.primary,
      text: text,
      subtext: theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant,
      border: theme.dividerTheme.color ?? scheme.outlineVariant,
      section: section,
      // Question panel: the card colour, slightly shaded so it stands out.
      panel: Color.alphaBlend(
        text.withValues(alpha: dark ? 0.06 : 0.035),
        section,
      ),
      wrong: scheme.error,
    );
  }
}

// =====================================================================
// Data
// =====================================================================
/// One multiple-choice question in the quick quiz.
class QuizQuestion {
  final String prompt;
  final List<String> options;
  final int answer;

  const QuizQuestion(this.prompt, this.options, this.answer);

  static QuizQuestion fromJson(Map<String, dynamic> m) => QuizQuestion(
    '${m['prompt'] ?? ''}',
    [for (final o in (m['options'] as List? ?? [])) '$o'],
    int.tryParse('${m['answer_index'] ?? 0}') ?? 0,
  );
}

/// "Quick quiz" card data: a set + 3 questions from it.
class QuickQuiz {
  final StudySet set;
  final List<QuizQuestion> questions;

  const QuickQuiz(this.set, this.questions);

  static QuickQuiz? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final qs = [
      for (final q in (m['questions'] as List? ?? []))
        QuizQuestion.fromJson(Map<String, dynamic>.from(q)),
    ].where((q) => q.options.length >= 2).toList();
    if (m['set'] == null || qs.isEmpty) return null;
    return QuickQuiz(
      StudySet.fromJson(Map<String, dynamic>.from(m['set'])),
      qs,
    );
  }
}

// =====================================================================
// Quick quiz card
// =====================================================================
class QuickQuizCard extends StatefulWidget {
  final QuickQuiz quiz;
  final VoidCallback onOpenSet;

  const QuickQuizCard({super.key, required this.quiz, required this.onOpenSet});

  @override
  State<QuickQuizCard> createState() => _QuickQuizCardState();
}

class _QuickQuizCardState extends State<QuickQuizCard> {
  static const _tag = 'QuickQuiz';

  int _index = 0;
  int? _picked;
  final List<bool> _results = []; // right/wrong per answered question
  bool _done = false;

  int get _score => _results.where((r) => r).length;

  late List<QuizQuestion> _qs = widget.quiz.questions;

  /// Home was refreshed. The same set can come with other questions: a round that
  /// is being played stays as it is, they are for the next one.
  @override
  void didUpdateWidget(QuickQuizCard old) {
    super.didUpdateWidget(old);
    if (_index == 0 && _picked == null) _qs = widget.quiz.questions;
  }

  QuizQuestion get _q => _qs[_index];

  bool get _pickedRight => _picked != null && _picked == _q.answer;

  void _pick(int i) {
    if (_picked != null) return;
    final right = i == _q.answer;
    right ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    AppLogger.i(
      'Quiz set ${widget.quiz.set.id} q${_index + 1}: '
      '${right ? "correct" : "wrong"}',
      _tag,
    );
    setState(() {
      _picked = i;
      _results.add(right);
    });
  }

  void _next() {
    setState(() {
      if (_index + 1 < _qs.length) {
        _index++;
        _picked = null;
      } else {
        _done = true;
        AppLogger.i(
          'Quiz set ${widget.quiz.set.id} done: $_score/${_qs.length}',
          _tag,
        );
      }
    });
  }

  void _restart() {
    AppLogger.i('Quiz set ${widget.quiz.set.id} restarted', _tag);
    setState(() {
      _qs = widget.quiz.questions;
      _index = 0;
      _picked = null;
      _results.clear();
      _done = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _QuizColors.of(context);

    // Same shell as MiniFlashcardsCard.
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: c.section,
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
              duration: const Duration(milliseconds: 450),
              // Old card on top so it flies off and uncovers the next one.
              layoutBuilder: (current, previous) => Stack(
                alignment: Alignment.topCenter,
                children: [?current, ...previous],
              ),
              transitionBuilder: (child, a) {
                final currentKey = _done
                    ? const ValueKey('result')
                    : ValueKey(_index);
                // Solid fill so the two cards don't show through.
                final card = ColoredBox(color: c.section, child: child);
                return child.key == currentKey
                    ? _CardIn(animation: a, child: card)
                    : _CardOut(
                        animation: a,
                        // Right answer flies right, wrong flies left.
                        toRight: _results.isNotEmpty && _results.last,
                        child: card,
                      );
              },
              child: _done
                  ? _result(c)
                  : KeyedSubtree(key: ValueKey(_index), child: _question(c)),
            ),
          ),
        ],
      ),
    );
  }

  /// Minimal header: set title and "1 / 3", like the flashcards card.
  Widget _top(_QuizColors c) {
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
                      widget.quiz.set.title,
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
          if (!_done) ...[
            const SizedBox(width: 8),
            Text(
              '${_index + 1} / ${_qs.length}',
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

  // ---- Progress bar + question + options + feedback ----
  Widget _question(_QuizColors c) {
    final q = _q;
    final last = _index + 1 == _qs.length;
    final answered = _index + (_picked == null ? 0 : 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Thin progress bar (same as flashcards)
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: answered / _qs.length),
            duration: const Duration(milliseconds: 250),
            builder: (_, v, _) => LinearProgressIndicator(
              value: v,
              minHeight: 4,
              color: c.accent,
              backgroundColor: c.text.withValues(alpha: 0.08),
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Prompt panel
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
          decoration: BoxDecoration(
            color: c.panel,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Text(
                tr('What does this mean?'),
                style: TextStyle(
                  color: c.subtext,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                q.prompt,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: c.text,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        for (var i = 0; i < q.options.length; i++) ...[
          _OptionTile(
            letter: String.fromCharCode(65 + i),
            text: q.options[i],
            state: _optionState(i),
            // Right answer after a wrong pick: dashed border.
            revealed: _picked != null && _picked != i && i == _q.answer,
            onTap: () => _pick(i),
          ),
          const SizedBox(height: 10),
        ],

        // Feedback + next
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: _picked == null
              ? const SizedBox(key: ValueKey('none'))
              : Column(
                  key: const ValueKey('feedback'),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 2),
                    _FeedbackBar(
                      right: _pickedRight,
                      answerLetter: String.fromCharCode(65 + q.answer),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: _next,
                        style: FilledButton.styleFrom(
                          backgroundColor: c.accent,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: AutoText(
                          last ? tr('See result') : tr('Next question'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  _OptionState _optionState(int i) {
    if (_picked == null) return _OptionState.idle;
    if (i == _q.answer) return _OptionState.correct;
    if (i == _picked) return _OptionState.wrong;
    return _OptionState.dimmed;
  }

  // ---- Final score: same layout as the flashcards summary ----
  Widget _result(_QuizColors c) {
    final total = _qs.length;
    final wrong = total - _score;
    final pct = total == 0 ? 0.0 : _score / total;
    final perfect = _score == total;
    final (title, msg) = perfect
        ? (tr('Perfect score! 🎉'), tr('You really know this set.'))
        : _score == 0
        ? (tr('Keep going!'), tr('Practice makes it stick.'))
        : (tr('Nice work!'), tr('Study the set to master the rest.'));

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
                          color: _green,
                          backgroundColor: c.wrong.withValues(alpha: 0.2),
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
                    _SummaryRow(label: tr('Correct'), value: _score, color: _green),
                    const SizedBox(height: 10),
                    _SummaryRow(label: tr('Wrong'), value: wrong, color: c.wrong),
                    const SizedBox(height: 10),
                    _SummaryRow(
                      label: tr('Questions'),
                      value: total,
                      color: c.subtext,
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
            onPressed: _restart,
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: AutoText(
              tr('Try again'),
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

// =====================================================================
// Pieces
// =====================================================================
enum _OptionState { idle, correct, wrong, dimmed }

/// One answer button: letter badge + text; green/red after a pick,
/// with a small press-down effect.
class _OptionTile extends StatefulWidget {
  final String letter;
  final String text;
  final _OptionState state;
  final VoidCallback onTap;

  /// Right answer you didn't pick: dashed green border instead of solid.
  final bool revealed;

  const _OptionTile({
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
    this.revealed = false,
  });

  @override
  State<_OptionTile> createState() => _OptionTileState();
}

class _OptionTileState extends State<_OptionTile> {
  bool _pressed = false;

  bool get _idle => widget.state == _OptionState.idle;

  void _setPressed(bool v) {
    if (_idle && v != _pressed) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final c = _QuizColors.of(context);

    final (Color border, Color bg, Color fg) = switch (widget.state) {
      _OptionState.correct => (_green, _green.withValues(alpha: 0.12), _green),
      _OptionState.wrong => (c.wrong, c.wrong.withValues(alpha: 0.12), c.wrong),
      _OptionState.dimmed => (
        c.border.withValues(alpha: 0.6),
        Colors.transparent,
        c.subtext.withValues(alpha: 0.7),
      ),
      _OptionState.idle => (c.border, c.section, c.text),
    };

    final Widget badge = switch (widget.state) {
      _OptionState.correct => const Icon(
        Icons.check_rounded,
        color: Colors.white,
        size: 18,
      ),
      _OptionState.wrong => const Icon(
        Icons.close_rounded,
        color: Colors.white,
        size: 18,
      ),
      _ => Text(
        widget.letter,
        style: TextStyle(
          color: widget.state == _OptionState.idle ? AppTheme.accentText(context) : fg,
          fontSize: 14,
          fontWeight: FontWeight.w900,
        ),
      ),
    };
    final badgeBg = switch (widget.state) {
      _OptionState.correct => _green,
      _OptionState.wrong => c.wrong,
      _OptionState.idle => c.accent.withValues(alpha: 0.12),
      _OptionState.dimmed => c.border.withValues(alpha: 0.5),
    };

    return AnimatedScale(
      scale: _pressed ? 0.97 : 1,
      duration: const Duration(milliseconds: 100),
      child: DashedBorder(
        enabled: widget.revealed,
        color: border,
        child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.revealed ? Colors.transparent : border,
            width: widget.state == _OptionState.idle ? 1.5 : 2,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: _idle ? widget.onTap : null,
            onTapDown: (_) => _setPressed(true),
            onTapUp: (_) => _setPressed(false),
            onTapCancel: () => _setPressed(false),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: badgeBg,
                    ),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      transitionBuilder: (child, anim) =>
                          ScaleTransition(scale: anim, child: child),
                      child: KeyedSubtree(
                        key: ValueKey(widget.state),
                        child: badge,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.text,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontSize: 17.5,
                        fontWeight: FontWeight.w400,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      )
    );
  }
}

/// "Correct!" / "Not quite — the answer is B" strip after a pick.
class _FeedbackBar extends StatelessWidget {
  final bool right;
  final String answerLetter;

  const _FeedbackBar({required this.right, required this.answerLetter});

  @override
  Widget build(BuildContext context) {
    final color = right ? _green : Theme.of(context).colorScheme.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            right ? Icons.check_circle_rounded : Icons.lightbulb_rounded,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              right
                  ? tr('Correct! Nice one.')
                  : trf('Not quite. The answer is {0}.', [answerLetter]),
              style: TextStyle(
                color: color,
                fontSize: 14.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dot + label + count, same as the flashcards summary.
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

// =====================================================================
// Card transitions between questions
// =====================================================================

/// Next question rises from behind like the next card in a deck.
class _CardIn extends StatelessWidget {
  final Animation<double> animation;
  final Widget child;

  const _CardIn({required this.animation, required this.child});

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: const Interval(0.25, 1, curve: Curves.easeOutBack),
    );
    return FadeTransition(
      opacity: CurvedAnimation(
        parent: animation,
        curve: const Interval(0.25, 0.7, curve: Curves.easeOut),
      ),
      child: ScaleTransition(
        scale: Tween(begin: 0.9, end: 1.0).animate(curved),
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.04),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      ),
    );
  }
}

/// Answered question gets thrown off to the side with a tilt.
/// [animation] runs 1 → 0 while it leaves.
class _CardOut extends StatelessWidget {
  final Animation<double> animation;
  final bool toRight;
  final Widget child;

  const _CardOut({
    required this.animation,
    required this.toRight,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dir = toRight ? 1.0 : -1.0;

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        child: child,
        builder: (_, c) {
          // 0 = in place, 1 = gone.
          final t = Curves.easeInCubic.transform(1 - animation.value);
          return Opacity(
            opacity: (1 - t * 0.8).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(dir * t * width * 1.15, t * 40),
              child: Transform.rotate(
                angle: dir * t * 0.22,
                alignment: Alignment.bottomCenter,
                child: c,
              ),
            ),
          );
        },
      ),
    );
  }
}
