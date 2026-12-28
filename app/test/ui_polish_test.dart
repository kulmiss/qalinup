// The screens must be readable: nothing cut off on a small phone with big
// Somali text, no invisible icons, no English words left in Somali.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilays_flutter/Utils/app_theme.dart';
import 'package:ilays_flutter/l10n/l10n.dart';

import 'helpers/demo_screens.dart';

const _smallPhone = Size(320, 568);
const _tallPage = Size(360, 1900);

/// Every text (and icon) on the screen, with the colour it is drawn in.
Iterable<({String text, Color? color})> _texts(WidgetTester tester) sync* {
  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    final found = <({String text, Color? color})>[];
    void visit(InlineSpan span, Color? inherited) {
      if (span is! TextSpan) return;
      final color = span.style?.color ?? inherited;
      if ((span.text ?? '').trim().isNotEmpty) found.add((text: span.text!, color: color));
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, color);
      }
    }

    visit(rich.text, null);
    yield* found;
  }
}

double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadRealFonts();
  });
  setUp(setUpDemo);
  tearDown(() => AppLang.code = 'en');

  group('fits a small phone with big Somali text:', () {
    for (final MapEntry(key: name, value: screen) in demoScreens.entries) {
      testWidgets(name, (tester) async {
        AppLang.code = 'so';
        // A layout error (overflow) fails the test by itself.
        await openDemo(tester, screen, size: _smallPhone, textScale: 1.3, then: () async {});
      });
    }
  });

  group('no hard-to-read brand blue in dark mode:', () {
    for (final MapEntry(key: name, value: screen) in demoScreens.entries) {
      testWidgets(name, (tester) async {
        await openDemo(tester, screen, size: _tallPage, mode: ThemeMode.dark, then: () async {
          final blue = AppTheme.darkTheme.colorScheme.primary;
          // The chosen plan's tick is blue on a white circle: easy to see.
          final tick = String.fromCharCode(Icons.check_rounded.codePoint);
          expect(
            _texts(tester)
                .where((t) => t.color == blue && !(name == 'premium' && t.text == tick))
                .map((t) => t.text),
            isEmpty,
          );
        });
      });
    }
  });

  group('no English left in Somali:', () {
    // Lowercase words the app itself adds ("8 terms"). Demo card texts and
    // posts are English, so only screens without them are checked.
    final english = RegExp(
      r'\b(terms?|cards?|questions?|likes|sets|posts|learners|month|year|days)\b|Get Plus|Describe|Not studied',
    );
    for (final name in [
      'library',
      'set_cards',
      'set',
      'test_options',
      'premium',
      'report_problem',
      'achievements',
      'profile',
      'user_profile',
      'settings',
      'blocked',
      'block_dialog',
    ]) {
      testWidgets(name, (tester) async {
        AppLang.code = 'so';
        await openDemo(tester, demoScreens[name]!, size: _tallPage, then: () async {
          expect(_texts(tester).map((t) => t.text).where(english.hasMatch), isEmpty);
        });
      });
    }
  });

  testWidgets('profile buttons can be seen in light mode', (tester) async {
    await openDemo(tester, demoScreens['user_profile']!, then: () async {
      final icon = tester.element(find.byIcon(Icons.more_vert_rounded));
      final color = tester.widget<Icon>(find.byIcon(Icons.more_vert_rounded)).color ??
          IconTheme.of(icon).color!;
      expect(_contrast(color, AppTheme.lightTheme.scaffoldBackgroundColor), greaterThan(4.5));
    });
  });

  testWidgets('an empty badge list does not say that every badge is unlocked', (tester) async {
    await openDemo(tester, demoScreens['achievements']!, answer: emptyAnswer, then: () async {
      expect(find.text('Every badge is unlocked.'), findsNothing);
      expect(find.text('No badges yet. Study a set to earn one.'), findsOneWidget);
    });
  });

  for (final (screen, title) in [('set', 'Siyaabaha wax-barashada'), ('class', 'Xirmooyin (2)')]) {
    testWidgets('the title "$title" is not cut inside a word', (tester) async {
      AppLang.code = 'so';
      await openDemo(tester, demoScreens[screen]!, size: const Size(320, 1900), textScale: 1.3, then: () async {
        final text = tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(title), matching: find.byType(RichText)),
        );
        expect(text.size.width, greaterThanOrEqualTo(text.getMinIntrinsicWidth(double.infinity)));
      });
    });
  }

  group('screen readers can name every button:', () {
    for (final MapEntry(key: name, value: screen) in demoScreens.entries) {
      testWidgets(name, (tester) async {
        final handle = tester.ensureSemantics();
        await openDemo(tester, screen, then: () async {
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        });
        handle.dispose();
      });
    }
  });

  test('readable() gives enough contrast in both themes', () {
    const colors = [Color(0xFF4255FF), Color(0xFF18AE79), Color(0xFFFF8A00), Color(0xFFFFB020)];
    for (final color in colors) {
      expect(_contrast(AppTheme.readable(AppTheme.lightTheme, color), Colors.white), greaterThan(4.5));
      expect(
        _contrast(
          AppTheme.readable(AppTheme.darkTheme, color),
          AppTheme.darkTheme.cardTheme.color!,
        ),
        greaterThan(4.5),
      );
    }
    // Brand blue is already fine on white: it must not change there.
    expect(AppTheme.readable(AppTheme.lightTheme, colors.first), colors.first);
  });
}
