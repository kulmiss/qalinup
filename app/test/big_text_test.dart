// Big font sizes, and Home in Somali.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:ilays_flutter/l10n/l10n.dart';
import 'package:ilays_flutter/screens/games/memory_screen.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

/// The demo answers: sets with a long title and without topics.
Object? _longTitles(ApiCall c) {
  Object? change(Object? v) => switch (v) {
    Map() => {
      for (final e in v.entries)
        if (e.key == 'title') 'title': 'The parts of a plant cell and what they do' else if (e.key != 'topics') e.key: change(e.value),
    },
    List() => [for (final x in v) change(x)],
    _ => v,
  };
  final answer = demoAnswer(c);
  return answer is http.Response || !c.path.startsWith('home') ? answer : change(answer);
}

Future<void> _scrollDown(WidgetTester t, void Function() look) async {
  for (var i = 0; i < 14; i++) {
    look();
    await t.dragFrom(const Offset(195, 700), const Offset(0, -350));
    await t.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUpAll(loadRealFonts);
  setUp(setUpDemo);

  // A box that is too small for its text fails the test by itself.
  for (final size in [1.3, 1.6, 2.0]) {
    testWidgets('font size x$size: nothing is cut off', (t) async {
      await openDemo(t, demoScreens['home']!, textScale: size, answer: _longTitles, then: () => _scrollDown(t, () {}));
    });
  }

  for (final game in ['match', 'speed']) {
    testWidgets('$game with the biggest font size, in Somali', (t) async {
      AppLang.code = 'so';
      addTearDown(() => AppLang.code = 'en');
      await openDemo(t, demoScreens[game]!, size: const Size(360, 740), textScale: 2, then: () async {});
    });
  }

  testWidgets('the end of Memory with the biggest font size on a small phone', (t) async {
    AppLang.code = 'so';
    addTearDown(() => AppLang.code = 'en');
    final three = demoCards.take(3).toList();
    await openDemo(t, () => MemoryScreen(title: 'Demo', cards: three), size: const Size(320, 568), textScale: 2, then: () async {
      Finder closed(int i) => find.byKey(ValueKey('closed-$i'));
      for (var i = 0; i < 6; i++) {
        for (var j = i + 1; j < 6; j++) {
          if (closed(i).evaluate().isEmpty || closed(j).evaluate().isEmpty) continue;
          await t.tap(closed(i));
          await t.pump();
          await t.tap(closed(j));
          for (var k = 0; k < 14; k++) {
            await t.pump(const Duration(milliseconds: 100));
          }
        }
      }
      expect(find.byType(GridView), findsNothing); // all pairs found
      await t.pump(const Duration(seconds: 4));
    });
  });

  testWidgets('in Somali: the labels on the sets too', (t) async {
    AppLang.code = 'so';
    addTearDown(() => AppLang.code = 'en');
    final seen = <String>{};
    await openDemo(t, demoScreens['home']!, answer: _longTitles, then: () => _scrollDown(t, () {
      for (final w in t.widgetList<Text>(find.byType(Text, skipOffstage: false))) {
        seen.add(w.data ?? '');
      }
    }));
    expect(seen.intersection({'Trending', 'Popular'}), isEmpty);
    expect(seen, contains('Caan ah'));
  });
}
