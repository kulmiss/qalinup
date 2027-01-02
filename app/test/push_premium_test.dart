// Plus confirmed later by the payment webhook: the "Plus is on" push must
// switch the open app to Plus right away (before: only after a restart,
// so a paying user still saw locks).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/services/push_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('a premium_activated push turns Plus on in the open app', (tester) async {
    final user = UserProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: user,
        child: MaterialApp(navigatorKey: rootNavigatorKey, home: const SizedBox()),
      ),
    );
    expect(user.isPremium, isFalse);

    final until = DateTime.now().toUtc().add(const Duration(days: 30));
    await PushService.handleData({
      'type': 'premium_activated',
      'premium_until': until.toIso8601String(),
    });

    expect(user.isPremium, isTrue);
  });

  // It opened the app on Home and forgot what was tapped.
  testWidgets('a notification shown by the open app still works after the app was closed', (tester) async {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (call) async => call.method == 'getNotificationAppLaunchDetails'
          ? {
              'notificationLaunchedApp': true,
              'notificationResponse': {
                'notificationId': 1,
                'notificationResponseType': 0,
                'payload': '{"type":"premium_activated","premium_until":"2099-01-01T00:00:00Z"}',
              },
            }
          : null,
    );

    final user = UserProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: user,
        child: MaterialApp(navigatorKey: rootNavigatorKey, home: const SizedBox()),
      ),
    );
    await PushService.openedFromOwn();
    tester.binding.scheduleFrame();
    await tester.pumpAndSettle();

    expect(user.isPremium, isTrue);
  });
}
