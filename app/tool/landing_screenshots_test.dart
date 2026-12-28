// Takes the app screenshots for the website's landing page.
//
//   cd app
//   flutter test tool/landing_screenshots_test.dart
//
// It opens the app's real screens with made-up demo data (no server, no real
// people) and writes PNG files to build/landing/. It is not in test/, so the
// normal test run skips it. See docs/setup.md for the next step.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/Utils/app_theme.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';
import 'package:ilays_flutter/l10n/l10n.dart';
import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/models/today_info.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/classes/class_screen.dart';
import 'package:ilays_flutter/screens/games/match_screen.dart';
import 'package:ilays_flutter/screens/games/memory_screen.dart';
import 'package:ilays_flutter/screens/games/speed_round_screen.dart';
import 'package:ilays_flutter/screens/games/study_games_screens.dart';
import 'package:ilays_flutter/screens/games/true_false_screen.dart';
import 'package:ilays_flutter/screens/home/home_screen.dart';
import 'package:ilays_flutter/screens/study/ai_cards_screen.dart';
import 'package:ilays_flutter/screens/study/flashcards_study_screen.dart';
import 'package:ilays_flutter/screens/study/study_set_detail_screen.dart';
import 'package:ilays_flutter/services/ai_cards_service.dart';
import 'package:ilays_flutter/services/class_service.dart';
import 'package:ilays_flutter/widgets/achievements_section.dart';

import '../test/helpers/fake_api.dart';

/// The screen of a normal phone, and how sharp the pictures are.
const _screen = Size(390, 844);
const _sharpness = 2.0;

// ------------------------------------------------------------- demo data

const _me = {'id': 1, 'name': 'Amina', 'photo': null, 'is_premium': false};
const _omar = {'id': 2, 'name': 'Omar', 'photo': null, 'is_premium': false};
const _sahra = {'id': 3, 'name': 'Sahra', 'photo': null, 'is_premium': false};
const _yusuf = {'id': 4, 'name': 'Yusuf', 'photo': null, 'is_premium': false};

const _biology = {
  'Mitochondria': 'Makes energy for the cell',
  'Nucleus': 'Holds the DNA of the cell',
  'Ribosome': 'Builds proteins',
  'Chloroplast': 'Turns sunlight into food',
  'Cell wall': 'Gives a plant cell its shape',
  'Vacuole': 'Stores water and food',
  'Enzyme': 'Speeds up reactions',
  'Osmosis': 'Water moving through a membrane',
};

List<Map<String, dynamic>> _cards(int firstId) => [
  for (final (i, e) in _biology.entries.indexed)
    {'id': firstId + i, 'term': e.key, 'definition': e.value, 'position': i},
];

List<Flashcard> get _flashcards => _cards(100).map(Flashcard.fromJson).toList();

Map<String, dynamic> _set(
  int id,
  String title,
  int cards, {
  Map<String, Object?> by = _me,
  int mastered = 0,
  int learning = 0,
  String topic = 'Biology',
}) => {
  'id': id,
  'user_id': by['id'],
  'user': by,
  'title': title,
  'visible_to': 'everyone',
  'editable_by': 'just_me',
  'flashcards_count': cards,
  'studied_count': mastered + learning,
  'mastered_count': mastered,
  'learning_count': learning,
  'is_mine': by['id'] == 1,
  'topics': [
    {'id': id, 'name': topic, 'slug': topic.toLowerCase()},
  ],
};

final _cell = _set(10, 'Cell biology', 8, mastered: 5, learning: 2);
final _chemistry = _set(11, 'Chemistry basics', 24, by: _omar, mastered: 9, learning: 6, topic: 'Chemistry');
final _english = _set(12, 'English vocabulary', 40, by: _sahra, topic: 'English');
final _geography = _set(13, 'Capitals of Africa', 54, by: _yusuf, topic: 'Geography');

String _ago(Duration d) => DateTime.now().subtract(d).toUtc().toIso8601String();

Map<String, dynamic> _student(int id, String name, int mastered, int learning, int hoursAgo) => {
  'id': id,
  'name': name,
  'photo': null,
  'is_premium': false,
  'joined_at': _ago(const Duration(days: 20)),
  'sets': [
    {
      'study_set_id': 10,
      'sessions': 4,
      'cards_studied': 32,
      'mastered': mastered,
      'learning': learning,
      'last_studied_at': _ago(Duration(hours: hoursAgo)),
    },
  ],
};

