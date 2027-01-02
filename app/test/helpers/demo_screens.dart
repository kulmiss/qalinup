// Every main screen of the app with made-up demo data (no server, no real
// people). Used by test/small_screen_test.dart and tool/ui_screens_test.dart.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/Utils/app_theme.dart';
import 'package:ilays_flutter/Utils/nav.dart';
import 'package:ilays_flutter/Utils/shared_prefs_manager.dart';
import 'package:ilays_flutter/dialogs/appearance_bottom_sheet.dart';
import 'package:ilays_flutter/dialogs/block_user_dialog.dart';
import 'package:ilays_flutter/dialogs/daily_goal_sheet.dart';
import 'package:ilays_flutter/dialogs/logout_dialog.dart';
import 'package:ilays_flutter/models/study_set.dart';
import 'package:ilays_flutter/models/today_info.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/screens/auth/login_screen.dart';
import 'package:ilays_flutter/screens/classes/class_add_sets_screen.dart';
import 'package:ilays_flutter/screens/classes/class_screen.dart';
import 'package:ilays_flutter/screens/classes/classes_screen.dart';
import 'package:ilays_flutter/screens/games/match_screen.dart';
import 'package:ilays_flutter/screens/games/memory_screen.dart';
import 'package:ilays_flutter/screens/games/mode_locked_screen.dart';
import 'package:ilays_flutter/screens/games/speed_round_screen.dart';
import 'package:ilays_flutter/screens/games/study_games_screens.dart';
import 'package:ilays_flutter/screens/games/test_options_screen.dart';
import 'package:ilays_flutter/screens/games/true_false_screen.dart';
import 'package:ilays_flutter/screens/home/home_screen.dart';
import 'package:ilays_flutter/screens/onboarding/onboarding_screen.dart';
import 'package:ilays_flutter/screens/premium/premium_screen.dart';
import 'package:ilays_flutter/screens/premium/premium_welcome_screen.dart';
import 'package:ilays_flutter/screens/premium/subscription_screen.dart';
import 'package:ilays_flutter/screens/settings/blocked_users_screen.dart';
import 'package:ilays_flutter/screens/settings/report_problem_screen.dart';
import 'package:ilays_flutter/screens/settings/settings_screen.dart';
import 'package:ilays_flutter/screens/settings/support_about_screen.dart';
import 'package:ilays_flutter/screens/shared/notifications_screen.dart';
import 'package:ilays_flutter/screens/shared/search_screen.dart';
import 'package:ilays_flutter/screens/social/create_post_screen.dart';
import 'package:ilays_flutter/screens/social/post_detail_screen.dart';
import 'package:ilays_flutter/screens/social/posts_feed_screen.dart';
import 'package:ilays_flutter/screens/social/profile_screen.dart';
import 'package:ilays_flutter/screens/social/user_profile_screen.dart';
import 'package:ilays_flutter/screens/study/ai_cards_screen.dart';
import 'package:ilays_flutter/screens/study/collection_screen.dart';
import 'package:ilays_flutter/screens/study/create_set_screen.dart';
import 'package:ilays_flutter/screens/study/flashcards_study_screen.dart';
import 'package:ilays_flutter/screens/study/review_screen.dart';
import 'package:ilays_flutter/screens/study/set_cards_screen.dart';
import 'package:ilays_flutter/screens/study/study_set_detail_screen.dart';
import 'package:ilays_flutter/services/ai_cards_service.dart';
import 'package:ilays_flutter/services/class_service.dart';
import 'package:ilays_flutter/widgets/achievements_section.dart';

import 'fake_api.dart';

// Long names on purpose: that is what breaks small screens.
const _me = {'id': 1, 'name': 'Amina Cabdiraxmaan', 'photo': null, 'is_premium': false};
const _omar = {'id': 2, 'name': 'Omar Maxamed Xasan', 'photo': null, 'is_premium': true};
const _sahra = {'id': 3, 'name': 'Sahra', 'photo': null, 'is_premium': false};

const _biology = {
  'Mitochondria': 'Makes energy for the cell',
  'Nucleus': 'Holds the DNA of the cell',
  'Ribosome': 'Builds proteins',
  'Chloroplast': 'Turns sunlight into food for the whole plant',
  'Cell wall': 'Gives a plant cell its shape',
  'Vacuole': 'Stores water and food',
  'Enzyme': 'Speeds up reactions',
  'Osmosis': 'Water moving through a membrane',
};

List<Map<String, dynamic>> _cards(int firstId) => [
  for (final (i, e) in _biology.entries.indexed)
    {'id': firstId + i, 'term': e.key, 'definition': e.value, 'position': i},
];

List<Flashcard> get demoCards => _cards(100).map(Flashcard.fromJson).toList();

