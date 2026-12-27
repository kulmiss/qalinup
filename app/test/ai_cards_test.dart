// Cards from a photo or PDF: the button on the create-set screen, the
// upload, checking and editing the suggestions, errors and the limit.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';
import 'package:ilays_flutter/services/ai_cards_service.dart';
import 'package:ilays_flutter/services/api_service.dart';

import 'helpers/fake_api.dart';

Map<String, dynamic> _usage(int left, {int limit = 3, bool plus = false, bool on = true}) => {
  'enabled': on,
  'limit_per_month': limit,
  'used_this_month': limit - left,
  'remaining_this_month': left,
  'is_premium': plus,
};

const _cards = [
  {'term': 'Cell', 'definition': 'Unit of life'},
  {'term': 'DNA', 'definition': 'Genes'},
  {'term': 'Atom', 'definition': 'Smallest part'},
];

late File _pdf;

Widget _screen() => ChangeNotifierProvider(
  create: (_) => UserProvider(),
  child: ToastificationWrapper(
    child: MaterialApp(
      onGenerateRoute: AppRoutes.onGenerateRoute,
      home: const CreateSetScreen(),
    ),
  ),
);

/// Lets real file reads finish, then draws.
Future<void> _work(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _choosePdf(WidgetTester tester) async {
  await tester.tap(find.text('Make cards from photo or PDF'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.text('Choose a PDF'));
  await _work(tester);
}

/// Toasts and drafts leave timers behind.
Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 6));
}

String _text(WidgetTester tester, String label, int index) => tester
    .widget<EditableText>(
      find.descendant(
        of: find.widgetWithText(TextFormField, label).at(index),
        matching: find.byType(EditableText),
      ),
    )
    .controller
    .text;

