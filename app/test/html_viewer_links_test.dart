// Links like mailto: in the in-app pages (Terms, Privacy, Delete account)
// must open the email app. Loaded inside the WebView they only showed
// an error page.
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:ilays_flutter/screens/shared/html_viewer_page.dart';

void main() {
  test('mailto/tel/whatsapp links open outside, web pages stay inside', () {
    final opened = <Uri>[];
    NavigationDecision go(String url) => HtmlViewerPage.linkDecision(url, opened.add);

    expect(go('mailto:info@kulmiss.com?subject=Delete'), NavigationDecision.prevent);
    expect(go('tel:+252610000000'), NavigationDecision.prevent);
    expect(go('whatsapp://send?phone=1'), NavigationDecision.prevent);
    expect(opened.map((u) => u.scheme), ['mailto', 'tel', 'whatsapp']);

    expect(go('https://ilays.kulmiss.com/privacy'), NavigationDecision.navigate);
    expect(go('about:blank'), NavigationDecision.navigate);
    expect(opened, hasLength(3));
  });
}
