// A Speed Round opened from a challenge link or a "beat your score" push:
// the answers and the study session were never saved.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/screens/games/match_screen.dart';
import 'package:ilays_flutter/screens/games/speed_round_screen.dart';
import 'package:ilays_flutter/screens/study/study_set_detail_screen.dart';
import 'package:ilays_flutter/services/deep_link_service.dart';

import 'helpers/demo_screens.dart';

const _set = {
  'id': 77, 'user_id': 9, 'title': 'Words', 'visible_to': 'everyone', 'editable_by': 'just_me',
  'flashcards': [
    {'id': 1, 'study_set_id': 77, 'term': 'red', 'definition': 'colour', 'position': 0},
    {'id': 2, 'study_set_id': 77, 'term': 'sun', 'definition': 'star', 'position': 1},
  ],
  'modes_played': <String>[],
};

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(setUpDemo);

  testWidgets('Speed Round from a challenge: answers and session are saved', (t) async {
    final sent = <String>[];
    await openDemo(t, () => const Scaffold(), answer: (c) {
      if (c.method == 'POST') sent.add(c.path);
      return c.path == 'study-sets/77' ? _set : demoAnswer(c);
    }, then: () async {
      DeepLinkService.openSet(77, play: 'speed');
      await _settle(t);
      expect(find.byType(SpeedRoundScreen), findsOneWidget);
      await t.tap(find.byType(FilledButton).first);
      await t.pump();
      await t.tap(find.text('red').last);
      await _settle(t);

      // Leave: back on the set page.
      Navigator.of(t.element(find.byType(SpeedRoundScreen))).pop();
      await _settle(t);
      expect(find.byType(SpeedRoundScreen), findsNothing);
      expect(find.byType(StudySetDetailScreen), findsOneWidget);
      expect(sent, contains('study-sessions'));
      expect(sent, contains('flashcards/progress'));
    });
  });

  testWidgets('Match opens too; a game that is locked does not', (t) async {
    for (final (played, there) in [(<String>[], findsOneWidget), (['match'], findsNothing)]) {
      await openDemo(t, () => const Scaffold(), answer: (c) {
        return c.path == 'study-sets/77' ? {..._set, 'modes_played': played} : demoAnswer(c);
      }, then: () async {
        DeepLinkService.openSet(77, play: 'match');
        await _settle(t);
        expect(find.byType(MatchScreen), there);
        rootNavigatorKey.currentState!.popUntil((r) => r.isFirst);
        await _settle(t);
      });
    }
  });
}
