// Lists that change while they are open: notifications (filter, more pages),
// and likes when a search shows other posts. Plus names and post texts that
// start or end with an emoji.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/models/post.dart';
import 'package:ilays_flutter/models/user_summary.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/shared/search_screen.dart';
import 'package:ilays_flutter/screens/shared/notifications_screen.dart';
import 'package:ilays_flutter/screens/social/post_detail_screen.dart';
import 'package:ilays_flutter/screens/social/posts_feed_screen.dart';
import 'package:ilays_flutter/screens/study/collection_screen.dart';
import 'package:ilays_flutter/services/api_service.dart';
import 'package:ilays_flutter/services/block_service.dart';
import 'package:ilays_flutter/services/deep_link_service.dart';
import 'package:ilays_flutter/widgets/post_card.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

Widget _app(Widget screen) => ChangeNotifierProvider(
  create: (_) => UserProvider(),
  child: MaterialApp(onGenerateRoute: AppRoutes.onGenerateRoute, home: screen),
);

/// Reminder number [id]; higher ids are newer.
Map<String, dynamic> _note(int id, {bool read = false}) => {
  'id': id,
  'type': 'reminder',
  'data': {'title': 'Note $id', 'body': 'b', 'icon': '🔔'},
  'title': 'Note $id',
  'read_at': read ? '2026-01-01T00:00:00Z' : null,
  'created_at': DateTime.utc(2026, 1, 1).add(Duration(minutes: id)).toIso8601String(),
  'updated_at': DateTime.utc(2026, 1, 1).add(Duration(minutes: id)).toIso8601String(),
};

Map<String, dynamic> _post(int id, {bool liked = false, int by = 9}) => {
  'id': id,
  'user_id': by,
  'body': 'Post number $id',
  'visible_to': 'everyone',
  'likes_count': 0,
  'liked_by_me': liked,
  'user': {'id': 9, 'name': 'Hodan'},
  'created_at': '2026-01-01T00:00:00Z',
};

/// Like [FakeApi.run], but an answer can come later.
Future<void> _slowApi(
  Future<Object?> Function(String path) answer,
  Future<void> Function() body,
) => http.runWithClient(
  body,
  () => MockClient((req) async {
    final data = await answer(req.url.toString().split('/api/v1/').last);
    return data is http.Response ? data : apiJson({'status': true, 'data': data});
  }),
);

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// How many different notifications the open list says it has.
int _rows(WidgetTester t) =>
    (t.widget<ListView>(find.byType(ListView).first).childrenDelegate
            as SliverChildBuilderDelegate)
        .childCount!;

Future<void> _showUnreadOnly(WidgetTester t) async {
  await t.tap(find.byTooltip('Sort & filter'));
  await _settle(t);
  await t.tap(find.text('Unread only'));
  await t.pump();
  await t.tap(find.text('Apply'));
  await t.pump();
}

