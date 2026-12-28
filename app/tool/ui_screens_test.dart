// Takes a picture of every main screen, to look at the design.
//
//   cd app
//   flutter test tool/ui_screens_test.dart
//
// PNG files go to build/ui/<look>/. Demo data only (see demo_screens.dart).
// Not in test/, so the normal test run skips it.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/l10n/l10n.dart';

import '../test/helpers/demo_screens.dart';

typedef _Look = ({
  String name,
  Size size,
  String lang,
  ThemeMode mode,
  double text,
  bool empty,
});

const _looks = <_Look>[
  (name: 'normal', size: Size(390, 844), lang: 'en', mode: ThemeMode.light, text: 1, empty: false),
  (name: 'dark', size: Size(390, 844), lang: 'en', mode: ThemeMode.dark, text: 1, empty: false),
  (name: 'tall_so', size: Size(360, 1900), lang: 'so', mode: ThemeMode.dark, text: 1, empty: false),
  (name: 'small_so', size: Size(320, 568), lang: 'so', mode: ThemeMode.light, text: 1.3, empty: false),
  (name: 'empty_so', size: Size(360, 720), lang: 'so', mode: ThemeMode.light, text: 1, empty: true),
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadRealFonts();
  });
  setUp(setUpDemo);
  tearDown(() => AppLang.code = 'en');

  final picture = GlobalKey();
  for (final look in _looks) {
    for (final MapEntry(key: name, value: screen) in demoScreens.entries) {
      testWidgets('${look.name} $name', (tester) async {
        debugDisableShadows = false;
        AppLang.code = look.lang;
        // A layout error must not stop the pictures: print it and go on.
        final report = FlutterError.onError;
        FlutterError.onError = (e) {
          final where = RegExp(r'app/(lib/\S+:\d+)').firstMatch('$e')?.group(1);
          debugPrint('LAYOUT ${look.name} $name: ${e.exceptionAsString()} ($where)');
        };
        await openDemo(
          tester,
          screen,
          size: look.size,
          sharpness: 2,
          textScale: look.text,
          mode: look.mode,
          answer: look.empty ? emptyAnswer : demoAnswer,
          pictureKey: picture,
          then: () async {
            final box = picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
            await tester.runAsync(() async {
              final image = await box.toImage(pixelRatio: 2);
              final png = await image.toByteData(format: ui.ImageByteFormat.png);
              File('build/ui/${look.name}/$name.png')
                ..createSync(recursive: true)
                ..writeAsBytesSync(png!.buffer.asUint8List());
            });
          },
        );
        FlutterError.onError = report;
        debugDisableShadows = true;
      });
    }
  }
}
