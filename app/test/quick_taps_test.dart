// Two quick taps, or something changed while an older answer is still on its
// way: what the phone shows must be what the server has.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:ilays_flutter/Utils/app_initializer.dart';
import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/study/study_set_detail_screen.dart';

import 'helpers/fake_api.dart';

const _set = {
  'id': 5,
  'title': 'Cells',
  'user_id': 9,
  'visible_to': 'everyone',
  'flashcards': [
    {'id': 1, 'term': 'a', 'definition': 'b'},
    {'id': 2, 'term': 'c', 'definition': 'd'},
  ],
};

const _me = {'id': 1, 'uid': 'u1', 'name': 'Old Name', 'email': 'a@b.c'};

void main() {
  setUp(setUpFakeApp);

  /// The first save answers late (or not at all), a second one at once.
  Future<void> tapTwice(WidgetTester t, {required bool offline}) async {
    var saved = false;
    await http.runWithClient(() async {
      await t.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => UserProvider(),
          child: MaterialApp(home: StudySetDetailScreen(set: StudySet.fromJson(_set))),
        ),
      );
      await t.pump(const Duration(seconds: 2));
      await t.tap(find.byIcon(Icons.bookmark_border_rounded));
      await t.pump(const Duration(milliseconds: 100));
      await t.tap(find.byIcon(Icons.bookmark_rounded));
      for (var i = 0; i < 60; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      final shown = find.byIcon(Icons.bookmark_rounded).evaluate().isNotEmpty;
      expect(shown, saved, reason: 'shown: $shown, on the server: $saved');
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 5));
    }, () => MockClient((req) async {
      if (req.url.path.endsWith('study-sets/5/bookmark')) {
        final on = req.method == 'POST';
        await Future<void>.delayed(Duration(milliseconds: on ? 900 : 300));
        if (offline) throw const SocketException('no internet');
        saved = on;
      }
      return apiJson({'status': true, 'data': req.url.path.endsWith('study-sets/5') ? _set : null});
    }));
  }

  testWidgets('save and unsave quickly', (t) => tapTwice(t, offline: false));
  testWidgets('save and unsave quickly without internet', (t) => tapTwice(t, offline: true));

  Future<UserProvider> refreshWhile(Future<void> Function(UserProvider u) change) async {
    final user = UserProvider();
    await user.setUserData(_me);
    final answer = Completer<void>();
    await http.runWithClient(() async {
      final refresh = AppInitializer.refreshUserInBackground(user);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await change(user);
      answer.complete();
      await refresh;
    }, () => MockClient((req) async {
      await answer.future;
      return apiJson({'status': true, 'data': req.url.path.endsWith('user/me') ? _me : null});
    }));
    return user;
  }

  test('a late profile answer does not log you in again', () async {
    final user = await refreshWhile((u) => u.clearUserData());
    expect(user.isLoggedIn, isFalse);
  });

  test('a late profile answer does not bring the old name back', () async {
    final user = await refreshWhile((u) => u.setName('New Name'));
    expect(user.name, 'New Name');
  });

  test('without changes the new profile is used', () async {
    final user = await refreshWhile((u) async {});
    expect(user.name, 'Old Name');
  });
}
