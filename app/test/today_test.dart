// The "Today" card on home (reviews, daily goal, streak freezes), the goal
// picker, and home refreshing after you studied.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:ilays_flutter/dialogs/daily_goal_sheet.dart';
import 'package:ilays_flutter/models/today_info.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/home/discover_screen.dart';
import 'package:ilays_flutter/services/offline_queue.dart';
import 'package:ilays_flutter/services/study_events.dart';
import 'package:ilays_flutter/widgets/today_card.dart';

import 'helpers/fake_api.dart';

final _day = localDay(DateTime.now());

Map<String, dynamic> _home({int due = 0, int done = 0, int streak = 0, String? date, bool old = false}) => {
  for (final k in ['jump_back_in', 'others_studying', 'popular_sets', 'creators', 'my_topics', 'topics', 'sponsored'])
    k: <dynamic>[],
  'quick_quiz': null,
  'top_topic': null,
  'streak': streak,
  if (!old) 'review': {'due': due},
  if (!old)
    'today': {
      'date': date ?? _day,
      'goal': null,
      'done': done,
      'freezes_left': 1,
      'freeze_used_this_week': false,
    },
};

Widget _app(UserProvider user, Widget child) => ChangeNotifierProvider.value(
  value: user,
  child: MaterialApp(
    navigatorObservers: [AppRoutes.routeObserver],
    onGenerateRoute: AppRoutes.onGenerateRoute,
    home: Scaffold(body: child),
  ),
);