final _class = {
  'id': 5,
  'name': 'Biology 2A',
  'role': 'owner',
  'owner': _me,
  'members_count': 4,
  'sets_count': 2,
  'join_code': 'BIO2A47',
  'join_url': 'https://example.test/c/BIO2A47',
};

Map<String, dynamic> _badge(String title, String icon, String metric, int goal, int progress) => {
  'key': title,
  'title': title,
  'description': title,
  'icon': icon,
  'metric': metric,
  'goal': goal,
  'progress': progress,
  'unlocked_at': progress >= goal ? _ago(const Duration(days: 3)) : null,
};

Map<String, dynamic> _score(int rank, Map<String, Object?> user, int ms) => {
  'rank': rank,
  'time_ms': ms,
  'is_me': user['id'] == 1,
  'user': user,
};

Object? _answer(ApiCall call) {
  final path = call.path.split('?').first;
  return switch (path) {
    'home' => {
      'jump_back_in': [_cell, _chemistry],
      'others_studying': [_english, _geography],
      'popular_sets': [_geography, _english],
      'creators': [
        {..._omar, 'sets_count': 6},
        {..._sahra, 'sets_count': 4},
      ],
      'my_topics': ['biology', 'chemistry'],
      'topics': [
        {'id': 1, 'name': 'Biology', 'slug': 'biology'},
        {'id': 2, 'name': 'Chemistry', 'slug': 'chemistry'},
        {'id': 3, 'name': 'English', 'slug': 'english'},
      ],
      'sponsored': <Object>[],
      'quick_quiz': null,
      'top_topic': null,
      'streak': 6,
      'review': {'due': 12},
      'today': {
        'date': localDay(DateTime.now()),
        'done': 14,
        'freezes_left': 0,
        'freeze_used_this_week': true,
      },
    },
    'feed' => {'items': <Object>[], 'next_before': null},
    'study-sets/10' || 'study-sets/11' => {
      ..._cell,
      'flashcards': _cards(100),
      'progress': {
        for (var i = 0; i < 5; i++) '${100 + i}': 'mastered',
        for (var i = 5; i < 7; i++) '${100 + i}': 'learning',
      },
      'bookmarks': [101],
      'can_edit': true,
      'modes_played': ['flashcards'],
      'modes_done': ['flashcards'],
      'leaderboards': {'match': 4, 'speed': 4},
    },
    'classes/5' => {
      ..._class,
      'sets': [_cell, _chemistry],
    },
    'classes/5/progress' => {
      'sets': <Object>[],
      'members': [
        _student(2, 'Omar', 8, 0, 2),
        _student(3, 'Sahra', 6, 2, 5),
        _student(4, 'Yusuf', 3, 4, 26),
        _student(6, 'Hodan', 5, 1, 30),
      ],
    },
    'ai/cards' => {
      'cards': [
        for (final e in _biology.entries) {'term': e.key, 'definition': e.value},
      ],
      'enabled': true,
      'limit_per_month': 3,
      'used_this_month': 1,
      'remaining_this_month': 2,
      'is_premium': false,
    },
    'achievements' => [
      _badge('3-day streak', '🔥', 'study_streak', 3, 6),
      _badge('7-day streak', '⚡', 'study_streak', 7, 6),
      _badge('First steps', '🌱', 'cards_studied', 10, 100),
      _badge('100 cards', '🧠', 'cards_studied', 100, 100),
      _badge('First set', '📚', 'sets_created', 1, 1),
      _badge('5 sets', '🏗️', 'sets_created', 5, 2),
    ],
    'study-sets/10/match-scores' => {
      'scores': [
        _score(1, _me, call.body['time_ms'] as int),
        _score(2, _sahra, 21700),
        _score(3, _omar, 24900),
        _score(4, _yusuf, 31200),
      ],
      'my_rank': 1,
      'my_best_ms': call.body['time_ms'],
      'new_best': true,
      'total': 4,
    },
    _ => <String, dynamic>{},
  };
}

// --------------------------------------------------------------- pictures

