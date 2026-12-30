// The first list of topics is kept while the app is open. Without internet
// that was an empty list: no topics until the app was started again.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/screens/onboarding/onboarding_screen.dart';
import 'package:ilays_flutter/services/study_log_service.dart';
import 'package:ilays_flutter/services/topic_service.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

const _topics = [
  {'id': 1, 'name': 'Biology', 'slug': 'biology'},
  {'id': 2, 'name': 'Physics', 'slug': 'physics'},
];

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(setUpDemo);

  test('topics: asked again after a try without internet, then kept', () async {
    var online = false;
    final api = FakeApi((c) => online ? _topics : throw const SocketException('off'));
    await api.run(() async {
      expect(await TopicService.popular(), isEmpty);
      online = true;
      expect(await TopicService.popular(), hasLength(2));
      final asked = api.calls.length;
      expect(await TopicService.popular(), hasLength(2));
      expect(api.calls, hasLength(asked));
    });
  });

  testWidgets('onboarding: no internet at the start, topics are there at their step', (t) async {
    var online = false;
    await openDemo(t, () => const OnboardingScreen(), answer: (c) {
      if (!c.path.startsWith('topics')) return demoAnswer(c);
      return online ? _topics : throw const SocketException('off');
    }, then: () async {
      await _settle(t);
      online = true;
      await t.tap(find.text('Get started'));
      await _settle(t);
      for (final pick in ['Somalia', 'Grade 8', 'Pass my exams']) {
        await t.tap(find.text(pick));
        await t.pump();
        await t.tap(find.text('Continue'));
        await _settle(t);
      }
      expect(find.text('Biology'), findsOneWidget);
    });
  });

  test('a round left open for days is one day at most', () {
    int seconds(Duration d) =>
        StudyLogService.item(setId: 1, cardsStudied: 3, duration: d).$2['duration_seconds'] as int;
    expect(seconds(const Duration(minutes: 2)), 120);
    expect(seconds(const Duration(days: 3)), 86400);
    expect(seconds(const Duration(seconds: -40)), 0);
  });
}
