// What stays on the phone: offline results behind a Wi-Fi login page, a
// review without internet, the API cache after a logout, unfinished sets,
// and the set page after an edit.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/Utils/app_initializer.dart';
import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/Utils/shared_prefs_keys.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';
import 'package:ilays_flutter/dialogs/maintenance_dialog.dart';
import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/premium/subscription_screen.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';
import 'package:ilays_flutter/screens/study/study_set_detail_screen.dart';
import 'package:ilays_flutter/services/api_service.dart';
import 'package:ilays_flutter/services/card_progress_service.dart';
import 'package:ilays_flutter/services/offline_queue.dart';
import 'package:ilays_flutter/services/review_service.dart';

import 'helpers/fake_api.dart';

http.Response _page(int status) =>
    http.Response('<html>Log in to the Wi-Fi</html>', status, headers: {'content-type': 'text/html'});

Map<String, dynamic> _set({
  String title = 'Old title',
  String term = 'old term',
  bool mine = true,
}) => {
  'id': 5,
  'user_id': mine ? 7 : 8,
  'title': title,
  'visible_to': 'everyone',
  'editable_by': 'everyone',
  'is_mine': mine,
  'can_edit': true,
  'flashcards': [
    {'id': 1, 'term': term, 'definition': 'one', 'position': 0},
    {'id': 2, 'term': 'second', 'definition': 'two', 'position': 1},
  ],
};

Widget _app(Widget screen) => ChangeNotifierProvider(
  create: (_) => UserProvider(),
  child: MaterialApp(onGenerateRoute: AppRoutes.onGenerateRoute, home: screen),
);

