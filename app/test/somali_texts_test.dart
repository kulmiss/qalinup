// Half English texts in the Somali app: "Waxaad haysataa 3 sets …".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/l10n/l10n.dart';
import 'package:ilays_flutter/models/app_notification.dart';
import 'package:ilays_flutter/screens/games/study_games_screens.dart';
import 'package:ilays_flutter/screens/games/test_options_screen.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

final _english = RegExp(r'\b\d+ (sets?|terms?|cards?|players?)\b|^score$');

void main() {
  setUpAll(loadRealFonts);
  setUp(setUpDemo);
  tearDown(() => AppLang.code = 'en');

  Set<String> texts(WidgetTester t) => {
    for (final w in t.widgetList<Text>(find.byType(Text, skipOffstage: false)))
      w.data ?? w.textSpan?.toPlainText() ?? '',
  };

  for (final MapEntry(key: name, value: screen) in demoScreens.entries) {
    testWidgets(name, (t) async {
      final shown = <String, Set<String>>{};
      for (final language in ['en', 'so']) {
        AppLang.code = language;
        await openDemo(t, screen, size: const Size(390, 5000), then: () async {
          shown[language] = texts(t);
        });
      }
      // The same in both languages: typed by people (titles, names, posts).
      final own = shown['so']!.difference(shown['en']!);
      expect(own.where(_english.hasMatch), isEmpty);
    });
  }

  testWidgets('the end of a test', (t) async {
    AppLang.code = 'so';
    Future<void> tapAll(String label) async {
      while (find.text(label).evaluate().isNotEmpty) {
        await t.tap(find.text(label).first, warnIfMissed: false);
        await t.pump(const Duration(milliseconds: 700));
        await t.pump(const Duration(milliseconds: 700));
        if (find.text(tr('Continue')).evaluate().isEmpty) continue;
        await t.tap(find.text(tr('Continue')).first);
        await t.pump(const Duration(milliseconds: 700));
        await t.pump(const Duration(milliseconds: 700));
      }
    }

    TestSettings.last = TestSettings(types: {QType.written});
    await openDemo(t, demoScreens['test']!, size: const Size(390, 3000), then: () async {
      if (find.text(tr("Don't know")).evaluate().isEmpty) await t.tap(find.byType(FilledButton).last);
      await t.pump(const Duration(seconds: 1));
      await tapAll(tr("Don't know"));
      if (find.text(tr('See results')).evaluate().isNotEmpty) await t.tap(find.text(tr('See results')));
      await t.pump(const Duration(seconds: 2));
      expect(find.text(tr('Review your mistakes')), findsOneWidget);
      expect(texts(t).where(_english.hasMatch), isEmpty);
    });
  });

  testWidgets('Home without a streak', (t) async {
    AppLang.code = 'so';
    Object? answer(ApiCall c) => c.path.startsWith('home') ? {...demoAnswer(c) as Map, 'streak': 0} : demoAnswer(c);
    await openDemo(t, demoScreens['home']!, answer: answer, then: () async {
      expect(texts(t), contains(trf('You have {0} in progress', ['2 xirmo'])));
    });
  });

  // On a small phone with a big font size too: nothing may be cut off.
  testWidgets('the end of a Speed Round', (t) async {
    AppLang.code = 'so';
    final board = {
      'scores': [
        {'rank': 1, 'score': 9, 'best_streak': 3, 'is_me': false, 'user': {'id': 2, 'name': 'Omar'}},
      ],
      'total': 5, 'my_rank': null, 'my_best': null,
    };
    await openDemo(t, demoScreens['speed']!, size: const Size(360, 3000), textScale: 1.3, answer: (c) => c.path.contains('speed') ? board : demoAnswer(c), then: () async {
      await t.tap(find.byType(FilledButton).last);
      for (var i = 0; i < 80; i++) {
        await t.pump(const Duration(seconds: 1));
      }
      expect(texts(t), contains('5 ciyaartoy'));
      expect(texts(t).where(_english.hasMatch), isEmpty);
    });
  });

  test('a badge without a name', () {
    AppLang.code = 'so';
    expect(AppNotification.fromJson(const {'id': 1, 'type': 'achievement'}).action, isNot(contains('an achievement')));
  });
}
