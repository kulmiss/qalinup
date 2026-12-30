// Slow internet: the server saved it, but the answer never came. The person
// taps the button again: that must not make a second post, and a set must not
// end in "You already have this set".
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/social/create_post_screen.dart';
import 'package:ilays_flutter/screens/study/ai_cards_screen.dart';
import 'package:ilays_flutter/screens/study/collection_screen.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';

import 'helpers/fake_api.dart';

Object? _result;

Widget _open(Widget screen) => ChangeNotifierProvider(
  create: (_) => UserProvider(),
  child: MaterialApp(
    home: Builder(
      builder: (c) => TextButton(
        onPressed: () async => _result = await Navigator.push<Object>(c, MaterialPageRoute(builder: (_) => screen)),
        child: const Text('Open'),
      ),
    ),
  ),
);

String? _clientId(http.Request req) =>
    RegExp(r'name="client_id"\s+([0-9a-f-]{36})').firstMatch(req.body)?.group(1);

Future<void> _wait(WidgetTester t) async {
  for (var i = 0; i < 15; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(() async {
    _result = null;
    await setUpFakeApp();
  });

  testWidgets('a post sent again keeps its id, a changed one gets a new id', (t) async {
    final ids = <String?>[];
    await http.runWithClient(() async {
      await t.pumpWidget(_open(const CreatePostScreen()));
      Future<void> open() async {
        await t.tap(find.text('Open'));
        await _wait(t);
      }

      Future<void> post() async {
        await t.tap(find.text('Post'));
        await _wait(t);
      }

      await open();
      await t.enterText(find.byType(TextField).first, 'Hello');
      await _wait(t);
      await post();
      await post();

      // Closed and opened again: the draft still knows.
      await t.pumpWidget(const SizedBox());
      await _wait(t);
      await t.pumpWidget(_open(const CreatePostScreen()));
      await open();
      await post();

      await t.enterText(find.byType(TextField).first, 'Hello you');
      await _wait(t);
      await post();
      await t.pump(const Duration(seconds: 10)); // toasts
    }, () => MockClient((req) async {
      if (req.method != 'POST') return apiJson({'status': true, 'data': []});
      ids.add(_clientId(req));
      throw TimeoutException('slow');
    }));

    expect(ids, hasLength(4));
    expect(ids.first, isNotNull);
    expect(ids.take(3).toSet(), hasLength(1));
    expect(ids.last, isNot(ids.first));
  });

  testWidgets('cards from a photo or PDF: tried again with the same id', (t) async {
    final dir = Directory.systemTemp.createTempSync('sent_twice');
    addTearDown(() => dir.deleteSync(recursive: true));
    final pdf = File('${dir.path}/notes.pdf')..writeAsStringSync('%PDF-1.4 test');
    final ids = <String?>[];
    Future<void> work() async {
      for (var i = 0; i < 8; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await http.runWithClient(() async {
      await t.pumpWidget(_open(AiCardsScreen(file: pdf)));
      await t.tap(find.text('Open'));
      await work();
      await t.tap(find.text('Try again'));
      await work();
    }, () => MockClient((req) async {
      ids.add(_clientId(req));
      throw TimeoutException('slow');
    }));

    expect(ids, hasLength(2));
    expect(ids.first, isNotNull);
    expect(ids.last, ids.first);
  });

  Future<void> saveSet(WidgetTester t, {required int slowAnswers}) async {
    t.view.physicalSize = const Size(1080, 3000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    var saves = 0;
    await http.runWithClient(() async {
      await t.pumpWidget(_open(const CreateSetScreen()));
      await t.tap(find.text('Open'));
      await _wait(t);
      final fields = find.byType(TextFormField);
      for (var i = 0; i < t.widgetList(fields).length; i++) {
        await t.enterText(fields.at(i), 'Text $i');
      }
      for (var i = 0; i <= slowAnswers; i++) {
        await t.tap(find.byTooltip('Save Set'));
        await _wait(t);
      }
      await t.pump(const Duration(seconds: 10)); // toasts
    }, () => MockClient((req) async {
      if (req.method == 'POST') {
        if (saves++ < slowAnswers) throw TimeoutException('slow');
        return apiJson({
          'status': false,
          'message': 'You already have this set.',
          'duplicate': true,
          'data': {'existing_id': 77},
        }, 422);
      }
      return apiJson({
        'status': true,
        'data': req.url.path.endsWith('study-sets/77') ? {'id': 77, 'user_id': 1, 'title': 'Text 0', 'flashcards': []} : [],
      });
    }));
  }

  testWidgets('a set that was saved without an answer is finished by saving again', (t) async {
    await saveSet(t, slowAnswers: 1);
    expect((_result as StudySet?)?.id, 77);
  });

  testWidgets('a set you really have already is still refused', (t) async {
    await saveSet(t, slowAnswers: 0);
    expect(_result, isNull);
    expect(find.byType(CreateSetScreen), findsOneWidget);
  });

  /// Opens the set's menu in the library and deletes it.
  Future<void> deleteSet(WidgetTester t, http.Response Function() answer, {bool reloaded = false}) async {
    t.view.physicalSize = const Size(1080, 3000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    var sets = [
      for (var id = 1; id <= 2; id++)
        {'id': id, 'user_id': 1, 'title': 'Set $id', 'visible_to': 'everyone', 'created_at': '2026-01-01T00:00:00Z'},
    ];
    await http.runWithClient(() async {
      await t.pumpWidget(ChangeNotifierProvider(
        create: (_) => UserProvider(),
        child: const MaterialApp(home: Scaffold(body: CollectionScreen())),
      ));
      await _wait(t);
      await t.tap(find.text('Your flashcards'));
      await _wait(t);
      await t.tap(find.byType(PopupMenuButton<String>).last);
      await _wait(t);
      await t.tap(find.text('Delete set'));
      await _wait(t);
      if (reloaded) {
        sets = [];
        CollectionScreen.refresh(); // the list is loaded again under the question
        await _wait(t);
      }
      await t.tap(find.text('Delete'));
      await _wait(t);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 10)); // toasts
    }, () => MockClient((req) async {
      if (req.method == 'DELETE') return answer();
      return apiJson({'status': true, 'data': req.url.path.endsWith('/study-sets') ? sets : []});
    }));
  }

  testWidgets('deleting what is already gone is done, not an error', (t) async {
    await deleteSet(t, () => apiJson({'status': false, 'message': 'Study set not found'}, 404));
    expect(find.text('Set 1'), findsOneWidget);
    expect(find.text('Set 2'), findsNothing);
  });

  testWidgets('a set that could not be deleted comes back', (t) async {
    await deleteSet(t, () => apiJson({'status': false, 'message': 'x'}, 500));
    expect(find.text('Set 1'), findsOneWidget);
    expect(find.text('Set 2'), findsOneWidget);
  });

  testWidgets('deleting while the list changed under it', (t) async {
    await deleteSet(t, () => apiJson({'status': false, 'message': 'x'}, 500), reloaded: true);
  });
}