/// Tests draw text as boxes until the real fonts are loaded.
Future<void> _loadFonts() async {
  final flutter = Platform.environment['FLUTTER_ROOT']!;
  final packages = File('.dart_tool/package_config.json').readAsStringSync();
  String package(String name) => Uri.parse(
    RegExp('"rootUri": "([^"]*/$name-[^"]*)"').firstMatch(packages)!.group(1)!,
  ).toFilePath();
  final icons = package('font_awesome_flutter');

  Future<void> load(String family, List<String> files) async {
    final loader = FontLoader(family);
    for (final f in files) {
      loader.addFont(File(f).readAsBytes().then(ByteData.sublistView));
    }
    await loader.load();
  }

  final roboto = '$flutter/bin/cache/artifacts/material_fonts';
  await load('Hurme', [
    for (final w in ['Regular', 'SemiBold', 'Bold']) 'assets/fonts/HurmeGeometricSans2-$w.ttf',
  ]);
  await load('Roboto', ['$roboto/Roboto-Regular.ttf', '$roboto/Roboto-Bold.ttf']);
  await load('MaterialIcons', ['$roboto/MaterialIcons-Regular.otf']);
  await load('packages/font_awesome_flutter/FontAwesomeSolid', [
    '$icons/lib/fonts/Font-Awesome-7-Free-Solid-900.otf',
  ]);
  // Emoji: from the computer (Linux path). Without it they stay empty boxes.
  const emoji = '/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf';
  if (File(emoji).existsSync()) await load('Emoji', [emoji]);
}

ThemeData _withEmoji(ThemeData t) => t.copyWith(
  textTheme: t.textTheme.apply(fontFamilyFallback: ['Emoji']),
  primaryTextTheme: t.primaryTextTheme.apply(fontFamilyFallback: ['Emoji']),
);

final _picture = GlobalKey();