void main() {
  late Directory dir;

  setUp(() async {
    await setUpFakeApp();
    AiCardsService.usage.value = null;
    dir = Directory.systemTemp.createTempSync('ai_cards');
    _pdf = File('${dir.path}/notes.pdf')..writeAsStringSync('%PDF-1.4 test');
    AiCardsService.pdfPicker = () async => _pdf;
    AiCardsService.photoPicker = (_) async => null;
  });

  tearDown(() => dir.deleteSync(recursive: true));

  group('service', () {
    test('sends the file, tells the progress, returns the cards', () async {
      final api = FakeApi((_) => {'cards': _cards, ..._usage(2)});
      final progress = <double>[];
      await api.run(() async {
        final cards = await AiCardsService.makeCards(_pdf, onProgress: progress.add);
        expect(cards.length, 3);
        expect(cards.first, (term: 'Cell', definition: 'Unit of life'));
      });
      expect(api.calls.single.method, 'POST');
      expect(api.calls.single.path, 'ai/cards');
      expect(progress.last, 1.0);
      expect(progress, orderedEquals([...progress]..sort()));
      expect(AiCardsService.usage.value!.label, '2 of 3 free this month');
    });

    test('a PDF over 10 MB is not even uploaded', () async {
      final big = File('${dir.path}/big.pdf');
      big.openSync(mode: FileMode.write)
        ..truncateSync(10 * 1024 * 1024 + 1)
        ..closeSync();
      final api = FakeApi((_) => null);
      await api.run(() async {
        await expectLater(
          AiCardsService.makeCards(big),
          throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('10 MB'))),
        );
      });
      expect(api.calls, isEmpty);
    });

    test('the AI being down is not server maintenance', () async {
      final api = FakeApi((_) => apiJson({'status': false, 'ai_unavailable': true, 'message': 'Try again'}, 503));
      ApiService.maintenancePayload = null;
      await api.run(() async {
        await expectLater(
          AiCardsService.makeCards(_pdf),
          throwsA(isA<ApiException>().having((e) => e.statusCode, 'code', 503)),
        );
      });
      expect(ApiService.maintenancePayload, isNull);
    });

    test('real maintenance still is', () async {
      final api = FakeApi((_) => apiJson({'message': 'Back soon'}, 503));
      await api.run(() async {
        await expectLater(AiCardsService.makeCards(_pdf), throwsA(isA<ApiException>()));
      });
      expect(ApiService.maintenancePayload?['message'], 'Back soon');
      ApiService.maintenancePayload = null;
    });

    test('the limit answer brings the new numbers', () async {
      AiCardsService.usage.value = AiUsage.fromJson(_usage(1));
      final api = FakeApi((_) => apiJson({'message': 'Limit', 'limit_reached': true, 'data': _usage(0)}, 429));
      await api.run(() async {
        await expectLater(AiCardsService.makeCards(_pdf), throwsA(isA<ApiException>()));
      });
      expect(AiCardsService.usage.value!.used, isTrue);
    });

    test('odd answers', () {
      expect(AiCardsService.cardsFrom(null), isEmpty);
      expect(AiCardsService.cardsFrom('x'), isEmpty);
      expect(AiCardsService.cardsFrom([1, null, {'definition': 'x'}, {'term': 'A'}]), [(term: 'A', definition: '')]);
      expect(AiUsage.fromJson(null), isNull);
      expect(AiUsage.fromJson({'message': 'x'}), isNull);
      expect(AiUsage.fromJson(_usage(48, limit: 50, plus: true))!.label, '48 of 50 left this month');
    });
  });

  group('button', () {
    testWidgets('hidden on older servers and when turned off', (tester) async {
      final api = FakeApi((c) => c.path == 'ai/cards' ? apiJson({'message': 'Not found'}, 404) : <dynamic>[]);
      await api.run(() async {
        await tester.pumpWidget(_screen());
        await _work(tester);
        expect(api.to('ai/cards'), hasLength(1));
        expect(find.text('Make cards from photo or PDF'), findsNothing);

        AiCardsService.usage.value = AiUsage.fromJson(_usage(3, on: false));
        await tester.pump();
        expect(find.text('Make cards from photo or PDF'), findsNothing);
        await _finish(tester);
      });
    });

    testWidgets('camera and gallery open the right one; cancel does nothing', (tester) async {
      final asked = <ImageSource>[];
      AiCardsService.photoPicker = (s) async {
        asked.add(s);
        return null;
      };
      final api = FakeApi((c) => c.path == 'ai/cards' ? _usage(3) : <dynamic>[]);
      await api.run(() async {
        await tester.pumpWidget(_screen());
        await _work(tester);
        expect(find.text('3 of 3 free this month'), findsOneWidget);
        for (final choice in ['Take a photo', 'Choose from gallery']) {
          await tester.tap(find.text('Make cards from photo or PDF'));
          await tester.pumpAndSettle();
          await tester.tap(find.text(choice));
          await _work(tester);
        }
        expect(asked, [ImageSource.camera, ImageSource.gallery]);
        expect(find.byType(CreateSetScreen), findsOneWidget);
        await _finish(tester);
      });
    });

    testWidgets('a file that cannot be opened shows a message', (tester) async {
      AiCardsService.pdfPicker = () async => throw const FileSystemException('no');
      final api = FakeApi((c) => c.path == 'ai/cards' ? _usage(3) : <dynamic>[]);
      await api.run(() async {
        await tester.pumpWidget(_screen());
        await _work(tester);
        await _choosePdf(tester);
        expect(find.text("Couldn't open the file"), findsOneWidget);
        await _finish(tester);
      });
    });
  });

  testWidgets('the whole way: PDF, edit, delete, add to the set, save', (tester) async {
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final api = FakeApi((c) {
      if (c.path == 'ai/cards') return c.method == 'GET' ? _usage(3) : {'cards': _cards, ..._usage(2)};
      if (c.path == 'study-sets') return {'id': 9, 'title': c.body['title'], 'flashcards': <dynamic>[]};
      return <dynamic>[];
    });
    await api.run(() async {
      await tester.pumpWidget(_screen());
      await _work(tester);
      // One card typed by hand stays; the empty one is filled.
      await tester.enterText(find.widgetWithText(TextFormField, 'Term').first, 'Mine');

      await _choosePdf(tester);
      expect(find.text('Add 3 cards to the set'), findsOneWidget);

      await tester.enterText(find.widgetWithText(TextField, 'Term').first, 'The cell');
      await tester.tap(find.byTooltip('Delete card').at(1)); // DNA
      await tester.pump();
      await tester.tap(find.text('Add 2 cards to the set'));
      await _work(tester);

      expect(find.byType(CreateSetScreen), findsOneWidget);
      expect(find.text('2 of 3 free this month'), findsOneWidget);
      expect([for (var i = 0; i < 3; i++) _text(tester, 'Term', i)], ['Mine', 'The cell', 'Atom']);
      expect(find.widgetWithText(TextFormField, 'Term'), findsNWidgets(3));
      // Nothing is saved until the user saves the set.
      expect(api.to('study-sets'), isEmpty);

      await tester.enterText(find.widgetWithText(TextFormField, 'Definition').first, 'by hand');
      await tester.enterText(find.byType(TextFormField).first, 'Biology');
      await tester.pump(const Duration(seconds: 5)); // the toast leaves
      await tester.tap(find.byTooltip('Save Set'));
      await _work(tester);

      final saved = api.to('study-sets').single.body;
      expect(saved['title'], 'Biology');
      expect((saved['flashcards'] as List).map((c) => '${c['term']}: ${c['definition']}'), [
        'Mine: by hand',
        'The cell: Unit of life',
        'Atom: Smallest part',
      ]);
      await _finish(tester);
    });
  });

  testWidgets('empty suggestions must be filled in; leaving asks first', (tester) async {
    final api = FakeApi((c) => c.path == 'ai/cards'
        ? (c.method == 'GET' ? _usage(3) : {'cards': [_cards.first], ..._usage(2)})
        : <dynamic>[]);
    await api.run(() async {
      await tester.pumpWidget(_screen());
      await _work(tester);
      await _choosePdf(tester);

      await tester.enterText(find.widgetWithText(TextField, 'Definition').first, '  ');
      await tester.tap(find.text('Add 1 card to the set'));
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, 'Definition').first, 'Fixed');
      await tester.pump();
      expect(find.text('Required'), findsNothing);

      await tester.binding.handlePopRoute(); // the phone's back button
      await tester.pumpAndSettle();
      expect(find.text('Leave without adding?'), findsOneWidget);
      await tester.tap(find.text('Stay'));
      await tester.pumpAndSettle();
      expect(find.text('Add 1 card to the set'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      expect(find.text('Cards from your notes'), findsNothing);
      expect(_text(tester, 'Term', 0), '');
      await _finish(tester);
    });
  });

  group('errors', () {
    Future<void> tryOnce(WidgetTester tester, Object? Function(ApiCall) post, Future<void> Function(FakeApi) check) async {
      final api = FakeApi((c) => c.path == 'ai/cards'
          ? (c.method == 'GET' ? _usage(1) : post(c))
          : <dynamic>[]);
      await api.run(() async {
        await tester.pumpWidget(_screen());
        await _work(tester);
        await _choosePdf(tester);
        await check(api);
        await _finish(tester);
      });
    }

    testWidgets('no text found: choose another file', (tester) async {
      const message = "We couldn't find any text to turn into cards.";
      await tryOnce(tester, (_) => apiJson({'message': message}, 422), (_) async {
        expect(find.text(message), findsOneWidget);
        expect(find.text('Try again'), findsNothing);
        await tester.tap(find.text('Choose another file'));
        await tester.pumpAndSettle();
        expect(find.text('Make cards from photo or PDF'), findsOneWidget);
      });
    });

    testWidgets('AI down or offline: try again works with the same file', (tester) async {
      var tries = 0;
      await tryOnce(tester, (_) {
        tries++;
        if (tries == 1) return apiJson({'message': 'AI is busy', 'ai_unavailable': true}, 503);
        if (tries == 2) throw const SocketException('offline');
        return {'cards': _cards, ..._usage(0)};
      }, (_) async {
        expect(find.text('AI is busy'), findsOneWidget);
        await tester.tap(find.text('Try again'));
        await _work(tester);
        expect(find.text('No internet connection.'), findsOneWidget);
        await tester.tap(find.text('Try again'));
        await _work(tester);
        expect(find.text('Add 3 cards to the set'), findsOneWidget);
      });
    });

    testWidgets('limit reached while sending: message and Get Plus', (tester) async {
      await tryOnce(
        tester,
        (_) => apiJson({'message': 'All used', 'limit_reached': true, 'premium_required': true, 'data': _usage(0)}, 429),
        (_) async {
          expect(find.text('All used'), findsOneWidget);
          expect(find.text('Get Plus'), findsOneWidget);
          expect(find.text('Try again'), findsNothing);
        },
      );
    });
  });

  testWidgets('limit already reached: no file is asked or sent', (tester) async {
    for (final plus in [false, true]) {
      final api = FakeApi((c) => c.path == 'ai/cards' ? _usage(0, plus: plus) : <dynamic>[]);
      await api.run(() async {
        await tester.pumpWidget(_screen());
        await _work(tester);
        await tester.tap(find.text('Make cards from photo or PDF'));
        await tester.pumpAndSettle();
        expect(find.text("You've used them all this month"), findsOneWidget);
        expect(find.text('Get Plus'), plus ? findsNothing : findsOneWidget);
        expect(api.calls.where((c) => c.method == 'POST'), isEmpty);
        await _finish(tester);
      });
    }
  });

  testWidgets('fits a small phone with big text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final api = FakeApi((c) => c.path == 'ai/cards'
        ? (c.method == 'GET' ? _usage(3) : {'cards': _cards, ..._usage(2)})
        : <dynamic>[]);
    await api.run(() async {
      await tester.pumpWidget(_screen());
      await _work(tester);
      await tester.ensureVisible(find.text('Make cards from photo or PDF'));
      await _choosePdf(tester);
      expect(find.text('Add 3 cards to the set'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _finish(tester);
    });
  });

}
