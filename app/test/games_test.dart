// The study games: cards that look alike, fast fingers, and Undo.
import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/models/pair_tile.dart';
import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/games/match_screen.dart';
import 'package:ilays_flutter/screens/games/speed_round_screen.dart';
import 'package:ilays_flutter/screens/games/study_games_screens.dart';
import 'package:ilays_flutter/screens/home/discover_screen.dart';
import 'package:ilays_flutter/screens/study/flashcards_study_screen.dart';
import 'package:ilays_flutter/services/offline_queue.dart';
import 'package:ilays_flutter/widgets/flip_card.dart';
import 'package:ilays_flutter/widgets/home_mini_flashcards_card.dart';
import 'package:ilays_flutter/widgets/home_quick_match_card.dart';
import 'package:ilays_flutter/widgets/home_quick_quiz_card.dart';

import 'helpers/fake_api.dart';

/// Cards 1, 2, 3… with these terms and definitions.
List<Flashcard> _cards(List<(String, String)> texts) => [
  for (final (i, (term, definition)) in texts.indexed)
    Flashcard(id: i + 1, term: term, definition: definition, position: i),
];

Widget _app(Widget screen) => ChangeNotifierProvider(
  create: (_) => UserProvider(),
  child: MaterialApp(
    onGenerateRoute: AppRoutes.onGenerateRoute,
    home: screen,
  ),
);

/// A phone, so all tiles are on the screen.
void _phone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(1200, 2600)
    ..devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

Future<void> _tap(WidgetTester tester, Finder finder, [int ms = 20]) async {
  await tester.tap(finder);
  await tester.pump(Duration(milliseconds: ms));
}

/// Closes the screen, so it reports its results.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 2));
}

final _api = FakeApi((_) => null);

