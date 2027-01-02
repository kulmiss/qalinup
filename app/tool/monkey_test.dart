// A "monkey" that taps, types, scrolls and goes back at random on every
// screen, while the made-up server sometimes fails. Prints what broke.
//
//   cd app
//   SEEDS=5 flutter test tool/monkey_test.dart
//
// Not in test/, so the normal test run skips it.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:ilays_flutter/l10n/l10n.dart';

import '../test/helpers/demo_screens.dart';
import '../test/helpers/fake_api.dart';

const _steps = 45;
const _sizes = [Size(390, 844), Size(320, 568), Size(360, 640), Size(800, 1280)];
const _texts = ['', 'a', 'Salaan 😀🎉', '   ', '615123456', 'x\ny', 'مرحبا', '٣٤٥', 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa'];

void main() {
  final seeds = int.parse(Platform.environment['SEEDS'] ?? '1');
  final first = int.parse(Platform.environment['FIRST'] ?? '1');
  final only = Platform.environment['ONLY'];

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadRealFonts();
  });
  setUp(setUpDemo);
  tearDown(() => AppLang.code = 'en');

  for (var seed = first; seed < first + seeds; seed++) {
    for (final MapEntry(key: name, value: screen) in demoScreens.entries) {
      if (only != null && only != name) continue;
      testWidgets('$name $seed', (tester) async {
        final random = Random(seed * 1000 + name.hashCode % 1000);
        final done = <String>[];
        final errors = <String>{};
        void note(Object error, StackTrace? stack) {
          final text = '$error'.split('\n').take(3).join(' ');
          if (text.contains('MissingPluginException') || text.contains('Platform(linux) not supported') || text.contains('_pendingExceptionDetails')) return;
          final where = RegExp(r'package:ilays_flutter/(\S+)').firstMatch('$stack')?.group(1) ??
              RegExp(r'app/(lib/\S+:\d+)').firstMatch('$error')?.group(1);
          if (errors.add('$text $where')) {
            debugPrint('BROKE $name $seed: $text ($where) after ${done.reversed.take(4).toList().reversed.join(' > ')}');
          }
        }

        final report = FlutterError.onError;
        FlutterError.onError = (e) {
          final where = RegExp(r'app/(lib/\S+:\d+)').firstMatch('$e')?.group(1);
          note('${e.exceptionAsString()} [$where]', e.stack);
        };
        AppLang.code = random.nextInt(3) == 0 ? 'so' : 'en';
        final fails = random.nextInt(3); // 0: never, 1: sometimes, 2: often

        Object? answer(ApiCall call) {
          final server = Platform.environment['SERVER'];
          if (server != null) return _askServer(server, call, name, done);
          if (random.nextInt(10) < fails * 2) {
            switch (random.nextInt(4)) {
              case 0:
                throw const SocketException('offline');
              case 1:
                return apiJson({'status': false, 'message': 'Server Error'}, 500);
              case 2:
                return apiJson({'status': false, 'message': 'Not found'}, 404);
              case 3:
                return emptyAnswer(call);
            }
          }
          return demoAnswer(call);
        }

        await openDemo(
          tester,
          screen,
          size: _sizes[random.nextInt(4)],
          textScale: [1.0, 1.0, 1.3, 1.6][random.nextInt(4)],
          mode: random.nextBool() ? ThemeMode.dark : ThemeMode.light,
          answer: answer,
          then: () async {
            for (var i = 0; i < _steps; i++) {
              final kind = random.nextInt(20);
              try {
                if (kind < 13) {
                  await _tapSomething(tester, random, done);
                } else if (kind < 15) {
                  final fields = find.byType(EditableText).hitTestable().evaluate().toList();
                  if (fields.isNotEmpty) {
                    final text = _texts[random.nextInt(_texts.length)];
                    done.add('type "${text.length > 9 ? text.substring(0, 9) : text}"');
                    await tester.enterText(find.byWidget(fields[random.nextInt(fields.length)].widget), text);
                    if (random.nextBool()) await tester.testTextInput.receiveAction(TextInputAction.done);
                  }
                } else if (kind < 18) {
                  final by = [const Offset(0, -300), const Offset(0, 300), const Offset(-250, 0), const Offset(250, 0)][random.nextInt(4)];
                  final size = tester.view.physicalSize;
                  done.add('drag $by');
                  await tester.dragFrom(Offset(size.width * (.2 + random.nextDouble() * .6), size.height * (.2 + random.nextDouble() * .6)), by);
                } else {
                  final navigator = tester.stateList<NavigatorState>(find.byType(Navigator)).firstOrNull;
                  if (navigator != null && navigator.canPop()) {
                    done.add('back');
                    await navigator.maybePop();
                  }
                }
              } catch (e, s) {
                note(e, s);
              }
              // The keyboard takes part of the screen, like on a phone.
              tester.view.viewInsets = tester.testTextInput.isVisible
                  ? FakeViewPadding(bottom: tester.view.physicalSize.height * .42)
                  : FakeViewPadding.zero;
              final long = random.nextInt(6) == 0;
              await waitForDemo(tester, long ? 1500 : random.nextInt(4) * 100 + 100);
              final late = tester.takeException();
              if (late != null) note(late as Object, null);
            }
          },
        );
        final late = tester.takeException();
        if (late != null) note(late as Object, null);
        FlutterError.onError = report;
      });
    }
  }
}