void main() {
  setUp(() async {
    await setUpFakeApp();
    OfflineQueue.restartForTest();
  });

  group('TodayInfo', () {
    test('reads the numbers', () {
      final t = TodayInfo.fromJson({
        'date': '2026-12-27', 'goal': 20, 'done': '12', 'freezes_left': 2, 'freeze_used_this_week': true,
      })!;
      expect((t.date, t.done, t.freezesLeft, t.freezeUsed), ('2026-12-27', 12, 2, true));
    });

    test('older servers and broken data', () {
      expect(TodayInfo.fromJson(null), isNull);
      expect(TodayInfo.fromJson('x'), isNull);
      expect(TodayInfo.fromJson({'done': 3}), isNull);
      final odd = TodayInfo.fromJson({'date': '2026-12-27', 'done': -4, 'freezes_left': 'x'})!;
      expect((odd.done, odd.freezesLeft, odd.freezeUsed), (0, 0, false));
    });

    test("yesterday's cards don't count for today", () {
      const t = TodayInfo(date: '2026-12-26', done: 30, freezesLeft: 1);
      expect(t.on('2026-12-26').done, 30);
      expect((t.on('2026-12-27').done, t.on('2026-12-27').freezesLeft), (0, 1));
    });

    test('dates are written with zeros', () {
      expect(localDay(DateTime(2027, 1, 5, 23, 59)), '2027-01-05');
    });
  });

  group('TodayCard', () {
    Future<void> show(WidgetTester tester, {int due = 0, int done = 0, int? goal, int streak = 0,
        int freezes = 1, bool noToday = false, VoidCallback? onPick}) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodayCard(
            reviewDue: due,
            onReview: () {},
            today: noToday ? null : TodayInfo(date: _day, done: done, freezesLeft: freezes),
            goal: goal,
            streak: streak,
            onPickGoal: onPick,
          ),
        ),
      ),
    );

    testWidgets('no goal: a button to set one', (tester) async {
      var picked = false;
      await show(tester, onPick: () => picked = true);
      await tester.tap(find.text('Set a daily goal'));
      expect(picked, isTrue);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.textContaining('❄️'), findsNothing, reason: 'no streak to freeze');
    });

    testWidgets('on the way: count and bar', (tester) async {
      await show(tester, done: 12, goal: 20, streak: 3);
      expect(find.text('12 / 20 cards today'), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 0.6);
      expect(find.text('❄️ 1 streak freeze left this week'), findsOneWidget);
    });

    testWidgets('reached, and more than the goal', (tester) async {
      await show(tester, done: 35, goal: 20, streak: 3, freezes: 0);
      expect(find.text('Daily goal reached! 🎉'), findsOneWidget);
      expect(find.text('35 / 20'), findsOneWidget);
      expect(tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator)).value, 1);
      expect(find.text('❄️ Streak freeze used this week'), findsOneWidget);
    });

    testWidgets('Plus shows two freezes', (tester) async {
      await show(tester, goal: 20, streak: 3, freezes: 2);
      expect(find.text('❄️ 2 streak freezes left this week'), findsOneWidget);
    });

    testWidgets('older server and nothing due: no card at all', (tester) async {
      await show(tester, noToday: true);
      expect(find.byType(Container), findsNothing);
    });

    testWidgets('fits a small phone with big text', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await show(tester, due: 1234, done: 1234, goal: 50, streak: 100);
      expect(tester.takeException(), isNull);
      // Long text scrolls by itself (AutoText): let its pause end.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('Goal picker', () {
    Future<UserProvider> open(WidgetTester tester, {int? goal}) async {
      final user = UserProvider();
      await user.setDailyGoal(goal);
      await tester.pumpWidget(
        _app(user, Builder(
          builder: (context) => TextButton(
            onPressed: () => DailyGoalSheet.show(context),
            child: const Text('open'),
          ),
        )),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return user;
    }

    testWidgets('picking a goal saves it', (tester) async {
      final api = FakeApi((_) => {'daily_goal': 30});
      await api.run(() async {
        final user = await open(tester);
        for (final label in ['10 cards a day', '20 cards a day', '30 cards a day', '50 cards a day', 'No goal']) {
          expect(find.text(label), findsOneWidget);
        }
        await tester.tap(find.text('30 cards a day'));
        await tester.pumpAndSettle();
        expect(api.to('user/daily-goal').single.body, {'cards': 30});
        expect(user.dailyGoal, 30);
        expect(find.byType(DailyGoalSheet), findsNothing);
      });
    });

    testWidgets('no goal sends null', (tester) async {
      final api = FakeApi((_) => {'daily_goal': null});
      await api.run(() async {
        final user = await open(tester, goal: 20);
        await tester.tap(find.text('No goal'));
        await tester.pumpAndSettle();
        expect(api.calls.single.body, {'cards': null});
        expect(user.dailyGoal, isNull);
      });
    });

    testWidgets('the same goal again asks nothing', (tester) async {
      final api = FakeApi((_) => null);
      await api.run(() async {
        await open(tester, goal: 20);
        await tester.tap(find.text('20 cards a day'));
        await tester.pumpAndSettle();
        expect(api.calls, isEmpty);
      });
    });

    testWidgets('no internet: stays open, says why, keeps the old goal', (tester) async {
      final api = FakeApi((_) => throw const SocketException('offline'));
      await api.run(() async {
        final user = await open(tester, goal: 20);
        await tester.tap(find.text('50 cards a day'));
        await tester.pumpAndSettle();
        expect(find.text('No internet connection.'), findsOneWidget);
        expect(user.dailyGoal, 20);
      });
    });
  });

  test('the goal is kept on the phone and cleared on logout', () async {
    final user = UserProvider();
    await user.setUserData({'id': 7, 'uid': 'u', 'name': 'A', 'daily_goal': 30, 'onboarding': {'done': true}});
    expect(user.dailyGoal, 30);

    final again = UserProvider();
    await again.loadUserData();
    expect(again.dailyGoal, 30);

    // An older server doesn't send it.
    await again.setUserData({'id': 7, 'uid': 'u', 'name': 'A'});
    expect(again.dailyGoal, isNull);

    await user.clearUserData();
    final next = UserProvider();
    await next.loadUserData();
    expect(next.dailyGoal, isNull);
  });

  group('Home', () {
    Object? Function(ApiCall) serve(Map<String, dynamic> Function() home) => (call) {
      if (call.path.startsWith('home')) return home();
      if (call.path.startsWith('feed')) return {'items': <dynamic>[], 'next_before': null};
      return null;
    };

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    testWidgets('sends the date, shows the card, refreshes after studying', (tester) async {
      var home = _home(due: 3, done: 5, streak: 2);
      final api = FakeApi(serve(() => home));
      await api.run(() async {
        final user = UserProvider();
        await user.setDailyGoal(20);
        await tester.pumpWidget(_app(user, const DiscoverScreen()));
        await settle(tester);

        expect(api.calls.map((c) => c.path), contains('home?today=$_day'));
        expect(find.text('3 cards to review'), findsOneWidget);
        expect(find.text('5 / 20 cards today'), findsOneWidget);
        expect(find.text('🔥 2-day streak. Keep it going!'), findsOneWidget);

        home = _home(due: 0, done: 25, streak: 3);
        final before = api.calls.length;
        // A round saves several things: still one refresh.
        StudyEvents.notifySaved();
        StudyEvents.notifySaved();
        await settle(tester);
        expect(api.calls.length, before + 1);
        expect(find.text('Daily goal reached! 🎉'), findsOneWidget);
        expect(find.textContaining('to review'), findsNothing);
      });
    });

    testWidgets('picking a goal on home shows it right away', (tester) async {
      final api = FakeApi(serve(() => _home(done: 5)));
      await api.run(() async {
        await tester.pumpWidget(_app(UserProvider(), const DiscoverScreen()));
        await settle(tester);
        await tester.tap(find.text('Set a daily goal'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('10 cards a day'));
        await tester.pumpAndSettle();
        expect(find.text('5 / 10 cards today'), findsOneWidget);
      });
    });

    testWidgets("a saved answer from yesterday is replaced by today's", (tester) async {
      final box = Hive.box<dynamic>(Constants.hiveApiCache);
      await tester.runAsync(() => box.put('https://api.test/api/v1/home', {
        'data': jsonEncode(_home(done: 40, date: '2026-01-01')),
        'timestamp': DateTime.now().toIso8601String(),
      }));
      final api = FakeApi(serve(() => _home(done: 2)));
      await api.run(() async {
        final user = UserProvider();
        await user.setDailyGoal(20);
        await tester.pumpWidget(_app(user, const DiscoverScreen()));
        await settle(tester);
        expect(api.calls.where((c) => c.path.startsWith('home')), hasLength(1));
        expect(find.text('2 / 20 cards today'), findsOneWidget);
      });
    });

    testWidgets('an older server: home looks as before', (tester) async {
      final api = FakeApi(serve(() => _home(old: true)));
      await api.run(() async {
        await tester.pumpWidget(_app(UserProvider(), const DiscoverScreen()));
        await settle(tester);
        expect(find.text('Set a daily goal'), findsNothing);
        expect(find.text("Let's get you started"), findsOneWidget);
      });
    });
  });
}