Future<void> _wait(WidgetTester tester, [int ms = 2400]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 2)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _shot(
  String name,
  Widget Function() screen, {
  Future<void> Function(WidgetTester tester)? then,
  String lang = 'en',
}) {
  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('$name ${mode.name}', (tester) async {
      debugDisableShadows = false;
      AppLang.code = lang;
      addTearDown(() => AppLang.code = 'en');
      tester.view.physicalSize = _screen * _sharpness;
      tester.view.devicePixelRatio = _sharpness;
      addTearDown(tester.view.reset);

      final user = UserProvider();
      await user.setUserData({'id': 1, 'uid': 'demo', 'name': 'Amina', 'daily_goal': 20});

      await FakeApi(_answer).run(() async {
        await tester.pumpWidget(
          RepaintBoundary(
            key: _picture,
            child: ChangeNotifierProvider.value(
              value: user,
              child: ToastificationWrapper(
                child: MaterialApp(
                  debugShowCheckedModeBanner: false,
                  theme: _withEmoji(AppTheme.lightTheme),
                  darkTheme: _withEmoji(AppTheme.darkTheme),
                  themeMode: mode,
                  navigatorObservers: [AppRoutes.routeObserver],
                  onGenerateRoute: AppRoutes.onGenerateRoute,
                  home: screen(),
                ),
              ),
            ),
          ),
        );
        await _wait(tester);
        await then?.call(tester);

        final box = _picture.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await box.toImage(pixelRatio: _sharpness);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('build/landing/$name-${mode.name}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(png!.buffer.asUint8List());
        });

        // Let the screen's own timers end.
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(minutes: 2));
      });
      debugDisableShadows = true;
    });
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  setUp(() async {
    // One-time tips would cover the screens.
    await setUpFakeApp(prefs: {
      for (final id in ['create', 'library', 'study_modes', 'game_match', 'game_speed', 'game_memory', 'game_test', 'game_true_false'])
        'hint_seen_$id': true,
    });
    await SharedPrefsManager.init();
    // No ads in the pictures (and no ad plugin in tests).
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'plugins.flutter.io/google_mobile_ads',
      (_) async => const StandardMethodCodec().encodeSuccessEnvelope(null),
    );
    AiCardsService.usage.value = null;
  });

  _shot('home', () => const HomeScreen());
  _shot('home-so', () => const HomeScreen(), lang: 'so');
  _shot('achievements', () => const AchievementsScreen());

  _shot(
    'test',
    () => TestScreen(title: 'Cell biology', cards: _flashcards),
    then: (tester) async {
      await tester.tap(find.byType(FilledButton).last); // Start test
      await _wait(tester);
      for (final e in _biology.entries) {
        if (find.text(e.key).evaluate().isEmpty) continue;
        if (find.text(e.value).evaluate().isEmpty) continue;
        await tester.tap(find.text(e.value));
        break;
      }
      await _wait(tester, 800);
    },
  );

  _shot(
    'truefalse',
    () => TrueFalseScreen(title: 'Cell biology', cards: _flashcards),
  );

  _shot(
    'memory',
    () => MemoryScreen(title: 'Cell biology', cards: _flashcards),
    then: (tester) async {
      final tiles = find.descendant(
        of: find.byType(GridView),
        matching: find.byType(GestureDetector),
      );
      Future<String> open(int i) async {
        await tester.tap(tiles.at(i));
        await _wait(tester, 500);
        return tester
            .widgetList<Text>(find.descendant(of: tiles.at(i), matching: find.byType(Text)))
            .map((t) => t.data ?? '')
            .firstWhere((t) => _biology.containsKey(t) || _biology.containsValue(t));
      }

      bool pair(String a, String b) => _biology[a] == b || _biology[b] == a;

      // Look at every card once, then find three pairs and open one more.
      final seen = <String>[];
      final found = <int>{};
      for (var i = 0; i < 12; i += 2) {
        seen..add(await open(i))..add(await open(i + 1));
        if (pair(seen[i], seen[i + 1])) found.addAll([i, i + 1]);
        await _wait(tester, 1500);
      }
      for (var i = 0; i < 12 && found.length < 6; i++) {
        if (found.contains(i)) continue;
        final j = seen.indexWhere((t) => pair(seen[i], t));
        await open(i);
        await open(j);
        found.addAll([i, j]);
        await _wait(tester, 900);
      }
      await open([for (var i = 0; i < 12; i++) i].firstWhere((i) => !found.contains(i)));
    },
  );

  _shot(
    'leaderboard',
    () => MatchScreen(setId: 10, title: 'Cell biology', cards: _flashcards),
    then: (tester) async {
      // The game's clock is a real one: take about 15 seconds.
      await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 15)));
      for (final e in _biology.entries) {
        if (find.text(e.key).evaluate().isEmpty) continue;
        await tester.tap(find.text(e.key));
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(find.text(e.value));
        await _wait(tester, 900);
      }
      await _wait(tester, 6000); // the confetti falls down
      await tester.tap(find.text('Not now'));
      await _wait(tester);
    },
  );

  _shot('set', () => StudySetDetailScreen(set: StudySet.fromJson(_cell)));

  _shot(
    'flashcards',
    () => FlashcardsStudyScreen(
      setId: 10,
      title: 'Cell biology',
      cards: _flashcards,
      onResults: (_, _) {},
    ),
    then: (tester) async {
      // Three known, one still learning, then the next card.
      for (final dx in [300.0, 300.0, -300.0, 300.0]) {
        await tester.drag(find.text('TERM').last, Offset(dx, 0));
        await _wait(tester, 900);
      }
    },
  );

  _shot(
    'match',
    () => MatchScreen(setId: 10, title: 'Cell biology', cards: _flashcards),
    then: (tester) async {
      // Find two pairs, and pick one more tile.
      var found = 0;
      // The game's clock is a real one: take about 15 seconds.
      await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 15)));
      for (final e in _biology.entries) {
        if (find.text(e.key).evaluate().isEmpty) continue;
        await tester.tap(find.text(e.key));
        await tester.pump(const Duration(milliseconds: 200));
        if (found == 2) break;
        await tester.tap(find.text(e.value));
        await _wait(tester, 900);
        found++;
      }
    },
  );

  _shot(
    'speed',
    () => SpeedRoundScreen(setId: 10, title: 'Cell biology', cards: _flashcards),
    then: (tester) async {
      await tester.tap(find.byType(FilledButton).last);
      await _wait(tester, 1000);
      // Five right answers in a row.
      for (var i = 0; i < 5; i++) {
        final card = _biology.entries.firstWhere(
          (e) => find.text(e.value).evaluate().isNotEmpty,
        );
        await tester.tap(find.text(card.key));
        await _wait(tester, 1500);
      }
    },
  );

  _shot('class', () => ClassScreen(summary: StudyClass.fromJson(_class)));

  _shot('ai', () {
    final photo = File('${Directory.systemTemp.path}/landing_notes.pdf')
      ..writeAsStringSync('%PDF-1.4 demo');
    return AiCardsScreen(file: photo);
  });
}
