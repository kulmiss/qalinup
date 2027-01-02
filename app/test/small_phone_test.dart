// A small phone, big letters and an open keyboard: every button must still
// be reachable, nothing cut off. (Found by tool/monkey_test.dart.)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/screens/social/create_post_screen.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';

import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/widgets/study_set_widgets.dart';
import 'package:ilays_flutter/widgets/topic_picker.dart';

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

  testWidgets('waiting for the payment, with very big letters', (tester) async {
    await small(
      tester,
      'premium',
      () async {
        await tap(tester, find.textContaining('Plus').last);
        await tester.enterText(find.byType(TextField), '615123456');
        await tap(tester, find.textContaining('Pay \$'));
        expect(find.text('Amount'), findsOneWidget);
      },
      text: 1.6,
      answer: (call) => switch (call.path) {
        'subscription/subscribe' => {'reference': 'REF1', 'state': 'pending'},
        'subscription/payments/REF1' => {'state': 'pending'},
        _ => demoAnswer(call),
      },
    );
  });

  testWidgets('search takes at most 100 letters, like the server', (tester) async {
    final asked = <String>[];
    await small(
      tester,
      'search',
      () async {
        await tester.enterText(find.byType(TextField), 'a' * 150);
        await waitForDemo(tester, 1500);
        expect(asked, isNotEmpty);
        expect(asked.last, contains('q=${'a' * 100}&'));
      },
      answer: (call) {
        if (call.path.startsWith('search?')) asked.add(call.path);
        return demoAnswer(call);
      },
    );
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

  testWidgets('a very long topic', (tester) async {
    await small(tester, 'create_post', () async {
      await tap(tester, find.text('Add topics'));
      await tester.enterText(find.byType(TextField).last, 'm' * 30);
      await waitForDemo(tester, 700);
      await tap(tester, find.textContaining('Create #'));
      expect(find.byType(TopicChip), findsWidgets);
    }, text: 1.6);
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

  testWidgets('a card with a picture, seen big', (tester) async {
    await FakeApi((_) => null).run(() async {
      tester.view
        ..physicalSize = const Size(360, 600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        home: Builder(
          builder: (c) => TextButton(
            onPressed: () => showCardPreview(
              c,
              Flashcard.fromJson(const {
                'id': 1,
                'term': 'Cell',
                'definition': 'The smallest part of life',
                'image_path': 'flashcards/1/a.jpg',
              }),
            ),
            child: const Text('Open'),
          ),
        ),
      ));
      await tester.tap(find.text('Open'));
      await waitForDemo(tester, 500);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Close'));
      await waitForDemo(tester, 500);
      expect(find.byType(Dialog), findsNothing);
    });
  });

  // Two apps on one screen: the window is only half as high.
  testWidgets('Speed Round in a low window', (tester) async {
    await openDemo(
      tester,
      demoScreens['speed']!,
      size: const Size(360, 380),
      textScale: 1,
      answer: demoAnswer,
      then: () async {
        await tap(tester, find.textContaining('Start'));
        final options = find.byWidgetPredicate((w) => '${w.runtimeType}' == '_OptionButton');
        expect(options, findsNWidgets(4));
        await tester.ensureVisible(options.last);
        await tester.pump();
        expect(options.last.hitTestable(), findsOneWidget);
      },
    );
  });
}
