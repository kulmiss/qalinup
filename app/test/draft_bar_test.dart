// "Unsaved set restored · Discard" at the bottom. Flutter keeps a bar with a
// button until it is tapped: it stayed for good, on every page, and a tap
// much later threw away everything typed since.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/social/create_post_screen.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';

import 'helpers/fake_api.dart';

void main() {
  final screens = <String, (Widget, Map<String, Object>, String)>{
    'set': (
      const CreateSetScreen(),
      {
        'title': 'My draft',
        'cards': [
          {'term': 'a', 'definition': 'b'},
        ],
      },
      'Unsaved set restored',
    ),
    'post': (const CreatePostScreen(), {'body': 'My draft'}, 'Unsaved post restored'),
  };

  for (final MapEntry(key: name, value: (screen, draft, text)) in screens.entries) {
    /// Opens the screen with an unsaved draft.
    Future<void> open(WidgetTester t) async {
      await t.pumpWidget(ChangeNotifierProvider(
        create: (_) => UserProvider(),
        child: MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (c) => TextButton(
                onPressed: () => Navigator.push<void>(c, MaterialPageRoute(builder: (_) => screen)),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ));
      await t.tap(find.text('Open'));
      for (var i = 0; i < 10; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.text(text), findsOneWidget);
      expect(find.text('My draft'), findsOneWidget);
    }

    Future<String?> saved() async {
      final prefs = await SharedPreferences.getInstance();
      final key = prefs.getKeys().where((k) => k.startsWith('draft_')).firstOrNull;
      return key == null ? null : prefs.getString(key);
    }

    testWidgets('$name: the bar goes away by itself, the draft stays', (t) async {
      await setUpFakeApp(prefs: {'draft_new_$name': jsonEncode(draft)});
      await FakeApi((_) => null).run(() async {
        await open(t);
        await t.pump(const Duration(seconds: 5));
        await t.pump(const Duration(seconds: 1));
        expect(find.text(text), findsNothing);
        expect(find.text('My draft'), findsOneWidget);
      });
    });

    testWidgets('$name: Discard also works just after going back', (t) async {
      await setUpFakeApp(prefs: {'draft_new_$name': jsonEncode(draft)});
      await FakeApi((_) => null).run(() async {
        await open(t);
        await t.binding.handlePopRoute();
        await t.pump();
        await t.pump(const Duration(milliseconds: 600));
        if (name == 'post') {
          await t.tap(find.text('Save draft')); // this screen asks first
          await t.pump();
          await t.pump(const Duration(milliseconds: 600));
          await t.pump(const Duration(milliseconds: 600));
        }
        expect(find.text('Open'), findsOneWidget);
        expect(await saved(), isNotNull);

        await t.tap(find.text('Discard'));
        await t.pump(const Duration(seconds: 1));
        expect(await saved(), isNull);
      });
    });
  }
}
