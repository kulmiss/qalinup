// A shared link that arrives after logout must wait for the next login,
// not open on top of the Login screen (it needs a signed-in user).
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/services/deep_link_service.dart';

void main() {
  setUpAll(() => dotenv.loadFromString(envString: 'BASE_URL=https://ilays.kulmiss.com'));

  testWidgets('a link after logout waits for Home instead of opening on Login', (tester) async {
    await tester.pumpWidget(MaterialApp(navigatorKey: rootNavigatorKey, home: const SizedBox()));

    DeepLinkService.markReady(); // Home was shown (logged in)
    DeepLinkService.homeClosed(); // logout: Home is gone, Login is shown

    final link = Uri.parse('https://ilays.kulmiss.com/u/5');
    expect(DeepLinkService.openInApp(link), isTrue);
    await tester.pump();

    expect(rootNavigatorKey.currentState!.canPop(), isFalse, reason: 'nothing opened on Login');
    expect(DeepLinkService.pendingLink, link, reason: 'kept for the next login');
  });
}
