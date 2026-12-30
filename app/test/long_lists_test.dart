// The server sends lists 20 at a time. The Library, profiles and "Add sets"
// showed only the first 20: a person with 45 sets never saw the other 25.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/Utils/constants.dart';
import 'package:ilays_flutter/screens/classes/class_add_sets_screen.dart';
import 'package:ilays_flutter/screens/classes/class_screen.dart';
import 'package:ilays_flutter/screens/social/user_profile_screen.dart';
import 'package:ilays_flutter/screens/study/collection_screen.dart';
import 'package:ilays_flutter/services/api_service.dart';
import 'package:ilays_flutter/services/class_service.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

Map<String, dynamic> _set(int id) => {
  'id': id, 'user_id': 1, 'title': 'Set no $id',
  'visible_to': 'everyone', 'editable_by': 'just_me',
  'last_studied_at': '2026-01-01T00:00:00Z', 'is_mine': true,
};

Map<String, dynamic> _post(int id) => {
  'id': id, 'user_id': 1, 'body': 'Post no $id',
  'visible_to': 'everyone', 'created_at': '2026-01-01T00:00:00Z',
};

/// Pages like the real server: 20, or per_page (50 at most).
Object? Function(ApiCall) _pages(String path, List<Map<String, dynamic>> all) => (c) {
  final uri = Uri.parse(c.path);
  if (c.method != 'GET' || uri.path != path) return demoAnswer(c);
  final size = int.parse(uri.queryParameters['per_page'] ?? '20').clamp(1, 50);
  final page = int.parse(uri.queryParameters['page'] ?? '1');
  return all.skip((page - 1) * size).take(size).toList();
};

final _class = StudyClass.fromJson(const {
  'id': 5, 'name': 'Biology', 'role': 'owner', 'members_count': 0, 'sets_count': 0,
  'join_code': 'ABC2345', 'join_url': 'https://api.test/c/ABC2345',
});

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(setUpDemo);

  final sets = [for (var i = 1; i <= 45; i++) _set(i)];
  final posts = [for (var i = 1; i <= 45; i++) _post(i)];

  final screens = <String, (String, List<Map<String, dynamic>>, Widget Function(), String?, String)>{
    'Library, Recent': ('study-sets/recent', sets, () => const Scaffold(body: CollectionScreen()), null, 'Set no 45'),
    'Library, Saved': ('study-sets/saved', sets, () => const Scaffold(body: CollectionScreen()), 'Saved', 'Set no 45'),
    'Library, Your flashcards': ('study-sets', sets, () => const Scaffold(body: CollectionScreen()), 'Your flashcards', 'Set no 45'),
    'Library, Your posts': ('posts', posts, () => const Scaffold(body: CollectionScreen()), 'Your posts', 'Post no 45'),
    'profile, sets': ('users/2/sets', sets, () => const UserProfileScreen(userId: 2), null, 'Set no 45'),
    'class, Add sets': ('study-sets', sets, () => ClassAddSetsScreen(studyClass: _class), null, 'Set no 45'),
  };

  for (final MapEntry(key: name, value: (path, all, screen, tab, last)) in screens.entries) {
    testWidgets('$name: the oldest of 45 is there', (t) async {
      await openDemo(t, screen, answer: _pages(path, all), then: () async {
        await _settle(t);
        if (tab != null) {
          await t.ensureVisible(find.text(tab));
          await t.tap(find.text(tab));
          await _settle(t);
        }
        for (var i = 0; i < 40 && find.text(last).evaluate().isEmpty; i++) {
          await t.dragFrom(const Offset(195, 700), const Offset(0, -500));
          await _settle(t);
        }
        expect(find.text(last), findsOneWidget);
      });
    });
  }

  test('every page once, in order; a short list is asked for once', () async {
    for (final (n, asked) in [(0, 1), (19, 1), (20, 2), (49, 2), (50, 3), (120, 4)]) {
      await setUpFakeApp();
      final api = FakeApi(_pages('study-sets', [for (var i = 1; i <= n; i++) _set(i)]));
      await api.run(() async {
        final got = await ApiService().getAll('study-sets');
        expect([for (final s in got) s['id']], [for (var i = 1; i <= n; i++) i]);
      });
      expect(api.calls, hasLength(asked), reason: '$n sets');
    }
  });

  test('a new set made meanwhile moves the pages: nothing is there twice', () async {
    final all = [for (var i = 1; i <= 70; i++) _set(i)];
    final api = FakeApi((c) {
      if (c.path.endsWith('page=2')) all.insert(0, _set(100));
      return _pages('study-sets', all)(c);
    });
    await api.run(() async {
      final ids = [for (final s in await ApiService().getAll('study-sets')) s['id']];
      expect(ids.toSet(), hasLength(ids.length));
      expect(ids, hasLength(70));
    });
  });

  test('a server that ignores "page" does not make the app ask for ever', () async {
    final api = FakeApi((c) => [for (var i = 1; i <= 50; i++) _set(i)]);
    await api.run(() async {
      expect(await ApiService().getAll('study-sets'), hasLength(50));
    });
    expect(api.calls.length, lessThan(5));
  });

  test('internet gone after the first page: the first 20 stay, not an error', () async {
    final pages = _pages('study-sets', sets);
    final api = FakeApi((c) => c.path == 'study-sets' ? pages(c) : throw const SocketException('off'));
    await api.run(() async {
      expect(await ApiService().getAll('study-sets'), hasLength(20));
    });
  });

  test('offline later: the whole list comes from the phone', () async {
    var offline = false;
    final pages = _pages('study-sets', [for (var i = 1; i <= 70; i++) _set(i)]);
    final api = FakeApi((c) => offline ? throw const SocketException('off') : pages(c));
    await api.run(() async {
      await ApiService().getAll('study-sets');
      offline = true;
      expect(await ApiService().getAll('study-sets'), hasLength(70));
    });
  });

  testWidgets('the class invite has the name of the app', (t) async {
    String? shared;
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      shared = (call.arguments as Map)['text'] as String?;
      return 'ok';
    });
    addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null));
    final name = Constants.appNameStill;
    Constants.appNameStill = 'QalinUp';
    addTearDown(() => Constants.appNameStill = name);

    await openDemo(t, () => ClassScreen(summary: _class), answer: (c) => c.path == 'classes/5'
        ? {'id': 5, 'name': 'Biology', 'role': 'owner', 'members_count': 0, 'sets_count': 0,
           'join_code': 'ABC2345', 'join_url': 'https://api.test/c/ABC2345', 'sets': <Object>[]}
        : demoAnswer(c), then: () async {
      await _settle(t);
      await t.tap(find.byIcon(Icons.share_rounded).first);
      await _settle(t);
    });
    expect(shared, 'Join my class "Biology" on QalinUp. Code: ABC2345\nhttps://api.test/c/ABC2345');
  });
}
