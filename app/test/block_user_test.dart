// Blocking someone: the menus, the question, what leaves the open screens,
// and the list in Settings.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:ilays_flutter/l10n/l10n.dart';
import 'package:ilays_flutter/screens/settings/blocked_users_screen.dart';
import 'package:ilays_flutter/screens/social/post_detail_screen.dart';
import 'package:ilays_flutter/screens/social/posts_feed_screen.dart';
import 'package:ilays_flutter/screens/social/user_profile_screen.dart';
import 'package:ilays_flutter/services/api_service.dart';
import 'package:ilays_flutter/services/block_service.dart';
import 'package:ilays_flutter/services/study_events.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

const _omarPost = 'Study a little every day';
const _myPost = 'My chemistry exam is tomorrow!';

/// The demo server, plus blocking. Once Omar (2) is blocked, his posts and
/// sets are gone from the answers too, like on the real server.
class _Server {
  final calls = <ApiCall>[];
  bool blocked = false;
  bool offline = false;

  Object? call(ApiCall c) {
    calls.add(c);
    if (offline) throw const SocketException('no internet');
    switch ('${c.method} ${c.path}') {
      case 'POST users/2/block':
        blocked = true;
        return {'id': 2, 'blocked': true};
      case 'DELETE users/2/block':
        blocked = false;
        return {'id': 2, 'blocked': false};
    }
    final answer = demoAnswer(c);
    if (!blocked) return answer;
    if (c.path.startsWith('users/2')) {
      return apiJson({'status': false, 'message': 'User not found'}, 404);
    }
    return _withoutOmar(answer);
  }

  static Object? _withoutOmar(Object? v) => switch (v) {
    List() => [
      for (final e in v)
        if (!_isOmars(e)) _withoutOmar(e),
    ],
    Map() => {for (final e in v.entries) e.key: _withoutOmar(e.value)},
    _ => v,
  };

  static bool _isOmars(Object? e) =>
      e is Map &&
      (e['user_id'] == 2 ||
          (e['id'] == 2 && e['name'] != null) ||
          (e['actor'] is Map && (e['actor'] as Map)['id'] == 2) ||
          _isOmars(e['post']) ||
          _isOmars(e['set']));

  int count(String method, String path) =>
      calls.where((c) => c.method == method && c.path == path).length;
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.tap(f);
  await waitForDemo(t, 800);
}

/// Menu of the first post → Block user.
Future<void> _blockFromPost(WidgetTester t) async {
  await _tap(t, find.byIcon(Icons.more_horiz_rounded).first);
  await _tap(t, find.text('Block user'));
}

Finder get _yes => find.widgetWithText(TextButton, 'Block');

