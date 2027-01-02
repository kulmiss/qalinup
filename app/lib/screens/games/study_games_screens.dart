import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Utils/app_routes.dart';
import '../../dialogs/quit_game_dialog.dart';
import '../../l10n/l10n.dart';
import '../../models/study_set.dart';
import '../../services/offline_queue.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/celebrate.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/keeps_round.dart';
import '../../widgets/one_time_hint.dart';
import '../../widgets/study_set_widgets.dart';
import 'test_options_screen.dart';
import '../../widgets/dashed_border.dart';
import '../../widgets/auto_text.dart';
import '../../Utils/app_theme.dart';

// Files that imported these from here keep working.
export 'test_options_screen.dart' show QType, TestSettings;

const _wrongRed = Color(0xFFFF4D67);

/// Is a typed answer the same as the right one? Capitals, spaces and
/// punctuation don't matter, but signs that change the meaning do:
/// "C++" isn't "C", "1.5" isn't "15" and "-5" isn't "5".
bool sameAnswer(String typed, String right) {
  String plain(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  String clean(String s) => plain(s)
      .replaceAll('\u2212', '-') // the real minus sign
      .replaceAllMapped(
        RegExp(
          r'(?<=\p{N})[.,](?=\p{N})' // 1.5
          r'|(?<![\p{L}\p{N}])-(?=\p{N})' // -5
          r'|(?<=[\p{L}\p{N}])#' // C#
          r'|[+*/=<>^]'
          r'|([^\p{L}\p{N}\s])',
          unicode: true,
        ),
        (m) => m[1] == null ? m[0]! : '',
      )
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (plain(typed) == plain(right)) return true;
  final answer = clean(typed);
  // Only signs left out ("?" for "!"): that's no answer.
  return answer.isNotEmpty && answer == clean(right);
}

// =====================================================================
// Test: multiple choice, true/false and written questions.
// =====================================================================
class TestScreen extends StatefulWidget {
  final String title;
  final List<Flashcard> cards;

  /// cardId -> answered right. Sent when you leave.
  final void Function(Map<int, bool> results, bool finished)? onResults;

  /// What [onResults] would save, for a test that is still open.
  final List<StudyItem> Function(Map<int, bool> results, bool finished)? roundItems;

  const TestScreen({
    super.key,
    required this.title,
    required this.cards,
    this.onResults,
    this.roundItems,
  });

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _Question {
  final Flashcard card;
  final QType type;

  /// Multiple choice: the 4 definitions.
  final List<String> options;

  /// True/false: the definition shown, and whether it's the right one.
  final String shown;
  final bool isTrue;

  const _Question(
    this.card,
    this.type, {
    this.options = const [],
    this.shown = '',
    this.isTrue = true,
  });
}

class _TestScreenState extends State<TestScreen> with KeepsRound {
  @override
  List<StudyItem> get openRound => _results.isEmpty
      ? const []
      : widget.roundItems?.call(_results, _completedOnce) ?? const [];

  TestSettings _settings = TestSettings.last;
  List<_Question> _qs = [];
  int _i = 0;
  int _round = 0;
  bool _done = false;

  /// Played to the end at least once (unlocks nothing, but marks the
  /// mode as played; leaving early doesn't).
  bool _completedOnce = false;
  int _correct = 0;
  final Map<int, bool> _results = {};
  final List<Flashcard> _missed = [];

  /// Answer state for the current question.
  bool _answered = false;
  bool _right = false;
  int? _picked; // multiple choice index; TF: 0 = True, 1 = False
  final _written = TextEditingController();

  @override
  void initState() {
    super.initState();
    _start();
    // Show options first, like Quizlet.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _openSettings(first: true),
    );
  }

  @override
  void dispose() {
    _written.dispose();
    if (_results.isNotEmpty) {
      widget.onResults?.call(Map.of(_results), _completedOnce);
    }
    super.dispose();
  }

  /// [first]: closing the options before the test started leaves the test.
  Future<void> _openSettings({bool first = false}) async {
    final s = await AppRoutes.openTestOptions(
      context,
      current: _settings,
      maxQuestions: widget.cards.length,
    );
    if (!mounted) return;
    if (s == null) {
      if (first) Navigator.pop(context);
      return;
    }
    TestSettings.last = s;
    _settings = s;
    _start();
  }

  /// Wrong answers for [c]. Not the other definitions of the same term:
  /// those are right too.
  List<String> _otherDefs(Flashcard c) =>
      widget.cards
          .where((o) => o.term.trim() != c.term.trim())
          .map((o) => o.definition)
          .where((d) => d.trim() != c.definition.trim())
          .toSet()
          .toList()
        ..shuffle();

  void _start() {
    final types = _settings.types.toList();
    final cards = ([
      ...widget.cards,
    ]..shuffle()).take(
      math.min(_settings.count ?? widget.cards.length, kMaxTestQuestions),
    ).toList();
    final rnd = math.Random();

    _qs = [
      for (var n = 0; n < cards.length; n++)
        () {
          final c = cards[n];
          final others = _otherDefs(c);
          var type = types[n % types.length];
          // Need wrong answers for MC/TF; fall back to written.
          if (others.isEmpty && type != QType.written) type = QType.written;
          return switch (type) {
            QType.multipleChoice => _Question(
              c,
              type,
              options: [c.definition, ...others.take(3)]..shuffle(),
            ),
            QType.trueFalse => () {
              final isTrue = rnd.nextBool();
              return _Question(
                c,
                type,
                shown: isTrue ? c.definition : others.first,
                isTrue: isTrue,
              );
            }(),
            QType.written => _Question(c, type),
          };
        }(),
    ]..shuffle();

    _written.clear();
    setState(() {
      _i = 0;
      _round++;
      _done = false;
      _correct = 0;
      _missed.clear();
      _answered = false;
      _picked = null;
    });
  }

  void _grade(bool right) {
    if (_answered) return; // tapped twice
    final q = _qs[_i];
    right ? HapticFeedback.lightImpact() : HapticFeedback.heavyImpact();
    setState(() {
      _answered = true;
      _right = right;
      if (right) {
        _correct++;
      } else {
        _missed.add(q.card);
      }
      _results[q.card.id] = right;
    });
  }

  void _pickOption(int j) {
    if (_answered) return;
    final q = _qs[_i];
    _picked = j;
    _grade(q.options[j] == q.card.definition);
  }

  void _pickTrueFalse(bool saidTrue) {
    if (_answered) return;
    _picked = saidTrue ? 0 : 1;
    _grade(saidTrue == _qs[_i].isTrue);
  }

  void _checkWritten() {
    if (_answered || _written.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    _grade(sameAnswer(_written.text, _qs[_i].card.definition));
  }

  /// Written: "I was right" — count a near-miss as correct.
  void _override() {
    if (_right) return; // tapped twice
    final q = _qs[_i];
    setState(() {
      _right = true;
      _correct++;
      _missed.remove(q.card);
      _results[q.card.id] = true;
    });
  }

  void _next() {
    if (!_answered) return; // tapped twice: don't skip a question
    if (_i == _qs.length - 1) {
      _completedOnce = true;
      setState(() => _done = true);
      return;
    }
    _written.clear();
    setState(() {
      _i++;
      _answered = false;
      _picked = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;

    return PopScope(
      // Mid-game back asks before leaving.
      canPop: !((_i > 0 || _answered) && !_done),
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final leave = await confirmQuitGame(context);
        if (leave && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
      // Banner on the results only, never while playing.
      bottomNavigationBar: _done ? const BannerAdBox() : null,
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: OneTimeHint(
          id: 'game_test',
          message: tr("Pick the right answer for each question. You'll see your score at the end."),
          child: AutoText(
            _done ? tr('Results') : tr('Test'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
        trailing: [
          if (!_done)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: _Pill(
                icon: Icons.check_rounded,
                text: '$_correct',
                color: masteredGreen,
              ),
            ),
          AppBarCircularButton(
            icon: Icons.tune_rounded,
            iconSize: 20,
            tooltip: tr('Test options'),
            onPressed: _openSettings,
          ),
        ],
      ),
      body: SafeArea(
        child: _done
            // Confetti for a score of 50% or more.
            ? CelebrateOnShow(
                enabled: _qs.isNotEmpty && _correct / _qs.length >= 0.5,
                child: _result(theme),
              )
            : _question(theme),
      ),
    ));
  }

  Widget _question(ThemeData theme) {
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);
    final q = _qs[_i];

    return Column(
      children: [
        // ---- Progress ----
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
          child: Row(
            children: [
              Text(
                trf('Question {0}', [_i + 1]),
                style: TextStyle(
                  color: scheme.onSurface,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                trf(' of {0}', [_qs.length]),
                style: TextStyle(color: subtext, fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: (_i + (_answered ? 1 : 0)) / _qs.length),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (_, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 8,
                      color: scheme.primary,
                      backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // ---- Question (slides in) ----
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 450),
            // Old card on top so it flies off and uncovers the next one.
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topCenter,
              children: [?current, ...previous],
            ),
            transitionBuilder: (child, a) =>
                child.key == ValueKey('$_round-$_i')
                ? _CardIn(animation: a, child: child)
                : _CardOut(
                    animation: a,
                    // Right answer flies right, wrong flies left.
                    toRight: _right,
                    child: child,
                  ),
            child: ListView(
              key: ValueKey('$_round-$_i'),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                _TermCard(term: q.card.term, type: q.type, imageUrl: q.card.imageUrl),
                const SizedBox(height: 22),
                ...switch (q.type) {
                  QType.multipleChoice => _multipleChoice(q, subtext),
                  QType.trueFalse => _trueFalse(q, theme),
                  QType.written => _writtenInput(q, theme),
                },
              ],
            ),
          ),
        ),

        // ---- Feedback + Continue ----
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          child: !_answered
              ? const SizedBox(width: double.infinity)
              : _FeedbackBar(
                  right: _right,
                  last: _i == _qs.length - 1,
                  onNext: _next,
                  onOverride: q.type == QType.written && !_right
                      ? _override
                      : null,
                ),
        ),
      ],
    );
  }

  _OptState _stateFor(bool isCorrectOption, bool isPicked) => !_answered
      ? _OptState.idle
      : isCorrectOption
      ? _OptState.right
      : isPicked
      ? _OptState.wrong
      : _OptState.faded;

  /// The right answer shown after a wrong pick: gets a dashed border.
  bool _isReveal(bool isCorrectOption, bool isPicked) =>
      _answered && isCorrectOption && !isPicked;

  List<Widget> _hint(String text, Color color) => [
    Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    ),
  ];

  List<Widget> _multipleChoice(_Question q, Color subtext) => [
    ..._hint(tr('Choose the matching definition'), subtext),
    for (var j = 0; j < q.options.length; j++)
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: _OptionTile(
          letter: String.fromCharCode(65 + j),
          text: q.options[j],
          state: _stateFor(q.options[j] == q.card.definition, j == _picked),
          revealed: _isReveal(q.options[j] == q.card.definition, j == _picked),
          onTap: () => _pickOption(j),
        ),
      ),
  ];

  List<Widget> _trueFalse(_Question q, ThemeData theme) {
    final subtext = subtextOf(theme);
    return [
      ..._hint(tr('Is this the right definition?'), subtext),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: theme.colorScheme.primary.withValues(alpha: 0.25),
            width: 1.5,
          ),
        ),
        child: Text(
          q.shown,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontSize: 17,
            fontWeight: FontWeight.w700,
            height: 1.4,
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          Expanded(
            child: _OptionTile(
              letter: 'T',
              text: tr('True'),
              state: _stateFor(q.isTrue, _picked == 0),
              revealed: _isReveal(q.isTrue, _picked == 0),
              onTap: () => _pickTrueFalse(true),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _OptionTile(
              letter: 'F',
              text: tr('False'),
              state: _stateFor(!q.isTrue, _picked == 1),
              revealed: _isReveal(!q.isTrue, _picked == 1),
              onTap: () => _pickTrueFalse(false),
            ),
          ),
        ],
      ),
      if (_answered && !q.isTrue) ...[
        const SizedBox(height: 14),
        _AnswerReveal(label: tr('Right definition'), text: q.card.definition),
      ],
    ];
  }

  List<Widget> _writtenInput(_Question q, ThemeData theme) {
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);
    final color = !_answered
        ? scheme.primary
        : _right
        ? masteredGreen
        : _wrongRed;

    return [
      ..._hint(tr('Type the definition'), subtext),
      TextField(
        controller: _written,
        enabled: !_answered,
        autofocus: true,
        minLines: 2,
        maxLines: 5,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _checkWritten(),
        onChanged: (_) => setState(() {}),
        style: TextStyle(
          color: scheme.onSurface,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: tr('Your answer…'),
          filled: true,
          fillColor: _answered
              ? color.withValues(alpha: 0.08)
              : cardColorOf(theme),
          contentPadding: const EdgeInsets.all(16),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: borderOf(theme), width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: color, width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide(color: color, width: 2),
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (!_answered)
        Row(
          children: [
            TextButton(
              onPressed: () => _grade(false), // "Don't know"
              child: AutoText(tr("Don't know")),
            ),
            const Spacer(),
            FilledButton(
              onPressed: _written.text.trim().isEmpty ? null : _checkWritten,
              style: FilledButton.styleFrom(
                minimumSize: const Size(120, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: AutoText(
                tr('Check'),
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        )
      else if (!_right)
        _AnswerReveal(label: tr('Right answer'), text: q.card.definition),
    ];
  }

  Widget _result(ThemeData theme) {
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);
    final border = borderOf(theme);
    final total = _qs.length;
    final pct = total == 0 ? 0.0 : _correct / total;
    final color = pct >= 0.8
        ? masteredGreen
        : pct >= 0.5
        ? learningOrange
        : _wrongRed;
    final headline = pct == 1
        ? tr('Perfect score! 🎉')
        : pct >= 0.8
        ? tr('Great job! 💪')
        : pct >= 0.5
        ? tr('Getting there!')
        : tr('Keep practising');

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            children: [
              Center(
                child: SizedBox(
                  width: 170,
                  height: 170,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.expand(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: pct),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeOutCubic,
                          builder: (_, v, _) => CircularProgressIndicator(
                            value: v,
                            strokeWidth: 14,
                            strokeCap: StrokeCap.round,
                            color: color,
                            backgroundColor: scheme.onSurface.withValues(
                              alpha: 0.08,
                            ),
                          ),
                        ),
                      ),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${(pct * 100).round()}%',
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 40,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            tr('score'),
                            style: TextStyle(
                              color: subtext,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                headline,
                textAlign: TextAlign.center,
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
                      icon: Icons.check_circle_rounded,
                      color: masteredGreen,
                      value: '$_correct',
                      label: tr('Correct'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatBox(
                      icon: Icons.cancel_rounded,
                      color: _wrongRed,
                      value: '${total - _correct}',
                      label: tr('Wrong'),
                    ),
                  ),
                ],
              ),
              if (_missed.isNotEmpty) ...[
                const SizedBox(height: 26),
                Text(
                  tr('Review your mistakes'),
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                for (final c in _missed)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: cardColorOf(theme),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(width: 5, color: _wrongRed),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.term,
                                    style: TextStyle(
                                      color: scheme.onSurface,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Icon(
                                        Icons.check_rounded,
                                        size: 18,
                                        color: masteredGreen,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          c.definition,
                                          style: TextStyle(
                                            color: subtext,
                                            height: 1.35,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
        _BottomButtons(
          mainLabel: tr('New test'),
          onMain: _start,
          onDone: () => Navigator.pop(context),
        ),
      ],
    );
  }
}

/// Green box showing the right answer after a miss.
class _AnswerReveal extends StatelessWidget {
  final String label;
  final String text;

  const _AnswerReveal({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: masteredGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: masteredGreen, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: masteredGreen,
              fontSize: 11,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// Big term card with a "TERM" label.
class _TermCard extends StatelessWidget {
  final String term;
  final QType type;

  /// The card's picture, shown under the term as a clue.
  final String? imageUrl;

  const _TermCard({required this.term, required this.type, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      constraints: const BoxConstraints(minHeight: 170),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: cardColorOf(theme),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderOf(theme), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tr('TERM'),
                  style: TextStyle(
                    color: AppTheme.accentText(context),
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const Spacer(),
              Icon(type.icon, size: 16, color: subtextOf(theme)),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  tr(type.label),
                  style: TextStyle(
                    color: subtextOf(theme),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            term,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 26,
              fontWeight: FontWeight.w900,
              height: 1.25,
            ),
          ),
          if (imageUrl != null) ...[
            const SizedBox(height: 16),
            // Big enough to read, small enough to keep the answers in view.
            Center(
              child: CardImage(
                url: imageUrl!,
                height: 180,
                fit: BoxFit.contain,
                radius: 14,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom panel after answering: green "Correct!" or red "Not quite".
class _FeedbackBar extends StatelessWidget {
  final bool right;
  final bool last;
  final VoidCallback onNext;

  /// Written questions: count a near-miss as right.
  final VoidCallback? onOverride;

  const _FeedbackBar({
    required this.right,
    required this.last,
    required this.onNext,
    this.onOverride,
  });

  @override
  Widget build(BuildContext context) {
    final color = right ? masteredGreen : _wrongRed;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                right ? Icons.check_circle_rounded : Icons.cancel_rounded,
                color: color,
                size: 28,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  right
                      ? tr('Correct! Nice one.')
                      : tr('Not quite — see the right answer'),
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (onOverride != null)
                TextButton(
                  onPressed: onOverride,
                  style: TextButton.styleFrom(foregroundColor: color),
                  child: AutoText(
                    tr('I was right'),
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: onNext,
              style: FilledButton.styleFrom(
                backgroundColor: color,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: AutoText(
                last ? tr('See results') : tr('Continue'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _OptState { idle, right, wrong, faded }

/// Answer row with a lettered badge (A, B, C, D).
class _OptionTile extends StatelessWidget {
  final String letter;
  final String text;
  final _OptState state;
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final marked = state == _OptState.right || state == _OptState.wrong;
    final color = switch (state) {
      _OptState.right => masteredGreen,
      _OptState.wrong => _wrongRed,
      _ => borderOf(theme),
    };

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 200),
      opacity: state == _OptState.faded ? 0.45 : 1,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 200),
        scale: state == _OptState.right ? 1.02 : 1,
        child: Material(
          color: marked ? color.withValues(alpha: 0.1) : cardColorOf(theme),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: DashedBorder(
              enabled: revealed,
              color: color,
              child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: revealed ? Colors.transparent : color,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: marked
                          ? color
                          : scheme.onSurface.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                    child: marked
                        ? Icon(
                            state == _OptState.right
                                ? Icons.check_rounded
                                : Icons.close_rounded,
                            color: Colors.white,
                            size: 18,
                          )
                        : Text(
                            letter,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      text,
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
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
      ),
    );
  }
}

/// "Done" + big main action, side by side.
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
                child: AutoText(
                  tr('Done'),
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

/// Small tinted pill: icon + text (score, timer).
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
    child: FittedBox(
      fit: BoxFit.scaleDown,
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
    ),
  );
}

/// Result tile: icon, big value, label.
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
        borderRadius: BorderRadius.circular(16),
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
