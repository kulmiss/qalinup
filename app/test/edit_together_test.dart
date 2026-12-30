// Two people, or two phones of one person, change the same set. A save must
// not undo what the other did, also when it starts from an old draft.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';

import 'helpers/fake_api.dart';

Map<String, dynamic> _set(Map<int, String> cards) => {
  'id': 5, 'user_id': 7, 'title': 'Cells', 'is_mine': true, 'can_edit': true,
  'visible_to': 'everyone', 'editable_by': 'everyone',
  'flashcards': [
    for (final (i, e) in cards.entries.indexed)
      {'id': e.key, 'term': e.value, 'definition': 'def ${e.value}', 'position': i},
  ],
};

void main() {
  setUp(setUpFakeApp);

  Future<void> open(WidgetTester t) async {
    await t.pumpWidget(ChangeNotifierProvider(
      create: (_) => UserProvider(),
      child: ToastificationWrapper(
        child: MaterialApp(
          home: Builder(builder: (c) => TextButton(
            onPressed: () => Navigator.push(c, MaterialPageRoute<void>(
              builder: (_) => CreateSetScreen(set: StudySet.fromJson(_set({}))),
            )),
            child: const Text('open'),
          )),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
  }

  Future<void> close(WidgetTester t) async {
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  }

  void bigScreen(WidgetTester t) {
    t.view.physicalSize = const Size(400, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
  }

  Finder field(String text) => find.widgetWithText(TextFormField, text);

  /// Saves, and gives what was sent.
  Future<Map<String, dynamic>> save(WidgetTester t, FakeApi api) async {
    await t.tap(find.byTooltip('Save Set'));
    await t.pump(const Duration(seconds: 1));
    return api.calls.lastWhere((c) => c.method == 'PUT').body;
  }

  testWidgets('a save says which cards were there and which were not touched', (t) async {
    bigScreen(t);
    final api = FakeApi((_) => _set({1: 'a', 2: 'b', 3: 'c'}));
    await api.run(() async {
      await open(t);
      await t.enterText(field('b'), 'b fixed');
      final body = await save(t, api);
      expect(body['loaded_card_ids'], [1, 2, 3]);
      expect(body['unchanged_card_ids'], [1, 3]);
      await close(t);
    });
  });

  testWidgets('an old draft keeps my change and gets the news of the others', (t) async {
    bigScreen(t);
    var cards = {1: 'a', 2: 'b', 3: 'c'};
    final api = FakeApi((_) => _set(cards));
    await api.run(() async {
      await open(t);
      await t.enterText(field('b'), 'b mine');
      await close(t); // left without saving

      // Meanwhile: a changed, c removed, d added.
      cards = {1: 'a new', 2: 'b', 4: 'd'};
      await open(t);
      expect(find.text('Unsaved changes restored'), findsOneWidget);
      final body = await save(t, api);
      expect([for (final c in body['flashcards'] as List) (c['id'], c['term'])], [(1, 'a new'), (2, 'b mine'), (4, 'd')]);
      expect(body['loaded_card_ids'], [1, 2, 4]);
      expect(body['unchanged_card_ids'], [1, 4]);
      await close(t);
    });
  });

  testWidgets('a new card that was saved without an answer is not there twice', (t) async {
    bigScreen(t);
    SharedPreferences.setMockInitialValues({
      'draft_set_5': jsonEncode({
        'title': 'Cells', 'description': '', 'visible_to': 'everyone', 'editable_by': 'everyone', 'topics': <Object>[],
        'loaded': [1, 2],
        'cards': [
          {'id': 1, 'unchanged': true, 'term': 'a', 'definition': 'def a'},
          {'id': 2, 'unchanged': true, 'term': 'b', 'definition': 'def b'},
          {'id': null, 'term': 'c ', 'definition': 'def c'},
        ],
      }),
    });
    final api = FakeApi((_) => _set({1: 'a', 2: 'b', 3: 'c'}));
    await api.run(() async {
      await open(t);
      final body = await save(t, api);
      expect([for (final c in body['flashcards'] as List) c['id']], [1, 2, 3]);
      await close(t);
    });
  });

  testWidgets('a draft of an older app opens as before', (t) async {
    bigScreen(t);
    SharedPreferences.setMockInitialValues({
      'draft_set_5': jsonEncode({
        'title': 'Cells 2', 'cards': [
          {'id': 1, 'term': 'a mine', 'definition': 'x'},
          {'id': 2, 'term': 'b', 'definition': 'def b'},
        ],
      }),
    });
    final api = FakeApi((_) => _set({1: 'a', 2: 'b', 3: 'c'}));
    await api.run(() async {
      await open(t);
      expect(find.text('a mine'), findsOneWidget);
      expect(find.text('c'), findsNothing);
      await close(t);
    });
  });
}