void main() {
  setUp(setUpDemo);
  tearDown(() => AppLang.code = 'en');

  testWidgets('from a post in the feed: his posts and sets go, the rest stays', (t) async {
    final server = _Server();
    await openDemo(t, () => const PostsFeedScreen(), size: const Size(390, 2000), answer: server.call, then: () async {
      expect(find.textContaining(_omarPost), findsOneWidget);
      await _blockFromPost(t);
      expect(find.text('Block Omar Maxamed Xasan?'), findsOneWidget);
      expect(server.count('POST', 'users/2/block'), 0); // not before "yes"

      await _tap(t, _yes);
      expect(server.count('POST', 'users/2/block'), 1);
      expect(find.text('Omar Maxamed Xasan is blocked'), findsOneWidget);
      expect(find.textContaining(_omarPost), findsNothing);
      expect(find.textContaining('Chemistry basics'), findsNothing);
      expect(find.textContaining(_myPost), findsOneWidget);
    });
  });

  testWidgets('Cancel blocks nobody', (t) async {
    final server = _Server();
    await openDemo(t, () => const PostsFeedScreen(), answer: server.call, then: () async {
      await _blockFromPost(t);
      await _tap(t, find.text('Cancel'));
      expect(server.count('POST', 'users/2/block'), 0);
      expect(find.textContaining(_omarPost), findsOneWidget);
    });
  });

  testWidgets('no internet: a message, and the post stays', (t) async {
    final server = _Server();
    await openDemo(t, () => const PostsFeedScreen(), answer: server.call, then: () async {
      await _blockFromPost(t);
      server.offline = true;
      await _tap(t, _yes);
      expect(find.text("Couldn't block"), findsOneWidget);
      expect(find.textContaining(_omarPost), findsOneWidget);
    });
  });

  testWidgets('your own post has no Block and no Report, also in search', (t) async {
    await openDemo(t, demoScreens['search']!, size: const Size(390, 2400), then: () async {
      await t.enterText(find.byType(TextField), 'exam');
      await waitForDemo(t);
      await _tap(t, find.byIcon(Icons.more_horiz_rounded).last); // my post
      expect(find.text('Copy text'), findsOneWidget);
      expect(find.text('Block user'), findsNothing);
      expect(find.text('Report post'), findsNothing);
    });
  });

  testWidgets('search: the person, the sets and the posts leave the results', (t) async {
    final server = _Server();
    await openDemo(t, demoScreens['search']!, size: const Size(390, 2400), answer: server.call, then: () async {
      await t.enterText(find.byType(TextField), 'exam');
      await waitForDemo(t);
      expect(find.text('Omar Maxamed Xasan'), findsWidgets);
      await _blockFromPost(t);
      await _tap(t, _yes);
      await waitForDemo(t, 6000); // the message with the name goes away
      expect(find.text('Omar Maxamed Xasan'), findsNothing);
      expect(find.textContaining(_myPost), findsOneWidget);
      expect(find.text('Sahra'), findsOneWidget);
    });
  });

  testWidgets('from the profile: it closes, and so do his post and set behind it', (t) async {
    final server = _Server();
    await openDemo(t, () => const PostsFeedScreen(), answer: server.call, then: () async {
      final home = t.element(find.byType(PostsFeedScreen));
      AppRoutes.openPostDetail(home, 1);
      await waitForDemo(t, 800);
      AppRoutes.openUserProfile(t.element(find.byType(PostDetailScreen)), userId: 2);
      await waitForDemo(t, 1200);

      await _tap(t, find.byIcon(Icons.more_vert_rounded));
      await _tap(t, find.text('Block user'));
      await _tap(t, _yes);
      await waitForDemo(t, 800);

      expect(find.byType(UserProfileScreen, skipOffstage: false), findsNothing);
      expect(find.byType(PostDetailScreen, skipOffstage: false), findsNothing);
      expect(find.byType(PostsFeedScreen), findsOneWidget);
      expect(find.textContaining(_omarPost), findsNothing);
      expect(find.text('Omar Maxamed Xasan is blocked'), findsOneWidget);
    });
  });

  testWidgets('your own profile has no Block', (t) async {
    await openDemo(
      t,
      () => const UserProfileScreen(userId: 1),
      answer: (c) => c.path == 'users/1' ? {'id': 1, 'name': 'Amina', 'is_me': true} : demoAnswer(c),
      then: () async {
        await _tap(t, find.byIcon(Icons.more_vert_rounded));
        expect(find.text('Refresh'), findsOneWidget);
        expect(find.text('Block user'), findsNothing);
      },
    );
  });

  testWidgets('home loads everything again', (t) async {
    final server = _Server();
    await openDemo(t, demoScreens['home']!, size: const Size(390, 6000), answer: server.call, then: () async {
      expect(find.textContaining(_omarPost), findsOneWidget);
      await t.runAsync(() => BlockService.block(2));
      await waitForDemo(t);
      expect(find.textContaining(_omarPost), findsNothing);
      expect(find.textContaining('Chemistry basics'), findsNothing);
      expect(find.textContaining('Omar'), findsNothing);
      expect(StudyEvents.saved.value, 0);
    });
  });

  testWidgets('notifications: his likes go, the others stay', (t) async {
    final server = _Server();
    await openDemo(t, demoScreens['notifications']!, answer: server.call, then: () async {
      expect(find.textContaining('Omar'), findsOneWidget);
      await t.runAsync(() => BlockService.block(2));
      await waitForDemo(t, 400);
      expect(find.textContaining('Omar'), findsNothing);
      expect(find.textContaining('Week warrior'), findsOneWidget);
    });
  });

  testWidgets('Settings → Blocked people → Unblock', (t) async {
    final server = _Server();
    await openDemo(t, demoScreens['settings']!, size: const Size(390, 1800), answer: server.call, then: () async {
      await _tap(t, find.text('Blocked people'));
      expect(find.byType(BlockedUsersScreen), findsOneWidget);
      await _tap(t, find.text('Unblock').first);
      expect(server.count('DELETE', 'users/2/block'), 1);
      expect(find.text('Omar Maxamed Xasan is unblocked'), findsOneWidget);
      expect(find.text('Omar Maxamed Xasan'), findsNothing);
      expect(find.text('Sahra'), findsOneWidget);

      server.offline = true;
      await _tap(t, find.text('Unblock'));
      expect(find.text("Couldn't unblock"), findsOneWidget);
      expect(find.text('Sahra'), findsOneWidget);
    });
  });

  testWidgets('the list: nobody blocked, and no internet with a second try', (t) async {
    await openDemo(t, () => const BlockedUsersScreen(), answer: emptyAnswer, then: () async {
      expect(find.text('Nobody is blocked'), findsOneWidget);
    });
    await setUpDemo();
    final server = _Server()..offline = true;
    await openDemo(t, () => const BlockedUsersScreen(), answer: server.call, then: () async {
      expect(find.text("Couldn't load the list"), findsOneWidget);
      server.offline = false;
      await _tap(t, find.text('Try again'));
      expect(find.text('Sahra'), findsOneWidget);
    });
  });

  test('saved lists are forgotten, sets saved for offline study are kept', () async {
    final box = Hive.box<dynamic>(Constants.hiveApiCache);
    final url = '${Constants.baseUrl}/api/v1';
    final gone = ['home', 'feed?type=posts', 'search?q=a', 'users/2/posts', 'posts/1', 'study-sets/saved', 'study-sets/recent', 'notifications?page=1'];
    final kept = ['config', 'user/me', 'study-sets/10', 'study-sets', 'classes/5', 'achievements'];
    for (final k in [...gone, ...kept]) {
      await box.put('$url/$k', 'x');
    }

    await FakeApi((_) => {'count': 0}).run(() async {
      await BlockService.block(2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    expect([for (final k in kept) if (box.containsKey('$url/$k')) k], kept);
    expect([for (final k in gone) if (box.get('$url/$k') == 'x') k], isEmpty);
  });

  test('a list asked for before the block is not saved after it', () async {
    final key = '${Constants.baseUrl}/api/v1/feed';
    final late = Completer<void>();
    await http.runWithClient(() async {
      final old = ApiService().get('feed', requireAuth: true, forceRefresh: true);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await BlockService.block(2);
      late.complete();
      await old;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }, () => MockClient((req) async {
      if (req.method == 'GET' && req.url.path.endsWith('/feed')) await late.future;
      return apiJson({'status': true, 'data': {'count': 0}});
    }));
    expect(Hive.box<dynamic>(Constants.hiveApiCache).containsKey(key), isFalse);
  });

  // Slow internet: Home stayed on its grey boxes for good.
  testWidgets('someone is blocked while Home still loads', (t) async {
    final server = _Server();
    final slow = Completer<void>();
    var feeds = 0;
    await openDemo(t, demoScreens['home']!, answer: (c) {
      if (!c.path.startsWith('feed') || ++feeds > 1) return server.call(c);
      return slow.future.then((_) => server.call(c));
    }, then: () async {
      expect(find.text('Jump back in'), findsNothing);
      unawaited(BlockService.block(2));
      await waitForDemo(t);
      slow.complete();
      await waitForDemo(t);
      expect(find.text('Jump back in'), findsOneWidget);
    });
  });
}
