// A profile opened without internet stayed without its name, its numbers and
// (your own) the Edit and Delete of a post, also after "Try again"; "Refresh"
// left the lists as they were.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/screens/social/user_profile_screen.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

Map<String, dynamic> _set(String title) => {
  'id': 7, 'user_id': 2, 'title': title,
  'visible_to': 'everyone', 'editable_by': 'just_me',
};

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(setUpDemo);

  late bool online;
  late String title;
  Object? answer(ApiCall c) {
    if (!c.path.startsWith('users/2')) return demoAnswer(c);
    if (!online) throw const SocketException('off');
    if (c.path.startsWith('users/2/sets')) return [_set(title)];
    if (c.path.startsWith('users/2/posts')) return [];
    return {'id': 2, 'name': 'Amina Test', 'is_me': false, 'sets_count': 37, 'posts_count': 4};
  }

  setUp(() {
    online = true;
    title = 'First title';
  });

  testWidgets('opened without internet: "Try again" brings the whole profile', (t) async {
    online = false;
    await openDemo(t, () => const UserProfileScreen(userId: 2), answer: answer, then: () async {
      await _settle(t);
      online = true;
      await t.tap(find.text('Try again'));
      await _settle(t);
      expect(find.text('First title'), findsOneWidget);
      expect(find.text('Amina Test'), findsWidgets);
      expect(find.text('37'), findsOneWidget);
    });
  });

  testWidgets('"Refresh" in the menu also loads the lists again', (t) async {
    await openDemo(t, () => const UserProfileScreen(userId: 2), answer: answer, then: () async {
      await _settle(t);
      title = 'Second title';
      await t.tap(find.byIcon(Icons.more_vert_rounded).first);
      await _settle(t);
      await t.tap(find.text('Refresh'));
      await _settle(t);
      expect(find.text('Second title'), findsOneWidget);
    });
  });

  testWidgets('a profile that is gone says so', (t) async {
    await openDemo(t, () => const UserProfileScreen(userId: 2), answer: (c) {
      if (c.path == 'users/2') return apiJson({'status': false, 'message': 'User not found'}, 404);
      if (c.path.startsWith('users/2')) return [];
      return demoAnswer(c);
    }, then: () async {
      await _settle(t);
      expect(find.text('User not found'), findsOneWidget);
    });
  });
}
