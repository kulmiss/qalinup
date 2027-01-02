import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../dialogs/quit_game_dialog.dart';
import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/celebrate.dart';
import '../../widgets/one_time_hint.dart';
import '../../widgets/scroll_when_small.dart';

const _indigo = Color(0xFF4255FF);
const _green = Color(0xFF18AE79);
const _red = Color(0xFFFF4D67);

/// One round: a term shown with a definition that's either its own or not.
class _Question {
  final Flashcard card;
  final String shown;
  final bool isTrue;

  const _Question(this.card, this.shown, this.isTrue);
}

class TrueFalseScreen extends StatefulWidget {
  final String title;
  final List<Flashcard> cards;

  /// {cardId: answeredRight}, sent when you leave (all rounds).
  final void Function(Map<int, bool> results, bool finished)? onResults;

  const TrueFalseScreen({
    super.key,
    required this.title,
    required this.cards,
    this.onResults,
  });

  @override
  State<TrueFalseScreen> createState() => _TrueFalseScreenState();
}

class _TrueFalseScreenState extends State<TrueFalseScreen> {
  static const _rounds = 10;

  final _rng = Random();
  late List<_Question> _questions;
  int _index = 0;
  int _score = 0;
  bool? _lastRight; // feedback colour while it shows
  final _results = <int, bool>{};

  /// Every answer across rounds (latest wins), reported on leave.
  final _allResults = <int, bool>{};

  bool get _done => _index >= _questions.length;

  /// Played to the end at least once (unlocks nothing, but marks the
  /// mode as played; leaving early doesn't).
  bool _completedOnce = false;

  @override
  void initState() {
    super.initState();
    _build();
  }

  @override
  void dispose() {
    // Partial rounds count too, like Test and Flashcards.
    if (_allResults.isNotEmpty) {
      widget.onResults?.call(Map.of(_allResults), _completedOnce);
    }
    super.dispose();
  }

  /// Up to 10 cards; half get their own definition, half get another one.
  void _build() {
    final cards = [...widget.cards]..shuffle(_rng);
    _questions = [for (final c in cards.take(_rounds)) _questionFor(c)];
    _index = 0;
    _score = 0;
    _lastRight = null;
    _results.clear();
  }

  _Question _questionFor(Flashcard card) {
    // Wrong options: other cards with a different term AND definition,
    // so a "False" question is always really false.
    final others = widget.cards
        .where(
          (o) =>
              o.id != card.id &&
              o.definition.trim() != card.definition.trim() &&
              o.term.trim() != card.term.trim(),
        )
        .toList();
    final showTrue = others.isEmpty || _rng.nextBool();
    final shown = showTrue
        ? card.definition
        : others[_rng.nextInt(others.length)].definition;
    return _Question(card, shown, showTrue);
  }

  Future<void> _answer(bool saidTrue) async {
    if (_done || _lastRight != null) return;
    final q = _questions[_index];
    final right = saidTrue == q.isTrue;

    right ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _lastRight = right;
      if (right) _score++;
      _results[q.card.id] = right;
      _allResults[q.card.id] = right;
    });

    await Future.delayed(const Duration(milliseconds: 650));
    if (!mounted) return;

    setState(() {
      _lastRight = null;
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Reached the end at least once: counts as a finished game.
    if (_done) _completedOnce = true;
    final theme = Theme.of(context);

    return PopScope(
      // Mid-game back asks before leaving.
      canPop: !(_index > 0 && !_done),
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
          id: 'game_true_false',
          message: tr('Does the definition match the term? Tap True or False.'),
          child: AutoText(widget.title),
        ),
        actions: [
          if (!_done)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${_index + 1} / ${_questions.length}',
                  // White: the app bar is blue or navy.
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: _done
              // Confetti for a score of 50% or more.
              ? CelebrateOnShow(
                  enabled: _questions.isNotEmpty && _score / _questions.length >= 0.5,
                  child: _summary(theme),
                )
              : _question(theme),
        ),
      ),
    ));
  }

  // ------------------------------------------------------------ question

  Widget _question(ThemeData theme) {
    final q = _questions[_index];
    final text = theme.colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);
    final card = theme.cardTheme.color ?? theme.colorScheme.surface;
    final border = theme.dividerTheme.color ?? theme.colorScheme.outlineVariant;
    final tone = _lastRight == null ? null : (_lastRight! ? _green : _red);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Progress
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: _index / _questions.length,
            minHeight: 5,
            color: _indigo,
            backgroundColor: text.withValues(alpha: 0.08),
          ),
        ),
        const SizedBox(height: 20),

        // Card
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: tone?.withValues(alpha: 0.12) ?? card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: tone ?? border, width: 2),
            ),
            child: LayoutBuilder(
              builder: (_, box) => SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  // Centered when short, scrollable when long.
                  constraints: BoxConstraints(minHeight: box.maxHeight - 48),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        tr('TERM'),
                        style: TextStyle(
                          color: sub,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q.card.term,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: text,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Divider(color: border),
                      const SizedBox(height: 18),
                      Text(
                        tr('DEFINITION'),
                        style: TextStyle(
                          color: sub,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        q.shown,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: text,
                          fontSize: 18,
                          height: 1.35,
                        ),
                      ),
                      if (_lastRight != null) ...[
                        const SizedBox(height: 20),
                        Icon(
                          _lastRight!
                              ? Icons.check_circle_rounded
                              : Icons.cancel_rounded,
                          color: tone,
                          size: 40,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          tr('Does this definition match the term?'),
          textAlign: TextAlign.center,
          style: TextStyle(color: sub, fontSize: 13),
        ),
        const SizedBox(height: 14),

        // Buttons
        Row(
          children: [
            Expanded(
              child: _AnswerButton(
                label: tr('False'),
                icon: Icons.close_rounded,
                color: _red,
                onTap: () => _answer(false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _AnswerButton(
                label: tr('True'),
                icon: Icons.check_rounded,
                color: _green,
                onTap: () => _answer(true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------ summary

  Widget _summary(ThemeData theme) {
    final text = theme.colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);
    final total = _questions.length;
    final pct = total == 0 ? 0.0 : _score / total;
    final title = pct == 1
        ? tr('Perfect! 🎉')
        : pct >= 0.7
        ? tr('Great job!')
        : tr('Keep practicing!');

    return ScrollWhenSmall(child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 140,
          height: 140,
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
                    strokeWidth: 12,
                    strokeCap: StrokeCap.round,
                    color: _green,
                    backgroundColor: _red.withValues(alpha: 0.2),
                  ),
                ),
              ),
              Text(
                '$_score/$total',
                style: TextStyle(
                  color: text,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          style: TextStyle(
            color: text,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          trf('You answered {0} of {1} correctly.', [_score, total]),
          style: TextStyle(color: sub, fontSize: 15),
        ),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 54,
          child: FilledButton(
            onPressed: () => setState(_build),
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

class _AnswerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _AnswerButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: FilledButton.icon(
        onPressed: onTap,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: Icon(icon, size: 24),
        label: AutoText(
          label,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
