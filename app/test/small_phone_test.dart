// A small phone, big letters and an open keyboard: every button must still
// be reachable, nothing cut off. (Found by tool/monkey_test.dart.)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/screens/social/create_post_screen.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';

import 'helpers/demo_screens.dart';
import 'helpers/fake_api.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadRealFonts();
  });
  setUp(setUpDemo);

  /// Opens a screen on a 320x568 phone. A cut-off layout fails the test.
  Future<void> small(
    WidgetTester tester,
    String name,
    Future<void> Function() then, {
    double text = 1.3,
    Object? Function(ApiCall)? answer,
  }) => openDemo(
    tester,
    demoScreens[name]!,
    size: const Size(320, 568),
    textScale: text,
    answer: answer ?? demoAnswer,
    then: then,
  );

  Future<void> tap(WidgetTester tester, Finder what) async {
    await tester.ensureVisible(what);
    await tester.pump();
    await tester.tap(what);
    await waitForDemo(tester, 700);
  }

  void openKeyboard(WidgetTester tester) => tester.view.viewInsets = const FakeViewPadding(bottom: 240);

  testWidgets('the Pay button with the keyboard open', (tester) async {
    await small(tester, 'premium', () async {
      await tap(tester, find.textContaining('Plus').last);
      openKeyboard(tester);
      await waitForDemo(tester, 500);

      final pay = find.textContaining('Pay \$');
      expect(pay, findsOneWidget);
      await tester.ensureVisible(pay);
      await tester.pump();
      expect(pay.hitTestable(), findsOneWidget);
    });
  });

  testWidgets('who can see this post: all choices', (tester) async {
    await small(tester, 'create_post', () async {
      await tap(tester, find.text('Public'));
      await tap(tester, find.text('Only me'));
      expect(find.byType(CreatePostScreen), findsOneWidget);
      expect(find.text('Only me'), findsOneWidget);
    }, text: 1.6);
  });

  testWidgets('the topic picker with the keyboard open', (tester) async {
    await small(tester, 'create_post', () async {
      await tap(tester, find.text('Add topics'));
      openKeyboard(tester);
      await waitForDemo(tester, 500);
      await tap(tester, find.text('Done').last);
      expect(find.text('Done'), findsNothing);
    });
  });

  // Every screen with very big letters: with an answer, with a failing
  // server, and with a phone half covered by the keyboard.
  final servers = <String, Object? Function(ApiCall)>{
    'answer': demoAnswer,
    'failing server': (_) => apiJson({'status': false, 'message': 'Server Error'}, 500),
    'empty answer': emptyAnswer,
  };
  for (final name in demoScreens.keys) {
    for (final MapEntry(key: kind, value: answer) in servers.entries) {
      testWidgets('$name, $kind', (tester) async {
        await small(tester, name, () async {
          openKeyboard(tester);
          await waitForDemo(tester, 500);
        }, text: 1.6, answer: answer);
      });
    }
  }

  testWidgets('delete on a new card tapped twice removes one card', (tester) async {
    await openDemo(
      tester,
      () => const CreateSetScreen(),
      size: const Size(390, 1600),
      then: () async {
        await tap(tester, find.byTooltip('Add Card'));
        await tap(tester, find.byTooltip('Add Card'));
        final bins = find.byIcon(Icons.delete_outline);
        expect(bins, findsNWidgets(4));
        final at = tester.getCenter(bins.last);
        await tester.tapAt(at);
        await tester.tapAt(at); // before the screen is drawn again
        await waitForDemo(tester, 500);
        expect(bins, findsNWidgets(3));
      },
    );
  });

  testWidgets('delete on an AI card tapped twice', (tester) async {
    await openDemo(
      tester,
      demoScreens['ai_cards']!,
      then: () async {
        final bin = find.byTooltip('Delete card').first;
        final at = tester.getCenter(bin);
        await tester.tapAt(at);
        await tester.tapAt(at);
        await waitForDemo(tester, 500);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
