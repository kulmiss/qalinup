// Studying without internet: results stay on the phone and are sent later,
// in order, once, and only for the account that studied them.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:ilays_flutter/Utils/shared_prefs_keys.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';
import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/study/flashcards_study_screen.dart';
import 'package:ilays_flutter/services/api_service.dart';
import 'package:ilays_flutter/services/card_progress_service.dart';
import 'package:ilays_flutter/services/offline_queue.dart';
import 'package:ilays_flutter/services/review_service.dart';
import 'package:ilays_flutter/services/study_log_service.dart';
import 'package:ilays_flutter/widgets/flip_card.dart';
import 'package:ilays_flutter/widgets/today_card.dart';

import 'helpers/fake_api.dart';

final _uuid = RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

Never _offline() => throw const SocketException('offline');

/// What's saved on the phone right now.
List<dynamic> _onPhone() {
  final raw = SharedPrefsManager.getString(SharedPrefsKeys.offlineQueue);
  return raw.isEmpty ? [] : jsonDecode(raw) as List;
}

Future<void> _study(int setId) => StudyLogService.log(
  setId: setId,
  cardsStudied: 5,
  duration: const Duration(seconds: 40),
  mode: 'flashcards',
);

void main() {
  setUp(() async {
    await setUpFakeApp();
    await SharedPrefsManager.saveString(SharedPrefsKeys.userId, '7');
    await SharedPrefsManager.remove(SharedPrefsKeys.offlineQueue);
    await SharedPrefsManager.remove(SharedPrefsKeys.openRound);
    OfflineQueue.restartForTest();
    ApiService.clockSkew = null;
  });

  test('online: sent at once, with a client id and no study time', () async {
    final api = FakeApi((_) => null);
    await api.run(() async {
      await _study(3);
      await CardProgressService.save({1: true});
    });

    final session = api.to('study-sessions').single.body;
    expect(session['client_id'], matches(_uuid));
    expect(session['study_set_id'], 3);
    expect(session.containsKey('studied_at'), isFalse);
    expect(
      api.to('flashcards/progress').single.body,
      {'results': [{'id': 1, 'known': true}]},
    );
    expect(_onPhone(), isEmpty);
    expect(OfflineQueue.pending.value, 0);
  });

  test('offline: kept on the phone, then sent in order with the real time', () async {
    var online = false;
    final api = FakeApi((_) => online ? null : _offline());
    final before = DateTime.now().toUtc();
    await api.run(() async {
      await CardProgressService.save({1: true, 2: false});
      await _study(3);
      await _study(4);
      expect(_onPhone(), hasLength(3));
      expect(OfflineQueue.pending.value, 2, reason: 'rounds, not requests');

      // The app is closed and opened again.
      OfflineQueue.restartForTest();
      api.calls.clear();
      online = true;
      await OfflineQueue.flush();
    });

    final sent = api.calls.where((c) => c.method == 'POST').toList();
    expect(sent.map((c) => c.path), ['flashcards/progress', 'study-sessions', 'study-sessions']);
    expect(sent.map((c) => c.body['study_set_id']), [null, 3, 4]);
    for (final (i, key) in ['answered_at', 'studied_at', 'studied_at'].indexed) {
      final at = DateTime.parse('${sent[i].body[key]}');
      expect(at.isUtc, isTrue);
      expect(at.difference(before).inSeconds.abs(), lessThan(5));
    }
    expect(_onPhone(), isEmpty);
    expect(OfflineQueue.pending.value, 0);
  });

  test('a timeout or a dropped connection is kept, with the same client id', () async {
    for (final error in [TimeoutException('slow'), http.ClientException('dropped')]) {
      var fail = true;
      final api = FakeApi((_) => fail ? throw error : null);
      await api.run(() async {
        await _study(3);
        expect(_onPhone(), hasLength(1), reason: '$error');
        fail = false;
        await OfflineQueue.flush();
      });
      final ids = api.to('study-sessions').map((c) => c.body['client_id']).toSet();
      expect(ids, hasLength(1), reason: 'the server can see it is the same one');
      expect(_onPhone(), isEmpty);
    }
  });

  test('still offline: stops at the first failure and keeps everything', () async {
    final api = FakeApi((_) => _offline());
    await api.run(() async {
      await Future.wait([_study(1), _study(2), _study(3)]);
      api.calls.clear();
      await OfflineQueue.flush();
    });
    expect(api.calls, hasLength(1));
    expect(_onPhone(), hasLength(3));
  });

  test('refused by the server (4xx): dropped, the rest is still sent', () async {
    final api = FakeApi(
      (c) => c.body['study_set_id'] == 1
          ? apiJson({'status': false, 'message': 'Set not found'}, 404)
          : null,
    );
    await api.run(() => Future.wait([_study(1), _study(2)]));
    expect(api.to('study-sessions'), hasLength(2));
    expect(_onPhone(), isEmpty);
  });

  test('too many calls, an old login or a server error: kept', () async {
    for (final code in [429, 500, 502]) {
      final api = FakeApi((_) => apiJson({'message': 'x'}, code));
      await api.run(() => _study(1));
      expect(_onPhone(), isNotEmpty, reason: '$code');
      await OfflineQueue.clear();
    }
  });

  test('an item that always breaks the server is given up in the end', () async {
    final api = FakeApi(
      (c) => c.body['study_set_id'] == 1 ? apiJson({'message': 'x'}, 500) : null,
    );
    await api.run(() async {
      await _study(1);
      await _study(2);
      for (var i = 0; i < OfflineQueue.maxServerErrors; i++) {
        await OfflineQueue.flush();
      }
    });
    expect(_onPhone(), isEmpty);
    expect(api.to('study-sessions').last.body['study_set_id'], 2);
  });

  test('two triggers at once send everything once', () async {
    var online = false;
    final api = FakeApi((_) => online ? null : _offline());
    await api.run(() async {
      await Future.wait([_study(1), _study(2)]);
      online = true;
      api.calls.clear();
      await Future.wait([OfflineQueue.flush(), OfflineQueue.flush(), OfflineQueue.flush()]);
    });
    expect(api.to('study-sessions').map((c) => c.body['study_set_id']), [1, 2]);
  });

  test('something studied while sending goes out too', () async {
    final api = FakeApi((_) => null);
    await api.run(() async {
      final first = _study(1);
      await Future<void>.delayed(Duration.zero);
      await Future.wait([first, _study(2)]);
    });
    expect(api.to('study-sessions').map((c) => c.body['study_set_id']), [1, 2]);
    expect(_onPhone(), isEmpty);
  });

  test('any API call that works sends what waits', () async {
    var online = false;
    final api = FakeApi((_) => online ? null : _offline());
    await api.run(() async {
      await _study(1);
      // Opened again later (no "wait after a failed try").
      OfflineQueue.restartForTest();
      online = true;
      await ApiService().get('config', forceRefresh: true);
      await OfflineQueue.flush(); // waits for the sender it started
    });
    expect(api.to('study-sessions'), hasLength(2)); // the failed one + this
    expect(_onPhone(), isEmpty);
  });

  test('at most 500 are kept: the oldest go first', () async {
    await SharedPrefsManager.saveString(
      SharedPrefsKeys.offlineQueue,
      jsonEncode([
        for (var i = 0; i < 500; i++)
          {
            'type': 'session',
            'client_id': 'old-$i',
            'created_at': '2026-12-20T10:00:00Z',
            'user': '7',
            'body': {'study_set_id': i},
          },
      ]),
    );
    await FakeApi((_) => _offline()).run(() => _study(999));

    final ids = _onPhone().map((e) => (e as Map)['client_id']).toList();
    expect(ids, hasLength(500));
    expect(ids.first, 'old-1');
    expect(((_onPhone().last as Map)['body'] as Map)['study_set_id'], 999);
  });

  test('broken data on the phone is ignored', () async {
    for (final bad in ['not json', '{}', '[1, null, {"type": "session"}]']) {
      await SharedPrefsManager.saveString(SharedPrefsKeys.offlineQueue, bad);
      OfflineQueue.restartForTest();
      final api = FakeApi((_) => null);
      await api.run(OfflineQueue.flush);
      expect(api.calls, isEmpty);
    }
  });

  test('logging out clears it', () async {
    await FakeApi((_) => _offline()).run(() => _study(1));
    expect(_onPhone(), hasLength(1));
    await UserProvider().clearUserData();
    expect(_onPhone(), isEmpty);
    expect(OfflineQueue.pending.value, 0);
  });

  test('session expired: waits for the same person, never sent as another', () async {
    final api = FakeApi((_) => _offline());
    await api.run(() => _study(1));
    await UserProvider().clearUserData(keepUnsentStudy: true);
    expect(_onPhone(), hasLength(1));

    api.answer = (_) => null;
    api.calls.clear();
    await api.run(() async {
      await OfflineQueue.flush(); // nobody signed in
      expect(api.calls, isEmpty);

      FlutterSecureStorage.setMockInitialValues({'auth_token': 'y'});
      await SharedPrefsManager.saveString(SharedPrefsKeys.userId, '7');
      await OfflineQueue.flush();
      expect(api.to('study-sessions'), hasLength(1));

      // Someone else logs in: their account must not get it.
      api.answer = (_) => _offline();
      await _study(2);
      await SharedPrefsManager.saveString(SharedPrefsKeys.userId, '8');
      api.answer = (_) => null;
      api.calls.clear();
      await OfflineQueue.flush();
    });
    expect(api.to('study-sessions'), isEmpty);
    expect(_onPhone(), isEmpty);
  });

  test('a phone clock that is hours off is corrected', () async {
    var online = false;
    final serverNow = DateTime.now().toUtc().subtract(const Duration(hours: 5));
    final api = FakeApi((_) {
      if (!online) _offline();
      return http.Response(
        '{"status": true, "data": {"count": 0}}',
        200,
        headers: {'date': HttpDate.format(serverNow)},
      );
    });
    await api.run(() async {
      await _study(1);
      online = true;
      await OfflineQueue.flush();
    });
    final at = DateTime.parse('${api.to('study-sessions').last.body['studied_at']}');
    expect(at.difference(serverNow).inSeconds.abs(), lessThan(10));
  });

  testWidgets('home shows how many results wait', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: UnsentStudyHint())));
    expect(find.byType(Icon), findsNothing);
    OfflineQueue.pending.value = 1;
    await tester.pump();
    expect(find.text("1 study result will be saved when you're online"), findsOneWidget);
    OfflineQueue.pending.value = 3;
    await tester.pump();
    expect(find.text("3 study results will be saved when you're online"), findsOneWidget);
  });

  group('the phone closes the app in the middle of a round', () {
    final cards = [
      Flashcard(id: 1, position: 0, term: 'a', definition: 'b'),
      Flashcard(id: 2, position: 1, term: 'c', definition: 'd'),
      Flashcard(id: 3, position: 2, term: 'e', definition: 'f'),
      Flashcard(id: 4, position: 3, term: 'g', definition: 'h'),
    ];

    Future<void> study(WidgetTester tester, FakeApi api, Future<void> Function() then) =>
        api.run(() async {
          await tester.pumpWidget(MaterialApp(
            home: FlashcardsStudyScreen(
              setId: 3,
              title: 'Set',
              cards: cards,
              onResults: (r, _) => CardProgressService.save(r),
            ),
          ));
          for (var i = 0; i < 3; i++) {
            await tester.fling(find.byType(FlipCard).last, const Offset(400, 0), 2000);
            for (var t = 0; t < 10; t++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          }
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
          tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
          await tester.pump();
          await then();
          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 30));
        });

    void comeBack() => [AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]
        .forEach(TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged);

    test('a review round: the same as closing the screen sends', () async {
      final review = [
        for (final (i, c) in cards.indexed) ReviewCard(card: c, setId: i < 3 ? 5 : 6),
      ];
      const answers = {1: true, 2: false, 4: true};
      const time = Duration(seconds: 90);
      final api = FakeApi((_) => null);
      await api.run(() => ReviewService.saveRound(answers, review, time));
      expect(
        [for (final (_, body) in ReviewService.roundItems(answers, review, time)) body],
        [for (final c in api.calls) {...c.body}..remove('client_id')],
      );
    });

    testWidgets('its answers are sent at the next start', (tester) async {
      final api = FakeApi((_) => null);
      await study(tester, api, () async {
        expect(api.calls, isEmpty, reason: 'the round is still open');
        OfflineQueue.restartForTest(); // closed and opened again
        await OfflineQueue.flush();
        await tester.pump();
        comeBack();
        expect(api.to('flashcards/progress').single.body['results'], hasLength(3));
        final session = api.to('study-sessions').single.body;
        expect(session['study_set_id'], 3);
        expect(session['cards_count'], 3);
        expect(_onPhone(), isEmpty);
      });
    });

    testWidgets('coming back and closing it normally saves it once', (tester) async {
      final api = FakeApi((_) => null);
      await study(tester, api, () async {
        comeBack();
      });
      expect(api.to('flashcards/progress'), hasLength(1));
      expect(api.to('study-sessions'), hasLength(1));
      await api.run(() async {
        OfflineQueue.restartForTest();
        await OfflineQueue.flush();
      });
      expect(api.to('study-sessions'), hasLength(1));
    });
  });
}