/// SERVER=http://127.0.0.1:8099 TOKEN=... : taps with a real (local!) server
/// behind it, and prints every answer that isn't 2xx.
http.Response _askServer(String server, ApiCall call, String name, List<String> done) {
  final out = Process.runSync('curl', [
    '-s', '-m', '30', '-X', call.method, '-w', r'\n%{http_code}', //
    '-H', 'Authorization: Bearer ${Platform.environment['TOKEN']}',
    '-H', 'Accept: application/json', '-H', 'X-API-KEY: k', '-H', 'Content-Type: application/json',
    '-H', 'X-App-Version: 999', '-H', 'X-App-Version-Name: 99.0.0', '-H', 'X-App-Locale: ${AppLang.code}',
    if (call.method != 'GET') ...['-d', jsonEncode(call.body)],
    '$server/api/v1/${call.path}',
  ], stdoutEncoding: utf8).stdout as String;
  final cut = out.lastIndexOf('\n');
  final status = int.tryParse(out.substring(cut + 1)) ?? 0;
  if (status == 0) throw const SocketException('no answer');
  final body = out.substring(0, cut);
  if (status >= 300) {
    debugPrint('ANSWER $status $name: ${call.method} ${call.path} ${'${call.body}'.split('\n').join(' ')} -> $body after ${done.reversed.take(3).toList().reversed.join(' > ')}');
  }
  return http.Response.bytes(utf8.encode(body), status, headers: {'content-type': 'application/json; charset=utf-8'}, request: http.Request(call.method, Uri.parse('$server/api/v1/${call.path}')));
}

Future<void> _tapSomething(WidgetTester tester, Random random, List<String> done) async {
  // Everything that listens to taps and can be reached.
  final spots = <(Offset, String)>[];
  for (final e in find.byType(RawGestureDetector).hitTestable().evaluate()) {
    final w = e.widget as RawGestureDetector;
    if (!w.gestures.keys.any((t) => t == TapGestureRecognizer || t == LongPressGestureRecognizer)) continue;
    final box = e.renderObject;
    if (box is! RenderBox || !box.hasSize) continue;
    String? label;
    void look(Element c) {
      if (label != null) return;
      final w = c.widget;
      if (w is Text) label = w.data;
      if (w is Icon) label = 'icon ${w.icon?.codePoint.toRadixString(16)}';
      if (label == null) c.visitChildren(look);
    }

    e.visitChildren(look);
    spots.add((box.localToGlobal(box.size.center(Offset.zero)), label ?? '?'));
  }
  if (spots.isEmpty) return;
  final (at, label) = spots[random.nextInt(spots.length)];
  done.add('tap "$label"');
  if (random.nextInt(12) == 0) {
    await tester.longPressAt(at);
  } else {
    await tester.tapAt(at);
    if (random.nextInt(8) == 0) await tester.tapAt(at); // twice, fast
  }
}