void main() {
  setUp(() async {
    await setUpFakeApp();
    OfflineQueue.restartForTest();
    _api.calls.clear();
  });

  group('Match', () {
    testWidgets('two pairs right after each other', (tester) async {
      _phone(tester);
      Map<int, bool>? results;
      await _api.run(() async {
        await tester.pumpWidget(_app(MatchScreen(
          setId: 1,
          title: 'Set',
          cards: _cards([('t1', 'd1'), ('t2', 'd2'), ('t3', 'd3'), ('t4', 'd4')]),
          onResults: (r, _) => results = r,
        )));
        await _tap(tester, find.text('t1'));
        await _tap(tester, find.text('d1'), 150);
        await _tap(tester, find.text('t2'));
        await _tap(tester, find.text('d2'), 130);
        // The first pair is gone, the second still glows: it's done too.
        await _tap(tester, find.text('t2'), 300);
        await _tap(tester, find.text('t3'));
        await _tap(tester, find.text('d3'), 600);
        await _close(tester);
      });
      expect(results, {1: true, 2: true, 3: true});
    });

    testWidgets('cards with the same definition: either one is right', (tester) async {
      _phone(tester);
      Map<int, bool>? results;
      await _api.run(() async {
        await tester.pumpWidget(_app(MatchScreen(
          setId: 1,
          title: 'Set',
          cards: _cards([('cat', 'noun'), ('dog', 'noun'), ('run', 'verb'), ('red', 'colour')]),
          onResults: (r, _) => results = r,
        )));
        // Both terms with the first "noun" on the board: one of them is
        // the other card's tile.
        await _tap(tester, find.text('cat'));
        await _tap(tester, find.text('noun').first, 600);
        await _tap(tester, find.text('dog'));
        await _tap(tester, find.text('noun').hitTestable().last, 600);
        await _close(tester);
      });
      expect(results, {1: true, 2: true});
    });
  });

  testWidgets('the leaderboard of an older game comes late', (tester) async {
    _phone(tester);
    final first = Completer<Object?>();
    var games = 0;
    Map<String, dynamic> board(int rank) => {'scores': [], 'my_rank': rank, 'my_best_ms': 1, 'total': 50};
    final api = FakeApi((c) {
      if (!c.path.endsWith('match-scores')) return null;
      return ++games == 1 ? first.future : board(7);
    });
    Future<void> play() async {
      for (final n in ['1', '2']) {
        await _tap(tester, find.text('t$n'));
        await _tap(tester, find.text('d$n'), 600);
      }
      await tester.pump(const Duration(seconds: 1));
    }

    await api.run(() async {
      await tester.pumpWidget(_app(MatchScreen(
        setId: 1,
        title: 'Set',
        cards: _cards([('t1', 'd1'), ('t2', 'd2')]),
      )));
      await play();
      Navigator.of(tester.element(find.byType(Dialog))).pop();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await _tap(tester, find.text('Play again'), 500);
      await play();
      expect(find.text('#7'), findsOneWidget);

      first.complete(board(33));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('#7'), findsOneWidget);
      await _close(tester);
      await tester.pump(const Duration(minutes: 1));
    });
  });

  test('look-alike tiles (Match, Memory): any right pair, never a dead end', () {
    List<PairTile> board() => [
      for (final (id, term, definition) in [
        (1, 'bank', 'money'),
        (2, 'bank', 'river'),
        (3, 'coast', 'river'),
        (4, 'sun', 'star'),
      ]) ...[PairTile(id, term, true), PairTile(id, definition, false)],
    ];
    // Tiles: 0 bank, 1 money, 2 bank, 3 river, 4 coast, 5 river, 6 sun, 7 star.
    expect(PairTile.isPair(board(), 0, 1), isTrue);
    expect(PairTile.isPair(board(), 1, 2), isTrue, reason: 'the other bank');
    expect(PairTile.isPair(board(), 3, 4), isTrue, reason: 'the other river');
    expect(PairTile.isPair(board(), 0, 2), isFalse, reason: 'two terms');
    expect(PairTile.isPair(board(), 3, 5), isFalse, reason: 'two definitions');
    expect(PairTile.isPair(board(), 0, 7), isFalse);

    // Whatever is matched first, the rest can always be finished.
    void play(List<int> left, List<PairTile> tiles) {
      if (left.isEmpty) return;
      var moves = 0;
      for (final a in left) {
        for (final b in left) {
          if (a >= b) continue;
          final copy = [for (final t in tiles) PairTile(t.cardId, t.text, t.isTerm)];
          if (!PairTile.isPair(copy, a, b)) continue;
          expect(copy[a].cardId, copy[b].cardId);
          moves++;
          play([for (final i in left) if (i != a && i != b) i], copy);
        }
      }
      expect(moves, greaterThan(0), reason: 'stuck with $left');
    }

    play([for (var i = 0; i < 8; i++) i], board());
  });

  testWidgets('Speed Round never offers two right terms', (tester) async {
    _phone(tester);
    await _api.run(() async {
      await tester.pumpWidget(_app(SpeedRoundScreen(
        setId: 1,
        title: 'Set',
        cards: _cards([('big', 'not small'), ('large', 'not small'), ('red', 'colour'), ('sun', 'star')]),
      )));
      await tester.tap(find.byType(FilledButton).first);
      await tester.pump();
      for (var i = 0; i < 12; i++) {
        if (find.text('not small').evaluate().isNotEmpty) {
          final offered = [
            for (final t in ['big', 'large'])
              if (find.text(t).evaluate().isNotEmpty) t,
          ];
          expect(offered, hasLength(1));
        }
        // Any answer goes to the next question.
        await tester.tap(find.text('red').evaluate().isNotEmpty ? find.text('red') : find.text('sun'));
        await tester.pump(const Duration(milliseconds: 600));
      }
      await _close(tester);
    });
  });

  group('Test', () {
    /// Opens the test with only true/false questions.
    Future<void> open(WidgetTester tester, List<Flashcard> cards, QType type) async {
      TestSettings.last = TestSettings(types: {type});
      await tester.pumpWidget(_app(TestScreen(key: UniqueKey(), title: 'Set', cards: cards)));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton).last); // start
      await tester.pumpAndSettle();
    }

    testWidgets('another meaning of the same term is not a wrong answer', (tester) async {
      _phone(tester);
      final cards = _cards([('bank', 'money'), ('bank', 'river'), ('sun', 'star')]);
      for (var round = 0; round < 8; round++) {
        await open(tester, cards, QType.multipleChoice);
        if (find.text('bank').evaluate().isNotEmpty) {
          expect(
            find.text('money').evaluate().length + find.text('river').evaluate().length,
            1,
          );
        }
        await _close(tester);
      }
    });

    group('tapped twice before the screen changed', () {
      Future<void> twice(WidgetTester tester, String label) async {
        final at = tester.getCenter(find.text(label));
        await tester.tapAt(at);
        await tester.tapAt(at);
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
      }

      final cards = _cards([('one', '1'), ('two', '2'), ('three', '3')]);

      testWidgets('Continue goes one question further', (tester) async {
        _phone(tester);
        await open(tester, cards, QType.written);
        await twice(tester, "Don't know");
        await twice(tester, 'Continue');
        expect(find.text('Question 2'), findsOneWidget);
        await _close(tester);
      });

      testWidgets('"I was right" counts once', (tester) async {
        _phone(tester);
        await open(tester, cards, QType.written);
        await twice(tester, "Don't know");
        await twice(tester, 'I was right');
        expect(find.text('1'), findsOneWidget); // the score at the top
        await _close(tester);
      });

      testWidgets('"Don\'t know" is one missed card', (tester) async {
        _phone(tester);
        await open(tester, _cards([('one', '1')]), QType.written);
        await twice(tester, "Don't know");
        await twice(tester, 'See results');
        expect(find.text('one'), findsOneWidget);
        await _close(tester);
      });
    });

    test('typed answers: signs that change the meaning count', () {
      for (final (typed, right) in [
        ('  the CELL ', 'The cell.'),
        ('dont', "don't"),
        ('C++', 'c++'),
        ('1.5', '1.5'),
        ('1990-1995', '1990\u20131995'),
        ('?!', '?!'),
        ('50', '50%'),
      ]) {
        expect(sameAnswer(typed, right), isTrue, reason: '$typed / $right');
      }
      for (final (typed, right) in [
        ('C', 'C++'),
        ('C', 'C#'),
        ('15', '1.5'),
        ('5', '-5'),
        ('x1', 'x+1'),
        ('?', '!'),
        ('?', 'cell'),
      ]) {
        expect(sameAnswer(typed, right), isFalse, reason: '$typed / $right');
      }
    });
  });

  group('Flashcards', () {
    Future<void> swipe(WidgetTester tester, {required bool know}) async {
      await tester.drag(
        find.textContaining('term').last,
        Offset(know ? 300 : -300, 0),
        warnIfMissed: false,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('Undo takes the card off the cards studied', (tester) async {
      _phone(tester);
      await _api.run(() async {
        await tester.pumpWidget(_app(FlashcardsStudyScreen(
          setId: 7,
          title: 'Set',
          cards: _cards([for (var i = 1; i <= 5; i++) ('term $i', 'd$i')]),
          onResults: (_, _) {},
        )));
        for (var i = 0; i < 3; i++) {
          await swipe(tester, know: true);
        }
        await tester.tap(find.byTooltip('Undo'));
        await tester.pump();
        await swipe(tester, know: false);
        await _close(tester);
      });
      expect(_api.to('study-sessions').single.body['cards_count'], 3);
    });

    testWidgets('Undo in a second round keeps the first answer', (tester) async {
      _phone(tester);
      Map<int, bool>? results;
      await _api.run(() async {
        await tester.pumpWidget(_app(FlashcardsStudyScreen(
          setId: 7,
          title: 'Set',
          cards: _cards([('term 1', 'd1'), ('term 2', 'd2')]),
          onResults: (r, _) => results = r,
        )));
        await swipe(tester, know: false);
        await swipe(tester, know: false);
        await tester.tap(find.textContaining('Keep reviewing'));
        await tester.pump();
        await swipe(tester, know: true);
        await tester.tap(find.byTooltip('Undo'));
        await tester.pump();
        await _close(tester);
      });
      expect(results, {1: false, 2: false});
    });
  });

  testWidgets('quick match on home: two pairs right after each other', (tester) async {
    _phone(tester);
    final set = StudySet.fromJson({'id': 1, 'user_id': 2, 'title': 'Set'});
    final game = MatchGame(set, const [
      MatchPair(1, 't1', 'd1'),
      MatchPair(2, 't2', 'd2'),
      MatchPair(3, 't3', 'd3'),
    ]);
    await tester.pumpWidget(_app(Scaffold(body: QuickMatchCard(game: game, onOpenSet: () {}))));
    await tester.tap(find.byType(FilledButton).first);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await _tap(tester, find.text('t1').last);
    await _tap(tester, find.text('d1').last, 100);
    await _tap(tester, find.text('t2').last);
    await _tap(tester, find.text('d2').last, 30);
    // The first pair glows too, until it's gone: tapping it does nothing.
    await _tap(tester, find.text('t1').last, 400);
    await _tap(tester, find.text('t3').last);
    await _tap(tester, find.text('d3').last, 600);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('t3').hitTestable(), findsNothing, reason: 'all pairs are done');
    await _close(tester);
  });

  // Home refreshed: the same set comes back with other questions, pairs, cards.
  group('Home is refreshed during a round:', () {
    final set = StudySet.fromJson({'id': 1, 'user_id': 2, 'title': 'Set'});
    Future<void> show(WidgetTester t, Widget card) =>
        t.pumpWidget(_app(Scaffold(body: SingleChildScrollView(child: card))));

    testWidgets('quiz', (t) async {
      _phone(t);
      Widget card(List<String> prompts) => QuickQuizCard(
        quiz: QuickQuiz(set, [for (final p in prompts) QuizQuestion(p, ['yes', 'no'], 0)]),
        onOpenSet: () {},
      );
      Future<void> tap(Finder finder) async {
        await t.tap(finder.last);
        for (var i = 0; i < 12; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await show(t, card(['q1', 'q2']));
      await show(t, card(['q3', 'q4'])); // not begun yet: the new ones
      expect(find.text('q3'), findsOneWidget);
      await tap(find.text('yes'));
      await tap(find.byType(FilledButton));
      expect(find.text('q4'), findsOneWidget);

      await show(t, card(['q5'])); // was a crash
      expect(find.text('q4'), findsOneWidget);
      await tap(find.text('yes'));
      await tap(find.byType(FilledButton));
      await tap(find.byType(FilledButton)); // again
      expect(find.text('q5'), findsOneWidget);
    });

    testWidgets('match', (t) async {
      _phone(t);
      Widget card(int pairs) => QuickMatchCard(
        game: MatchGame(set, [for (var i = 1; i <= pairs; i++) MatchPair(i, 't$i', 'd$i')]),
        onOpenSet: () {},
      );
      await show(t, card(3));
      await _tap(t, find.byType(FilledButton).first, 400);
      await t.pump(const Duration(milliseconds: 400));
      await show(t, card(4));
      for (final i in [1, 2, 3]) {
        await _tap(t, find.text('t$i').last);
        await _tap(t, find.text('d$i').last, 600);
      }
      await t.pump(const Duration(seconds: 1));
      expect(find.text('t3').hitTestable(), findsNothing, reason: 'the game is over');
      expect(find.byType(FilledButton), findsOneWidget);
      await _close(t);
    });

    testWidgets('flashcards', (t) async {
      _phone(t);
      Widget card(List<Flashcard> cards) => MiniFlashcardsCard(
        deck: FlashDeck(set, cards),
        onResults: (_) {},
        onOpenSet: () {},
      );
      await show(t, card(_cards([('a', '1'), ('b', '2')])));
      for (final _ in [1, 2]) {
        await t.drag(find.byType(FlipCard).last, const Offset(-300, 0));
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
      }
      expect(find.text('Keep reviewing 2 terms'), findsOneWidget);
      await show(t, card([Flashcard(id: 9, term: 'z', definition: '9', position: 0)]));
      await _tap(t, find.text('Keep reviewing 2 terms'), 600);
      expect(find.text('1 / 2'), findsOneWidget);
      await _close(t);
    });
  });

  test('the quiz on Home never offers two right answers', () {
    final set = StudySet(
      id: 1,
      userId: 1,
      title: 'Set',
      visibleTo: 'everyone',
      editableBy: 'me',
      flashcardsCount: 5,
    );
    final cards = _cards([
      ('bank', 'money'),
      ('bank', 'river'),
      ('H2O', 'water'),
      ('biyo', 'water '),
      ('sun', 'star'),
    ]);
    for (var seed = 0; seed < 40; seed++) {
      for (final q in quizFrom(set, cards, const {}, Random(seed))!.questions) {
        final options = [for (final o in q.options) o.trim()];
        expect(options.toSet().length, options.length, reason: '$options');
        final right = {
          for (final c in cards)
            if (c.term == q.prompt) c.definition.trim(),
        };
        expect(options.where(right.contains).length, 1, reason: '${q.prompt}: $options');
        expect(right, contains(options[q.answer]));
      }
    }
  });
}
