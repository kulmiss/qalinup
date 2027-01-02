// Logging out must reach the server, also when the phone has no push token.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/settings/settings_screen.dart';

import 'helpers/fake_api.dart';

void main() {
  setUp(setUpFakeApp);

  // Firebase isn't there in a test, like on a phone without Google services.
  testWidgets('log out tells the server when there is no push token', (t) async {
    t.view.physicalSize = const Size(1080, 6000);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    final api = FakeApi((_) => {});
    await api.run(() async {
      await t.pumpWidget(ChangeNotifierProvider(
        create: (_) => UserProvider(),
        child: MaterialApp(
          routes: {AppRoutes.login: (_) => const Text('LOGIN')},
          home: const SettingsScreen(),
        ),
      ));
      await t.pump(const Duration(seconds: 1));
      await t.tap(find.text('Log Out'));
      await t.pump();
      await t.pump(const Duration(seconds: 1));
      await t.tap(find.text('Log out').last);
      for (var i = 0; i < 20; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    });
    expect(api.to('logout'), hasLength(1));
    expect(find.text('LOGIN'), findsOneWidget);
  });
}
