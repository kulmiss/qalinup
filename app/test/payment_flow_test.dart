// Paying for Plus, with a pretend server: paid, refused, tried again, and
// slow internet. Nobody may pay twice or see the answer of an older try.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:ilays_flutter/Utils/constants.dart';

import 'helpers/demo_screens.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadRealFonts();
  });
  setUp(setUpDemo);

  Future<void> tap(WidgetTester t, Finder what) async {
    await t.ensureVisible(what);
    await t.pump();
    await t.tap(what);
    await waitForDemo(t, 700);
  }

  /// Types the number, pays, then runs [then]. [server] answers the calls
  /// about the payment; `tries` counts "subscribe" calls.
  Future<void> pay(
    WidgetTester t, {
    required Object? Function(String path, int tries) server,
    required Future<void> Function() then,
    void Function(int tries)? done,
  }) async {
    var tries = 0;
    await openDemo(
      t,
      demoScreens['premium']!,
      size: const Size(400, 900),
      answer: (call) {
        if (call.path == 'subscription/subscribe') tries++;
        return call.path.startsWith('subscription/subscribe') || call.path.startsWith('subscription/payments')
            ? server(call.path, tries)
            : demoAnswer(call);
      },
      then: () async {
        await tap(t, find.textContaining('Plus').last);
        await t.enterText(find.byType(TextField), '615123456');
        await tap(t, find.textContaining('Pay \$'));
        await then();
      },
    );
    done?.call(tries);
  }

  Object? refused(String ref, String why) => {'reference': ref, 'state': 'failed', 'message': why};

  testWidgets('paid: the welcome screen, one charge', (t) async {
    await pay(
      t,
      server: (path, _) => path.endsWith('subscribe')
          ? {'reference': 'REF1', 'pending': true}
          : {
              'reference': 'REF1',
              'state': 'paid',
              'subscription': {'is_premium': true, 'premium_until': '2099-01-01T00:00:00Z'},
            },
      then: () async {
        await waitForDemo(t, 4000);
        expect(find.textContaining('Welcome'), findsWidgets);
      },
      done: (tries) => expect(tries, 1),
    );
  });

  testWidgets('no answer from "subscribe": the payment is found, not started again', (t) async {
    await pay(
      t,
      server: (path, _) => path.endsWith('subscribe')
          ? throw TimeoutException('slow')
          : refused('REF1', 'Not enough balance.'),
      then: () async {
        await waitForDemo(t, 4000);
        expect(find.textContaining('Not enough balance.'), findsOneWidget);
      },
      done: (tries) => expect(tries, 1),
    );
  });

  // An answer saved on the phone weeks ago said "paid": a false welcome.
  testWidgets('no internet after paying: an old saved answer is not this payment', (t) async {
    await pay(
      t,
      server: (path, _) {
        if (path.endsWith('subscribe')) {
          Hive.box<dynamic>(Constants.hiveApiCache).put('https://api.test/api/v1/subscription/payments/latest', {
            'data': jsonEncode({
              'reference': 'OLD',
              'state': 'paid',
              'subscription': {'is_premium': true, 'premium_until': '2099-01-01T00:00:00Z'},
            }),
            'timestamp': DateTime.now().toIso8601String(),
          });
          throw TimeoutException('slow');
        }
        throw const SocketException('no internet');
      },
      then: () async {
        await waitForDemo(t, 5000);
        expect(find.textContaining('Welcome'), findsNothing);
      },
      done: (tries) => expect(tries, 1),
    );
  });

  testWidgets('tried again without internet: not the answer of the first try', (t) async {
    await pay(
      t,
      server: (path, tries) => path.endsWith('subscribe')
          ? (tries == 1 ? {'reference': 'REF1', 'pending': true} : throw TimeoutException('slow'))
          : refused('REF1', 'Wrong PIN.'),
      then: () async {
        await waitForDemo(t, 4000);
        expect(find.textContaining('Wrong PIN.'), findsOneWidget);
        await tap(t, find.text('Try again'));
        await waitForDemo(t, 9000);
        expect(find.textContaining('Wrong PIN.'), findsNothing);
        expect(find.textContaining("We couldn't start the payment"), findsOneWidget);
      },
      done: (tries) => expect(tries, 2),
    );
  });
}