const _topics = [
  {'id': 1, 'name': 'Biology', 'slug': 'biology', 'posts_count': 14, 'sets_count': 30},
  {'id': 2, 'name': 'Chemistry', 'slug': 'chemistry', 'posts_count': 4, 'sets_count': 12},
  {'id': 3, 'name': 'English', 'slug': 'english', 'posts_count': 2, 'sets_count': 9},
];

String _ago(Duration d) => DateTime.now().subtract(d).toUtc().toIso8601String();

Map<String, dynamic> _set(
  int id,
  String title,
  int cards, {
  Map<String, Object?> by = _me,
  int mastered = 0,
  int learning = 0,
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
  'created_at': _ago(const Duration(days: 9)),
  'last_studied_at': _ago(const Duration(hours: 5)),
  'topics': [_topics.first],
};

final _cell = _set(10, 'Cell biology', 8, mastered: 5, learning: 2);
final _chemistry = _set(
  11,
  'Chemistry basics for the final exam, chapters 1 to 12',
  124,
  by: _omar,
  mastered: 69,
  learning: 36,
);
final _english = _set(12, 'English vocabulary', 40, by: _sahra);

Map<String, dynamic> _post(int id, Map<String, Object?> by, String body) => {
  'id': id,
  'user_id': by['id'],
  'user': by,
  'body': body,
  'visible_to': 'everyone',
  'created_at': _ago(Duration(hours: id)),
  'likes_count': 1240,
  'liked_by_me': id.isEven,
  'images': <Object>[],
  'topics': _topics,
};

final _posts = [
  _post(1, _omar, 'Study a little every day. Ten cards now beat one hundred cards the night before the exam.'),
  _post(2, _me, 'My chemistry exam is tomorrow!'),
];

Map<String, dynamic> _student(int id, String name, int mastered, int learning) => {
  'id': id,
  'name': name,
  'photo': null,
  'is_premium': false,
  'sets': [
    {
      'study_set_id': 10,
      'sessions': 4,
      'cards_studied': 32,
      'mastered': mastered,
      'learning': learning,
      'last_studied_at': _ago(const Duration(hours: 3)),
    },
  ],
};

final _class = {
  'id': 5,
  'name': 'Biology 2A, Banaadir Secondary School',
  'role': 'owner',
  'owner': _me,
  'members_count': 34,
  'sets_count': 2,
  'join_code': 'BIO2A47',
  'join_url': 'https://example.test/c/BIO2A47',
};

Map<String, dynamic> _badge(String key, String title, String metric, int goal, int progress) => {
  'key': key,
  'title': title,
  'description': 'Study cards on many different days in a row.',
  'icon': '🔥',
  'metric': metric,
  'goal': goal,
  'progress': progress,
  'unlocked_at': progress >= goal ? _ago(const Duration(days: 3)) : null,
};

/// Answers for a user who has used the app for a while.
Object? demoAnswer(ApiCall call) {
  final path = call.path.split('?').first;
  return switch (path) {
    'home' => {
      'jump_back_in': [_chemistry, _cell],
      'others_studying': [_english, _chemistry],
      'popular_sets': [_chemistry, _english],
      'creators': [
        {..._omar, 'sets_count': 6},
        {..._sahra, 'sets_count': 4},
      ],
      'my_topics': ['biology', 'chemistry'],
      'topics': _topics,
      'sponsored': <Object>[],
      'quick_quiz': {
        'set': _cell,
        'questions': [
          {
            'card_id': 100,
            'prompt': 'Mitochondria',
            'options': _biology.values.take(4).toList(),
            'answer_index': 0,
          },
        ],
      },
      'top_topic': null,
      'streak': 126,
      'review': {'due': 112},
      'today': {
        'date': localDay(DateTime.now()),
        'done': 14,
        'freezes_left': 0,
        'freeze_used_this_week': true,
      },
    },
    'feed' => {
      'items': [
        {'type': 'post', 'post': _posts[0], 'score': 1},
        {'type': 'set', 'set': _chemistry, 'score': 1},
        {'type': 'post', 'post': _posts[1], 'score': 1},
      ],
      'next_before': null,
    },
    'study-sets/recent' || 'study-sets/saved' || 'study-sets' => [_chemistry, _cell, _english],
    'posts' => _posts,
    'posts/1' => _posts[0],
    'topics' => _topics,
    'blocks' => [_omar, _sahra],
    'users/2' => {..._omar, 'sets_count': 12, 'posts_count': 124, 'is_me': false},
    'users/2/sets' => [_chemistry],
    'users/2/posts' => [_posts[0]],
    'search' => {
      'sets': [_chemistry, _cell],
      'posts': _posts,
      'users': [_omar, _sahra],
      'topics': _topics,
    },
    'review' => {
      'cards': [
        for (final c in _cards(100)) {...c, 'study_set_id': 10, 'set_title': 'Cell biology'},
      ],
      'due_count': 8,
      'next_due_at': null,
    },
    'achievements' => [
      _badge('streak_7', 'Week warrior', 'study_streak', 7, 7),
      _badge('streak_30', 'Unstoppable for thirty', 'study_streak', 30, 12),
      _badge('cards', 'Card collector', 'cards_created', 500, 124),
      _badge('likes', 'Loved by everyone', 'likes_received', 1000, 640),
    ],
    'notifications' => {
      'items': [
        {
          'id': 1,
          'type': 'post_like',
          'actor': _omar,
          'post_id': 1,
          'post': {'body': 'Study a little every day.'},
          'created_at': _ago(const Duration(minutes: 5)),
        },
        {
          'id': 2,
          'type': 'achievement',
          'achievement': _badge('streak_7', 'Week warrior', 'study_streak', 7, 7),
          'read_at': _ago(const Duration(hours: 1)),
          'created_at': _ago(const Duration(days: 1)),
        },
      ],
      'next_before': null,
    },
    'subscription/plans' => [
      {'id': 1, 'name': 'Monthly', 'price': '1.00', 'days': 30},
      {'id': 2, 'name': 'Yearly', 'price': '10.00', 'days': 365},
    ],
    'subscription/history' => {
      'subscription': {
        'is_premium': true,
        'premium_until': DateTime.now().add(const Duration(days: 20)).toIso8601String(),
      },
      'days_left': 20,
      'payments': [
        {
          'reference': 'DEMO-1',
          'plan': 'Monthly',
          'days': 30,
          'amount': '1.00',
          'currency': 'USD',
          'phone': '252610000000',
          'state': 'paid',
          'created_at': _ago(const Duration(days: 10)),
        },
      ],
      'periods': [
        {
          'plan': 'Monthly',
          'starts_at': _ago(const Duration(days: 10)),
          'ends_at': DateTime.now().add(const Duration(days: 20)).toIso8601String(),
          'source': 'paid',
          'state': 'active',
        },
      ],
    },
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
    'classes' => [_class],
    'classes/5' => {
      ..._class,
      'sets': [_cell, _chemistry],
    },
    'classes/5/progress' => {
      'sets': <Object>[],
      'members': [
        _student(2, 'Omar Maxamed Xasan', 8, 0),
        _student(3, 'Sahra', 6, 2),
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
    _ => <String, dynamic>{},
  };
}

/// Answers for someone who just joined: nothing anywhere yet.
Object? emptyAnswer(ApiCall call) => switch (call.path.split('?').first) {
  'home' => {'jump_back_in': <Object>[], 'topics': <Object>[], 'streak': 0},
  'feed' || 'notifications' => {'items': <Object>[], 'next_before': null},
  'subscription/history' => {
    'subscription': {'is_premium': false},
    'payments': <Object>[],
    'periods': <Object>[],
  },
  'review' => {'cards': <Object>[], 'due_count': 0, 'next_due_at': null},
  'classes/5' => {..._class, 'sets': <Object>[], 'sets_count': 0, 'members_count': 0},
  'classes/5/progress' => {'sets': <Object>[], 'members': <Object>[]},
  'search' => {
    'sets': <Object>[],
    'posts': <Object>[],
    'users': <Object>[],
    'topics': <Object>[],
  },
  'users/2' => {..._omar, 'sets_count': 0, 'posts_count': 0, 'is_me': false},
  _ => <Object>[],
};

/// Opens a sheet or dialog on top of an empty page.
class _Opener extends StatefulWidget {
  final void Function(BuildContext context) open;
  const _Opener(this.open);

  @override
  State<_Opener> createState() => _OpenerState();
}

class _OpenerState extends State<_Opener> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void _ignore(Object? a, Object? b) {}

final Map<String, Widget Function()> demoScreens = {
  'home': () => const HomeScreen(),
  'library': () => const Scaffold(body: CollectionScreen()),
  'feed': () => const PostsFeedScreen(),
  'post': () => const PostDetailScreen(postKey: '1'),
  'create_post': () => const CreatePostScreen(),
  'create_set': () => const CreateSetScreen(),
  'set': () => StudySetDetailScreen(set: StudySet.fromJson(_cell)),
  'set_cards': () => SetCardsScreen(
    title: 'Cell biology',
    cards: demoCards,
    status: const {100: 'mastered', 101: 'learning'},
    starred: const {101},
    onToggleStar: (_) async {},
  ),
  'flashcards': () => FlashcardsStudyScreen(
    setId: 10,
    title: 'Cell biology',
    cards: demoCards,
    onResults: _ignore,
  ),
  'review': () => const ReviewScreen(),
  'test': () => TestScreen(title: 'Cell biology', cards: demoCards),
  'test_options': () => TestOptionsScreen(current: TestSettings.last, maxQuestions: 8),
  'match': () => MatchScreen(setId: 10, title: 'Cell biology', cards: demoCards),
  'true_false': () => TrueFalseScreen(title: 'Cell biology', cards: demoCards),
  'memory': () => MemoryScreen(title: 'Cell biology', cards: demoCards),
  'speed': () => SpeedRoundScreen(setId: 10, title: 'Cell biology', cards: demoCards),
  'mode_locked': () =>
      const ModeLockedScreen(modeTitle: 'Speed Round', modeIcon: Icons.bolt_rounded),
  'ai_cards': () => AiCardsScreen(
    file: File('${Directory.systemTemp.path}/demo_notes.pdf')
      ..writeAsStringSync('%PDF-1.4 demo'),
  ),
  'classes': () => const ClassesScreen(),
  'class': () => ClassScreen(summary: StudyClass.fromJson(_class)),
  'class_add_sets': () => ClassAddSetsScreen(studyClass: StudyClass.fromJson(_class)),
  'search': () => const SearchScreen(),
  'notifications': () => const NotificationsScreen(),
  'achievements': () => const AchievementsScreen(),
  'profile': () => const ProfileScreen(),
  'user_profile': () => const UserProfileScreen(userId: 2),
  'settings': () => const SettingsScreen(),
  'blocked': () => const BlockedUsersScreen(),
  'block_dialog': () => _Opener(
    (c) => confirmBlockUser(c, userId: 2, name: 'Omar Maxamed Xasan'),
  ),
  'support': () => const SupportAboutScreen(),
  'report_problem': () => const ReportProblemScreen(),
  'premium': () => const PremiumScreen(),
  'premium_welcome': () => const PremiumWelcomeScreen(planName: 'Monthly'),
  'subscription': () => const SubscriptionScreen(),
  'login': () => const LoginScreen(),
  'onboarding': () => const OnboardingScreen(),
  'daily_goal_sheet': () => const _Opener(DailyGoalSheet.show),
  'appearance_sheet': () => _Opener(
    (c) => AppearanceBottomSheet.show(c, currentMode: ThemeMode.light, onModeSelected: (_) {}),
  ),
  'logout_dialog': () => const _Opener(LogoutDialog.show),
};

/// Call in setUp.
Future<void> setUpDemo() async {
  await setUpFakeApp(prefs: {
    // One-time tips would cover the screens.
    for (final id in ['create', 'library', 'study_modes', 'game_match', 'game_speed'])
      'hint_seen_$id': true,
  });
  await SharedPrefsManager.init();
  // No ad plugin in tests.
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
    'plugins.flutter.io/google_mobile_ads',
    (_) async => const StandardMethodCodec().encodeSuccessEnvelope(null),
  );
  AiCardsService.usage.value = null;
}

/// Lets loading and animations finish. (pumpAndSettle never ends: some
/// screens animate forever.)
Future<void> waitForDemo(WidgetTester tester, [int ms = 2400]) async {
  for (var t = 0; t < ms; t += 100) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 1)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Opens [screen] as signed-in demo user, calls [then], and closes it.
Future<void> openDemo(
  WidgetTester tester,
  Widget Function() screen, {
  Size size = const Size(390, 844),
  double sharpness = 1,
  double textScale = 1,
  ThemeMode mode = ThemeMode.light,
  Object? Function(ApiCall) answer = demoAnswer,
  Key? pictureKey,
  required Future<void> Function() then,
}) async {
  tester.view.physicalSize = size * sharpness;
  tester.view.devicePixelRatio = sharpness;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final user = UserProvider();
  await user.setUserData({
    'id': 1,
    'uid': 'demo',
    'name': 'Amina Cabdiraxmaan',
    'email': 'amina@example.test',
    'daily_goal': 20,
  });

  await FakeApi(answer).run(() async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: pictureKey,
        child: ChangeNotifierProvider.value(
          value: user,
          child: ToastificationWrapper(
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: _withEmoji(AppTheme.lightTheme),
              darkTheme: _withEmoji(AppTheme.darkTheme),
              themeMode: mode,
              navigatorKey: rootNavigatorKey,
              navigatorObservers: [AppRoutes.routeObserver],
              routes: {...AppRoutes.routes}..remove(AppRoutes.initializer),
              onGenerateRoute: AppRoutes.onGenerateRoute,
              home: screen(),
            ),
          ),
        ),
      ),
    );
    await waitForDemo(tester);
    await then();

    // Let the screen's own timers end.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 2));
  });
}

ThemeData _withEmoji(ThemeData t) => t.copyWith(
  textTheme: t.textTheme.apply(fontFamilyFallback: ['Emoji']),
  primaryTextTheme: t.primaryTextTheme.apply(fontFamilyFallback: ['Emoji']),
);

/// Tests draw text as boxes until the real fonts are loaded.
Future<void> loadRealFonts() async {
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

