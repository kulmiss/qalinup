// Photos picked for a post: two with the same name, and one taken while
// Android closed the app behind the camera.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/social/create_post_screen.dart';

import 'helpers/fake_api.dart';

/// A real (one dot) picture; [name] at its end tells them apart.
void _photo(File f, String name) => f.writeAsBytesSync([
  ...base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='),
  ...utf8.encode(name),
]);

String _name(File f) => latin1.decode(f.readAsBytesSync()).split('\x82').last;

void main() {
  const channel = MethodChannel('plugins.flutter.io/image_picker');
  late Directory dir;
  late File scaled; // like Android: one path for every photo with this name

  setUp(() async {
    await setUpFakeApp();
    dir = Directory.systemTemp.createTempSync('picked');
    scaled = File('${dir.path}/scaled_photo.jpg');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  void phone(WidgetTester t, Object? Function(MethodCall call) answer) => t.binding.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (call) async => answer(call));

  Future<void> wait(WidgetTester t) async {
    for (var i = 0; i < 10; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester t) async {
    await t.pumpWidget(ChangeNotifierProvider(
      create: (_) => UserProvider(),
      child: MaterialApp(home: CreatePostScreen(key: UniqueKey())),
    ));
    await wait(t);
  }

  List<File> shown(WidgetTester t) => [
    for (final i in t.widgetList<Image>(find.byType(Image)))
      if (i.image case FileImage(:final file)) file,
  ];

  testWidgets('two photos with the same name stay two photos', (t) async {
    final api = FakeApi((_) => <Object>[]);
    await api.run(() async {
      var shot = 0;
      phone(t, (call) {
        _photo(scaled, 'photo ${++shot}');
        return call.method == 'pickImage' ? scaled.path : [scaled.path];
      });
      await open(t);
      for (var i = 0; i < 2; i++) {
        await t.tap(find.byTooltip('Photos'));
        await wait(t);
      }
      expect(shown(t).map(_name), ['photo 1', 'photo 2']);
    });
  });

  testWidgets('a photo taken while Android closed the app is not lost', (t) async {
    final api = FakeApi((_) => <Object>[]);
    await api.run(() async {
      _photo(scaled, 'from the camera');
      var lost = false;
      phone(t, (call) {
        if (call.method == 'retrieve') {
          return lost ? {'type': 'image', 'path': scaled.path, 'pathList': [scaled.path]} : null;
        }
        return Future<Object?>.delayed(const Duration(days: 1)); // never comes back
      });
      await open(t);
      await t.enterText(find.byType(TextField).first, 'My notes');
      await t.tap(find.byTooltip('Camera'));
      await wait(t);
      final saved = (await SharedPreferences.getInstance());
      final prefs = {for (final k in saved.getKeys()) k: saved.get(k)!};

      // The app starts again.
      await t.pumpWidget(const SizedBox());
      SharedPreferences.setMockInitialValues(prefs);
      lost = true;
      await open(t);
      expect(find.text('My notes'), findsOneWidget);
      expect(shown(t).map(_name), ['from the camera']);

      // Only once, and only for a photo asked for here.
      await t.pump(const Duration(days: 2));
    });
  });

  testWidgets("a card's lost photo doesn't end up in a post", (t) async {
    final api = FakeApi((_) => <Object>[]);
    await api.run(() async {
      _photo(scaled, 'for a card');
      phone(t, (call) => call.method == 'retrieve' ? {'type': 'image', 'path': scaled.path, 'pathList': [scaled.path]} : null);
      await open(t);
      expect(shown(t), isEmpty);
    });
  });
}