void main() {
  setUp(() async {
    await setUpFakeApp();
    ApiService.clockSkew = null;
  });

  group('notifications', () {
    testWidgets('a new one while scrolling does not show another twice', (t) async {
      // 25 on the server; one more arrives before page 2 is asked for, so
      // page 2 starts with the last one of page 1.
      final first = [for (var id = 25; id > 5; id--) _note(id)];
      final second = [for (var id = 6; id > 0; id--) _note(id)];
      await _slowApi((path) async {
        if (path.contains('page=2')) return {'items': second, 'has_more': false};
        return {'items': first, 'has_more': true};
      }, () async {
        await t.pumpWidget(_app(const NotificationsScreen()));
        await _settle(t);
        await t.drag(find.byType(ListView).first, const Offset(0, -3000));
        await _settle(t);
        expect(_rows(t), 25);
      });
    });

    testWidgets('no internet at the end of the list: asked once, then a retry button', (t) async {
      var asked = 0;
      var online = false;
      await _slowApi((path) async {
        if (path.contains('page=2')) {
          asked++;
          if (!online) throw const SocketException('offline');
          return {'items': [_note(5)], 'has_more': false};
        }
        return {'items': [for (var id = 25; id > 5; id--) _note(id)], 'has_more': true};
      }, () async {
        await t.pumpWidget(_app(const NotificationsScreen()));
        await _settle(t);
        for (final by in [-3000.0, 60.0, -60.0, 60.0, -200.0]) {
          await t.drag(find.byType(ListView).first, Offset(0, by));
          await _settle(t);
        }
        expect(asked, 1);
        online = true;
        await t.tap(find.text("Couldn't load more. Tap to retry"));
        await _settle(t);
        expect(_rows(t), 21);
      });
    });

    testWidgets('"mark all as read" without internet: the dots come back', (t) async {
      await _slowApi((path) async {
        if (path == 'notifications/read') throw const SocketException('offline');
        return {'items': [for (var id = 5; id > 0; id--) _note(id)], 'has_more': false};
      }, () async {
        await t.pumpWidget(ToastificationWrapper(child: _app(const NotificationsScreen())));
        await _settle(t);
        await _showUnreadOnly(t);
        await _settle(t);
        expect(_rows(t), 5);
        await t.tap(find.byTooltip('Mark all as read'));
        await _settle(t);
        expect(_rows(t), 5);
        await t.pump(const Duration(seconds: 10));
        await _settle(t);
      });
    });

    testWidgets('a late page of the old filter is dropped', (t) async {
      final late = Completer<Object?>();
      await _slowApi((path) async {
        if (path.contains('page=2')) return await late.future;
        if (path.contains('unread=1')) {
          return {'items': [_note(25), _note(24)], 'has_more': true};
        }
        return {
          'items': [for (var id = 25; id > 5; id--) _note(id, read: id < 24)],
          'has_more': true,
        };
      }, () async {
        await t.pumpWidget(_app(const NotificationsScreen()));
        await _settle(t);
        await t.drag(find.byType(ListView).first, const Offset(0, -3000));
        await t.pump(const Duration(milliseconds: 100));
        await _showUnreadOnly(t);
        await _settle(t);
        // Page 2 of "All" arrives now. It has one that is unread.
        late.complete({'items': [_note(3)], 'has_more': false});
        await _settle(t);
        expect(find.text('Note 25'), findsOneWidget);
        expect(find.text('Note 3'), findsNothing);
      });
    });

    testWidgets('a filter that fails to load does not show the old list', (t) async {
      await _slowApi((path) async {
        if (path.contains('unread=1')) {
          return apiJson({'status': false, 'message': 'x'}, 422);
        }
        return {'items': [_note(1, read: true)], 'has_more': false};
      }, () async {
        await t.pumpWidget(_app(const NotificationsScreen()));
        await _settle(t);
        expect(find.text('Note 1'), findsOneWidget);
        await _showUnreadOnly(t);
        await _settle(t);
        expect(find.text('Note 1'), findsNothing);
        expect(find.text('Try again'), findsOneWidget);
      });
    });
  });

  group('after a block', () {
    Map<String, dynamic> feed(List<Map<String, dynamic>> posts, [String? next]) => {
      'items': [
        for (final p in posts) {'type': 'post', 'post': p, 'created_at': p['created_at']},
      ],
      'next_before': next,
    };

    testWidgets('the feed goes on when only a few posts are left', (t) async {
      await _slowApi((path) async {
        if (path.startsWith('topics')) return [];
        if (path.contains('before=')) return feed([_post(1), _post(2)]);
        if (path.startsWith('feed')) {
          // Nearly all of the first page is by person 5.
          return feed([for (var id = 20; id > 3; id--) _post(id, by: 5), _post(3)], 'x');
        }
        return null;
      }, () async {
        await t.pumpWidget(_app(const PostsFeedScreen()));
        await _settle(t);
        await BlockService.block(5);
        await _settle(t);
        expect(find.text('Post number 3', findRichText: true), findsOneWidget);
        expect(find.text('Post number 2', findRichText: true), findsOneWidget);
      });
    });

    testWidgets('a page asked for before it does not bring the person back', (t) async {
      final late = Completer<Object?>();
      var asked = 0;
      await _slowApi((path) async {
        if (path.startsWith('topics')) return [];
        if (path.contains('before=')) {
          return ++asked == 1 ? await late.future : feed([_post(1)]);
        }
        if (path.startsWith('feed')) return feed([for (var id = 18; id > 7; id--) _post(id)], 'x');
        return null;
      }, () async {
        await t.pumpWidget(_app(const PostsFeedScreen()));
        await _settle(t);
        await t.drag(find.byType(ListView).last, const Offset(0, -3000));
        await t.pump();
        expect(asked, 1);
        await BlockService.block(5);
        await _settle(t);
        late.complete(feed([_post(7, by: 5)]));
        await _settle(t);
        await t.drag(find.byType(ListView).last, const Offset(0, -3000));
        await _settle(t);
        expect(find.text('Post number 7', findRichText: true), findsNothing);
        expect(find.text('Post number 1', findRichText: true), findsOneWidget);
      });
    });

    testWidgets('notifications: no page is skipped', (t) async {
      // 40 on the server, 20 per page. The newest 10 are likes by person 5.
      var blocked = false;
      final all = [
        for (var id = 40; id > 0; id--)
          id > 30
              ? {..._note(id), 'type': 'post_like', 'actor': {'id': 5, 'name': 'Omar'}}
              : _note(id),
      ];
      await _slowApi((path) async {
        if (path.endsWith('/block')) blocked = true;
        if (!path.startsWith('notifications?')) return {'count': 0};
        final page = int.parse(RegExp(r'page=(\d+)').firstMatch(path)![1]!);
        final shown = [...all.where((n) => !blocked || n['actor'] == null)];
        return {
          'items': shown.skip((page - 1) * 20).take(20).toList(),
          'has_more': shown.length > page * 20,
        };
      }, () async {
        await t.pumpWidget(_app(const NotificationsScreen()));
        await _settle(t);
        await BlockService.block(5);
        await _settle(t);
        for (var i = 0; i < 3; i++) {
          await t.drag(find.byType(ListView).first, const Offset(0, -3000));
          await _settle(t);
        }
        expect(_rows(t), 30);
      });
    });

    testWidgets('a search answered from before it does not bring the person back', (t) async {
      final late = Completer<Object?>();
      var asked = 0;
      Map<String, dynamic> found(List<Map<String, dynamic>> posts) =>
          {'sets': [], 'users': [], 'posts': posts};
      await _slowApi((path) async {
        if (path.startsWith('topics')) return [];
        if (path.startsWith('search')) {
          return ++asked == 1 ? await late.future : found([_post(1)]);
        }
        return null;
      }, () async {
        await t.pumpWidget(_app(const SearchScreen()));
        await _settle(t);
        await t.enterText(find.byType(TextField), 'post');
        await _settle(t);
        expect(asked, 1);
        await BlockService.block(5);
        await _settle(t);
        late.complete(found([_post(7, by: 5), _post(1)]));
        await _settle(t);
        expect(find.text('Post number 7', findRichText: true), findsNothing);
        expect(find.text('Post number 1', findRichText: true), findsOneWidget);
      });
    });
  });

  testWidgets('posts without internet at the end: asked once, then a retry button', (t) async {
    var asked = 0;
    await _slowApi((path) async {
      if (path.startsWith('topics')) return [];
      if (path.contains('before=')) {
        asked++;
        throw const SocketException('offline');
      }
      return {
        'items': [for (var id = 20; id > 0; id--) {'type': 'post', 'post': _post(id)}],
        'next_before': '2026-01-01T00:00:00Z|1|0',
      };
    }, () async {
      await t.pumpWidget(_app(const PostsFeedScreen()));
      await _settle(t);
      final list = find.byType(ListView).last;
      for (final by in [-9000.0, 60.0, -60.0, 60.0, -400.0]) {
        await t.drag(list, Offset(0, by));
        await _settle(t);
      }
      expect(asked, 1);
      await t.tap(find.text("Couldn't load more. Tap to retry"));
      await _settle(t);
      expect(asked, 2);
    });
  });

  testWidgets('Library: an older answer that comes late is dropped', (t) async {
    final late = Completer<Object?>();
    var asked = 0;
    Map<String, dynamic> set(int id) => {
      'id': id, 'user_id': 9, 'title': 'Set $id',
      'visible_to': 'everyone', 'editable_by': 'just_me',
      'last_studied_at': '2026-01-01T00:00:00Z',
    };
    await _slowApi((path) async {
      if (path != 'study-sets/recent') return [];
      return ++asked == 1 ? await late.future : [set(2)];
    }, () async {
      await t.pumpWidget(_app(const Scaffold(body: CollectionScreen())));
      await _settle(t);
      await BlockService.block(5);
      await _settle(t);
      expect(asked, 2);
      late.complete([set(1), set(2)]);
      await _settle(t);
      expect(find.text('Set 2'), findsOneWidget);
      expect(find.text('Set 1'), findsNothing);
    });
  });

  testWidgets('search: "#topic" is asked for once, also when the cursor moves', (t) async {
    final asked = <String>[];
    await _slowApi((path) async {
      if (path.startsWith('search')) asked.add(path);
      return path.startsWith('topics') ? [] : {'sets': [], 'users': [], 'posts': []};
    }, () async {
      await t.pumpWidget(_app(const SearchScreen()));
      await _settle(t);
      await t.enterText(find.byType(TextField), '#biology');
      await _settle(t);
      expect(asked, hasLength(1));
      final field = t.widget<TextField>(find.byType(TextField)).controller!;
      field.selection = const TextSelection.collapsed(offset: 3);
      await _settle(t);
      expect(asked, hasLength(1));
    });
  });

  for (final (what, answer, text) in [
    ('deleted', () => apiJson({'status': false, 'message': 'Post not found'}, 404), "This post isn't available"),
    ('no internet', () => throw const SocketException('off'), "Couldn't load"),
  ]) {
    testWidgets('a post from a link, $what', (t) async {
      await openDemo(t, () => const PostDetailScreen(postKey: '1'), answer: (c) => c.path == 'posts/1' ? answer() : demoAnswer(c), then: () async {
        expect(find.text(text), findsOneWidget);
        expect(find.text('Try again'), findsOneWidget);
      });
    });
  }

  for (final (what, answer, text) in [
    ('deleted', () => apiJson({'status': false, 'message': 'Study set not found'}, 404), 'It may be private or deleted'),
    ('no internet', () => throw const SocketException('off'), 'No internet and no cached data.'),
  ]) {
    testWidgets('a set from a link, $what', (t) async {
      await _slowApi((path) async => path == 'study-sets/99' ? answer() : [], () async {
        await t.pumpWidget(ToastificationWrapper(
          child: MaterialApp(navigatorKey: rootNavigatorKey, home: const SizedBox()),
        ));
        DeepLinkService.openSet(99);
        await _settle(t);
        expect(find.text(text), findsOneWidget);
        await t.pump(const Duration(seconds: 10));
        await _settle(t);
      });
    });
  }

  testWidgets('search: a like stays with its own post', (t) async {
    await _slowApi((path) async {
      if (path.startsWith('topics')) return [];
      if (path.startsWith('search')) {
        return {
          'sets': [],
          'users': [],
          'posts': [_post(path.contains('q=one') ? 1 : 2)],
        };
      }
      if (path == 'posts/1/like') return {'liked': true, 'likes_count': 1};
      return null;
    }, () async {
      await t.pumpWidget(_app(const SearchScreen()));
      await _settle(t);
      await t.enterText(find.byType(TextField), 'one');
      await _settle(t);
      await t.tap(find.byIcon(Icons.favorite_border_rounded).first);
      await _settle(t);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      await t.enterText(find.byType(TextField), 'two');
      await _settle(t);
      expect(find.text('Post number 2', findRichText: true), findsOneWidget);
      expect(find.byIcon(Icons.favorite_rounded), findsNothing);
    });
  });

  group('emoji', () {
    testWidgets('a name that starts with one has a first letter to draw', (t) async {
      final user = UserSummary.fromJson({'id': 1, 'name': '🌙Hodan'});
      await t.pumpWidget(MaterialApp(home: Text(user.initial)));
      expect(t.takeException(), isNull);
      expect(user.initial, '🌙');
      expect(UserSummary.fromJson({'id': 1, 'name': 'hodan'}).initial, 'H');
    });

    testWidgets('sharing a post never cuts one in half', (t) async {
      String? shared;
      const channel = MethodChannel('dev.fluttercommunity.plus/share');
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        shared = (call.arguments as Map)['text'] as String?;
        return 'ok';
      });
      final post = Post.fromJson({..._post(1), 'body': '${'a' * 119}😀 and more'});
      await t.pumpWidget(_app(Scaffold(body: SingleChildScrollView(child: PostCard(post: post)))));
      await t.tap(find.text('Share'));
      await _settle(t);
      expect(shared, contains('😀…'));
    });
  });

  // Phone keyboards put a space after a word they complete.
  testWidgets('a space after the search word in the Library', (t) async {
    await setUpDemo();
    await openDemo(t, demoScreens['library']!, then: () async {
      const title = 'Cell biology';
      expect(find.text(title), findsWidgets);
      await t.enterText(find.byType(TextField).first, '$title ');
      await t.pump();
      expect(find.text(title), findsWidgets);
    });
  });

  // Liked in a list, unliked on the post's own page: the list kept the heart
  // red, also after a refresh.
  testWidgets('a refreshed list shows the like as the server has it', (t) async {
    await setUpDemo();
    Widget list(Post post) => _app(Scaffold(body: ListView(children: [PostCard(post: post)])));
    await FakeApi((_) => {'liked': true, 'likes_count': 1}).run(() async {
      await t.pumpWidget(list(Post.fromJson(_post(1))));
      await t.tap(find.byIcon(Icons.favorite_border_rounded));
      await _settle(t);
      expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);

      await t.pumpWidget(list(Post.fromJson(_post(1))));
      await _settle(t);
      expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
    });
  });
}
