// Text, bars and buttons must stay small enough for a normal phone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/widgets/home_bottom_nav_bar.dart';
import 'package:ilays_flutter/widgets/home_top_nav_bar.dart';

import 'helpers/demo_screens.dart';

/// The biggest and the most used text size on the screen now.
({double biggest, double usual}) _sizes(WidgetTester t) {
  final letters = <double, int>{};
  for (final w in t.widgetList<RichText>(find.byType(RichText))) {
    w.text.visitChildren((span) {
      final family = span.style?.fontFamily ?? '';
      final size = span.style?.fontSize;
      // Letters only: an emoji on a badge is a picture, not text.
      final isText = span is TextSpan && (span.text ?? '').contains(RegExp('[A-Za-z]'));
      if (isText && size != null && !family.contains('Icons')) {
        letters[size] = (letters[size] ?? 0) + span.text!.length;
      }
      return true;
    });
  }
  final usual = letters.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  return (biggest: letters.keys.reduce((a, b) => a > b ? a : b), usual: usual);
}

void main() {
  setUpAll(loadRealFonts);
  setUp(setUpDemo);

  for (final name in ['home', 'library', 'set', 'feed', 'profile', 'settings', 'create_set', 'class', 'test_options']) {
    testWidgets('$name: titles at most 22, normal text at most 15', (t) async {
      await openDemo(t, demoScreens[name]!, size: const Size(384, 832), then: () async {
        final s = _sizes(t);
        expect(s.biggest, lessThanOrEqualTo(22));
        expect(s.usual, lessThanOrEqualTo(15));
      });
    });
  }

  testWidgets('the bars on Home leave room for the page', (t) async {
    await openDemo(t, demoScreens['home']!, size: const Size(384, 832), then: () async {
      expect(t.getSize(find.byType(HomeTopNavBar)).height, lessThanOrEqualTo(64));
      expect(t.getSize(find.byType(HomeBottomNavBar)).height, lessThanOrEqualTo(64));
    });
  });
}
