// Smart review: reading the server's answer, the review screen's states,
// saving a round, and the card on home.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/screens/study/flashcards_study_screen.dart';
import 'package:ilays_flutter/screens/study/review_screen.dart';
import 'package:ilays_flutter/services/offline_queue.dart';
import 'package:ilays_flutter/services/review_service.dart';
import 'package:ilays_flutter/widgets/today_card.dart';

import 'helpers/fake_api.dart';

Map<String, dynamic> _card(int id, int setId) => {
  'id': id,
  'term': 'term $id',
  'definition': 'def $id',
  'image_path': null,
  'position': 0,
  'study_set_id': setId,
  'set_title': 'Set $setId',
};

/// Opens the review from a page, so it can be closed again.
Future<void> _open(WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => const ReviewScreen()),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _swipe(WidgetTester tester, {required bool know}) async {
  await tester.drag(
    find.textContaining('term').last,
    Offset(know ? 300 : -300, 0),
    warnIfMissed: false,
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(() async {
    await setUpFakeApp();
    OfflineQueue.restartForTest();
  });

  group('ReviewData', () {
    test('reads cards and skips broken ones', () {
      final data = ReviewData.fromJson({
        'due_count': 5,
        'next_due_at': null,
        'cards': [
          _card(1, 7),
          'nonsense',
          null,
          {'id': 'x', 'study_set_id': 7, 'term': 'a', 'definition': 'b'},
          {'id': 2, 'term': 'a', 'definition': 'b'},
          {..._card(3, 7), 'term': '  '},
          {..._card(4, 8), 'image_path': 'flashcards/1/a.jpg', 'position': '2'},
        ],
      });
      expect(data.dueCount, 5);
      expect(data.cards.map((c) => c.card.id), [1, 4]);
      expect(data.cards.last.setId, 8);
      expect(data.cards.last.card.imagePath, 'flashcards/1/a.jpg');
      expect(data.cards.last.card.position, 2);
    });

    test('an empty or odd answer is just empty', () {
      for (final raw in [null, 'x', <dynamic>[], <String, dynamic>{}, {'cards': 'x'}]) {
        final data = ReviewData.fromJson(raw);
        expect(data.dueCount, 0);
        expect(data.cards, isEmpty);
        expect(data.nextDueAt, isNull);
      }
    });
  });

  test('a round saves the answers and one session per set', () async {
    final api = FakeApi((_) => null);
    await api.run(() async {
      await ReviewService.saveRound(
        {1: true, 2: false, 3: true},
        [
          for (final (id, set) in [(1, 7), (2, 7), (3, 8), (4, 9)])
            ReviewCard(
              card: Flashcard(id: id, term: 't', definition: 'd', position: 0),
              setId: set,
            ),
        ],
        const Duration(seconds: 90),
      );
    });

    expect(api.to('flashcards/progress').single.body['results'], [
      {'id': 1, 'known': true},
      {'id': 2, 'known': false},
      {'id': 3, 'known': true},
    ]);
    // Set 9's card wasn't answered: no session for it.
    final sessions = api.to('study-sessions').map((c) => c.body).toList();
    expect(sessions.map((b) => b['study_set_id']), [7, 8]);
    expect(sessions.map((b) => b['cards_count']), [2, 1]);
    expect(sessions.map((b) => b['duration_seconds']), [60, 30]);
  });

  test('nothing answered saves nothing', () async {
    final api = FakeApi((_) => null);
    await api.run(() => ReviewService.saveRound({}, const [], Duration.zero));
    expect(api.calls, isEmpty);
  });

  group('ReviewScreen', () {
    testWidgets('no internet: message, then retry works', (tester) async {
      var online = false;
      final api = FakeApi((_) {
        if (!online) throw const SocketException('offline');
        return {'due_count': 0, 'next_due_at': null, 'cards': <dynamic>[]};
      });
      await api.run(() async {
        await _open(tester);
        expect(find.text("Couldn't load your cards"), findsOneWidget);

        online = true;
        await tester.tap(find.text('Try again'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('All caught up!'), findsOneWidget);
      });
    });

    testWidgets('nothing due: says when the next cards come', (tester) async {
      final next = DateTime.now().toUtc().add(const Duration(days: 3));
      final api = FakeApi(
        (_) => {'due_count': 0, 'next_due_at': next.toIso8601String(), 'cards': <dynamic>[]},
      );
      await api.run(() async {
        await _open(tester);
        expect(find.text('All caught up!'), findsOneWidget);
        expect(find.text('Your next cards come back in 3 days.'), findsOneWidget);
      });
    });

    testWidgets('answers are saved when it closes', (tester) async {
      final api = FakeApi(
        (call) => call.path == 'review'
            ? {'due_count': 2, 'cards': [_card(1, 7), _card(2, 8)]}
            : null,
      );
      await api.run(() async {
        await _open(tester);
        expect(find.byType(FlashcardsStudyScreen), findsOneWidget);
        await _swipe(tester, know: true);
        await _swipe(tester, know: false);
        expect(find.text('Review · 2 cards'), findsOneWidget);
        expect(api.to('flashcards/progress'), isEmpty);

        await tester.scrollUntilVisible(
          find.text('Done'),
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.tap(find.text('Done'));
        await tester.pumpAndSettle();

        expect(api.to('flashcards/progress').single.body['results'], [
          {'id': 1, 'known': true},
          {'id': 2, 'known': false},
        ]);
        expect(
          api.to('study-sessions').map((c) => c.body['study_set_id']),
          [7, 8],
          reason: 'one session per set, none for the mixed round itself',
        );
      });
    });

    testWidgets('closing without answering saves nothing', (tester) async {
      final api = FakeApi((_) => {'due_count': 1, 'cards': [_card(1, 7)]});
      await api.run(() async {
        await _open(tester);
        await tester.tap(find.byTooltip('Close'));
        await tester.pumpAndSettle();
        expect(api.calls.map((c) => c.path), ['review']);
      });
    });
  });

  group('TodayCard', () {
    Widget host(int due, [VoidCallback? onReview]) => MaterialApp(
      home: Scaffold(
        body: TodayCard(reviewDue: due, onReview: onReview ?? () {}),
      ),
    );

    testWidgets('hidden when nothing is due', (tester) async {
      await tester.pumpWidget(host(0));
      expect(find.text('Review'), findsNothing);
    });

    testWidgets('shows the count and opens the review', (tester) async {
      var opened = false;
      await tester.pumpWidget(host(12, () => opened = true));
      expect(find.text('12 cards to review'), findsOneWidget);
      await tester.tap(find.text('Review'));
      expect(opened, isTrue);
    });

    testWidgets('one card reads right', (tester) async {
      await tester.pumpWidget(host(1));
      expect(find.text('1 card to review'), findsOneWidget);
    });
  });
}
