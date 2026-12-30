// "Check your connection" was also shown when the internet was fine and the
// server had said why it didn't work.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/models/post.dart';
import 'package:ilays_flutter/screens/settings/report_problem_screen.dart';
import 'package:ilays_flutter/widgets/post_card.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(setUpDemo);

  testWidgets('a problem report that is refused says why', (t) async {
    await openDemo(t, () => const ReportProblemScreen(), answer: (c) {
      if (c.path != 'support/report') return demoAnswer(c);
      return apiJson({'status': false, 'message': 'Too many reports today'}, 429);
    }, then: () async {
      await _settle(t);
      await t.enterText(find.byType(TextField), 'The app froze');
      await t.pump();
      await t.ensureVisible(find.text('Send report'));
      await t.tap(find.text('Send report'));
      await _settle(t);
      expect(find.text('Too many reports today'), findsOneWidget);
      expect(find.text('The app froze'), findsOneWidget);
      await t.pump(const Duration(seconds: 10));
      await _settle(t);
    });
  });

  testWidgets('a like on a deleted post says why', (t) async {
    final post = Post.fromJson(const {
      'id': 5, 'user_id': 9, 'body': 'Hello', 'visible_to': 'everyone',
      'created_at': '2026-01-01T00:00:00Z', 'likes_count': 0,
    });
    await openDemo(t, () => Scaffold(body: ListView(children: [PostCard(post: post)])), answer: (c) {
      if (!c.path.endsWith('/like')) return demoAnswer(c);
      return apiJson({'status': false, 'message': 'Post not found'}, 404);
    }, then: () async {
      await _settle(t);
      await t.tap(find.byIcon(Icons.favorite_border_rounded).first);
      await _settle(t);
      expect(find.text('Post not found'), findsOneWidget);
      await t.pump(const Duration(seconds: 10));
      await _settle(t);
    });
  });
}