void main() {
  setUp(() async {
    await setUpFakeApp();
    await SharedPrefsManager.saveString(SharedPrefsKeys.userId, '7');
    await SharedPrefsManager.remove(SharedPrefsKeys.offlineQueue);
    OfflineQueue.restartForTest();
    ApiService.clockSkew = null;
  });

  group('answers that must come from the server itself', () {
    // Plus bought (or a new name) after the last "user/me": opening the app
    // without internet turned Plus off again.
    test('opening without internet keeps Plus and the new name', () async {
      var online = true;
      final api = FakeApi((_) => online
          ? {
              'id': 7,
              'uid': 'u7',
              'name': 'Old Name',
              'subscription': {'is_premium': false, 'premium_until': null},
            }
          : throw const SocketException('no internet'));
      await api.run(() async {
        final user = UserProvider();
        await AppInitializer.refreshUserInBackground(user);
        await user.setSubscription({'premium_until': '2099-01-01T00:00:00Z'});
        await user.setName('New Name');

        online = false;
        await AppInitializer.refreshUserInBackground(user);
        expect(user.isPremium, isTrue);
        expect(user.name, 'New Name');
      });
    });

    testWidgets('My subscription without internet keeps Plus', (t) async {
      var online = true;
      final api = FakeApi((_) => online
          ? {
              'subscription': {'is_premium': false, 'premium_until': null},
              'days_left': 0,
              'payments': [
                {'id': 1, 'reference': 'REF77', 'amount': '2.00', 'currency': 'USD', 'state': 'failed', 'created_at': '2026-12-01T10:00:00Z'},
              ],
              'periods': <Object>[],
            }
          : throw const SocketException('no internet'));
      await api.run(() async {
        await t.runAsync(() => ApiService().get('subscription/history', requireAuth: true));
        online = false;
        final user = UserProvider();
        await t.runAsync(() => user.setSubscription({'premium_until': '2099-01-01T00:00:00Z'}));
        await t.pumpWidget(ChangeNotifierProvider.value(
          value: user,
          child: const MaterialApp(home: SubscriptionScreen()),
        ));
        for (var i = 0; i < 10; i++) {
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(user.isPremium, isTrue);
        expect(find.textContaining('2.00'), findsWidgets); // the saved list still shows
      });
    });

    testWidgets('maintenance is not over because the internet is gone', (t) async {
      var online = true;
      final api = FakeApi((_) => online ? {'id': 7} : throw const SocketException('no internet'));
      await api.run(() async {
        await t.runAsync(() => ApiService().get('user/me', requireAuth: true));
        online = false;
        await t.pumpWidget(MaterialApp(
          navigatorKey: rootNavigatorKey,
          initialRoute: 'wall',
          onGenerateInitialRoutes: (_) => [
            MaterialPageRoute<void>(
              builder: (_) => const MaintenanceDialog(title: 'Maintenance', message: 'Back soon'),
            ),
          ],
          onGenerateRoute: (_) => MaterialPageRoute<void>(builder: (_) => const Text('app started')),
        ));
        for (var i = 0; i < 32; i++) {
          await t.pump(const Duration(seconds: 1));
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
        }
        expect(find.text('app started'), findsNothing);
        online = true;
        for (var i = 0; i < 32; i++) {
          await t.pump(const Duration(seconds: 1));
          await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
        }
        expect(find.text('app started'), findsOneWidget);
      });
    });
  });

  group('offline results', () {
    test('a Wi-Fi login page is not an answer of the server: kept', () async {
      var wifiPage = true;
      final api = FakeApi((_) => wifiPage ? _page(200) : null);
      await api.run(() async {
        for (var i = 0; i <= OfflineQueue.maxServerErrors; i++) {
          i == 0 ? await CardProgressService.save({1: true}) : await OfflineQueue.flush();
        }
        expect(OfflineQueue.isEmpty, isFalse);

        wifiPage = false;
        await OfflineQueue.flush();
        expect(OfflineQueue.isEmpty, isTrue);
      });
    });

    test('a blocked page (403, not from our server): tried again, not forever', () async {
      final api = FakeApi((_) => _page(403));
      await api.run(() async {
        await CardProgressService.save({1: true});
        expect(OfflineQueue.isEmpty, isFalse);
        for (var i = 0; i < OfflineQueue.maxServerErrors; i++) {
          await OfflineQueue.flush();
        }
        expect(OfflineQueue.isEmpty, isTrue);
      });
    });

    test("a review without internet doesn't repeat the cards you knew", () async {
      var online = true;
      final api = FakeApi((call) {
        if (!online) throw const SocketException('offline');
        return {
          'due_count': 9,
          'cards': [
            for (final id in [1, 2, 3])
              {'id': id, 'study_set_id': 4, 'term': 't$id', 'definition': 'd$id'},
          ],
        };
      });
      await api.run(() async {
        expect((await ReviewService.fetch()).cards, hasLength(3));
        online = false;
        await CardProgressService.save({1: true, 2: false});
        final data = await ReviewService.fetch();
        expect(data.cards.map((c) => c.card.id), [2, 3], reason: 'a missed card stays due');
        expect(data.dueCount, 8);
      });
    });
  });

  group('API cache', () {
    test('a cut-off secure connection opens the saved answer', () async {
      Object? error;
      final api = FakeApi((_) => error == null ? ['saved'] : throw error!);
      await api.run(() async {
        await ApiService().get('things');
        error = const HandshakeException('Connection terminated during handshake');
        expect(await ApiService().get('things', forceRefresh: true), ['saved']);
        await expectLater(
          ApiService().post('things', {}),
          throwsA(isA<ApiException>()),
        );
      });
    });

    test('an answer that arrives after logout is not saved', () async {
      final api = FakeApi((_) => ['private']);
      final wait = Completer<void>();
      await http.runWithClient(() async {
        final request = ApiService().get('my-things', requireAuth: true);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await UserProvider().clearUserData();
        wait.complete();
        await request;
      }, () => _Slow(wait.future, api));
      expect(Hive.box<dynamic>(Constants.hiveApiCache).keys, isEmpty);
    });
  });

  group('unfinished sets and posts', () {
    const drafts = {'draft_new_set': '{}', 'draft_set_5': '{}', 'draft_new_post': '{}'};

    Future<Set<String>> left() async {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getKeys().where((k) => k.startsWith('draft_')).toSet();
    }

    setUp(() async {
      final prefs = await SharedPreferences.getInstance();
      for (final e in drafts.entries) {
        await prefs.setString(e.key, e.value);
      }
    });

    test('are gone when somebody else logs in on this phone', () async {
      await UserProvider().clearUserData();
      await UserProvider().setUserData({'id': 8, 'name': 'Other'});
      expect(await left(), isEmpty);
    });

    test('wait for the same person', () async {
      await UserProvider().clearUserData();
      await UserProvider().clearUserData(); // logged out already
      await UserProvider().setUserData({'id': 7, 'name': 'Me'});
      expect(await left(), drafts.keys.toSet());
    });
  });

  testWidgets('editing starts from the latest version of the set', (tester) async {
    final api = FakeApi((_) => _set(title: 'New title', term: 'new term', mine: false));
    await api.run(() async {
      // Opened from a link: this copy has its cards, and is old by now.
      await tester.pumpWidget(_app(CreateSetScreen(set: StudySet.fromJson(_set()))));
      await tester.pumpAndSettle();
      expect(find.text('New title'), findsOneWidget);
      expect(find.text('new term'), findsOneWidget);
      expect(find.text('old term'), findsNothing);
      // Somebody else's set: its options and Delete stay with the owner.
      expect(find.byTooltip('Set Options'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  });

  testWidgets('the set page shows the new title after an edit', (tester) async {
    var title = 'Old title';
    final api = FakeApi((c) => c.path == 'study-sets/5' ? _set(title: title) : null);
    await api.run(() async {
      await tester.pumpWidget(_app(StudySetDetailScreen(set: StudySet.fromJson(_set()))));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('Old title'), findsOneWidget);

      title = 'New title';
      final page = tester.state<RefreshIndicatorState>(find.byType(RefreshIndicator));
      unawaited(page.show());
      await tester.pump(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('New title'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 2));
    });
  });
}

/// Sends the answer only once [wait] is done.
class _Slow extends http.BaseClient {
  final Future<void> wait;
  final FakeApi api;

  _Slow(this.wait, this.api);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    await wait;
    final res = apiJson({'status': true, 'data': api.answer(ApiCall('GET', '', const {}))});
    return http.StreamedResponse(Stream.value(res.bodyBytes), res.statusCode, headers: res.headers);
  }
}
