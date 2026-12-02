// A shared link that arrives after logout must wait for the next login,
// not open on top of the Login screen (it needs a signed-in user).
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/services/deep_link_service.dart';

void main() {
  setUpAll(() => dotenv.loadFromString(envString: 'BASE_URL=https://ilays.kulmiss.com'));
  setUp(DeepLinkService.resetForTest);

  testWidgets('a link after logout waits for Home instead of opening on Login', (tester) async {
    await tester.pumpWidget(MaterialApp(navigatorKey: rootNavigatorKey, home: const SizedBox()));

    DeepLinkService.homeOpened();
    DeepLinkService.markReady(); // Home was shown (logged in)
    DeepLinkService.homeClosed(); // logout: Home is gone, Login is shown

    final link = Uri.parse('https://ilays.kulmiss.com/u/5');
    expect(DeepLinkService.openInApp(link), isTrue);
    await tester.pump();

    expect(rootNavigatorKey.currentState!.canPop(), isFalse, reason: 'nothing opened on Login');
    expect(DeepLinkService.pendingLink, link, reason: 'kept for the next login');
  });

  testWidgets('a new Home replacing the old one keeps links working', (tester) async {
    await tester.pumpWidget(MaterialApp(navigatorKey: rootNavigatorKey, home: const SizedBox()));

    DeepLinkService.homeOpened();
    DeepLinkService.markReady(); // old Home
    DeepLinkService.homeOpened();
    DeepLinkService.markReady(); // new Home (goHome) ...
    DeepLinkService.homeClosed(); // ... then the old one is disposed

    expect(DeepLinkService.openInApp(Uri.parse('https://ilays.kulmiss.com/open/app')), isTrue);
    expect(DeepLinkService.pendingLink, isNull, reason: 'opened right away');
  });
}
