// Why a payment failed: the app picks the title, and asks for the number
// again, from the server's message. In Somali the server translates it.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/l10n/l10n.dart';
import 'package:ilays_flutter/screens/premium/premium_screen.dart';
import 'package:ilays_flutter/widgets/report_sheet.dart';

void main() {
  tearDown(() => AppLang.code = 'en');

  test('the reason is understood in both languages', () {
    final somali = jsonDecode(File('../backend/lang/so.json').readAsStringSync()) as Map;
    const reasons = {
      'Wrong PIN. Please try again.': PaymentProblem.pin,
      'Not enough balance. Add funds to your wallet and try again.': PaymentProblem.balance,
      'Payment was cancelled. Approve the request on your phone to continue.':
          PaymentProblem.cancelled,
      'The payment was cancelled or declined. Please try again.': PaymentProblem.cancelled,
      'The payment request expired. Please try again.': PaymentProblem.cancelled,
      'This number is not registered for mobile payments.': PaymentProblem.number,
      'No payment account found for this number.': PaymentProblem.number,
      'Enter a valid number, e.g. 61xxxxxxx.': PaymentProblem.number,
      'This phone number is already used by another account.': PaymentProblem.number,
      'The payment service is unavailable. Please try again.': PaymentProblem.connection,
      'Payment could not be completed. Please try again.': PaymentProblem.other,
    };
    reasons.forEach((message, reason) {
      expect(PaymentProblem.of(message), reason, reason: message);
      expect(somali[message], isNotNull, reason: message);
      expect(PaymentProblem.of('${somali[message]}'), reason, reason: '${somali[message]}');
    });
  });

  testWidgets('the report reasons are in Somali too', (tester) async {
    AppLang.code = 'so';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showReportSheet(context, type: ReportTarget.post, id: 1),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Wax kale'), findsOneWidget);
    for (final english in [
      'Spam or advertising',
      'Inappropriate or offensive',
      'Bullying or harassment',
      'Wrong or misleading answers',
      'Copied without permission',
    ]) {
      expect(find.text(english), findsNothing);
    }
  });
}
