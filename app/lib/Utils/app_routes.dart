import 'dart:io';

import 'package:flutter/material.dart';

import '../services/ai_cards_service.dart';
import '../services/config_service.dart';

import '../models/post.dart';
import '../models/study_set.dart';
import '../models/topic.dart';
import '../models/user_summary.dart';
import '../screens/auth/login_screen.dart';
import '../screens/games/match_screen.dart';
import '../screens/games/memory_screen.dart';
import '../screens/games/mode_locked_screen.dart';
import '../screens/games/speed_round_screen.dart';
import '../screens/games/study_games_screens.dart';
import '../screens/games/test_options_screen.dart';
import '../screens/games/true_false_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/premium/premium_screen.dart';
import '../screens/premium/subscription_screen.dart';
import '../screens/premium/premium_welcome_screen.dart';
import '../screens/settings/blocked_users_screen.dart';
import '../screens/settings/report_problem_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/settings/support_about_screen.dart';
import '../screens/shared/html_viewer_page.dart';
import '../screens/shared/notifications_screen.dart';
import '../screens/shared/search_screen.dart';
import '../screens/social/create_post_screen.dart';
import '../screens/social/post_detail_screen.dart';
import '../screens/social/posts_feed_screen.dart';
import '../screens/social/profile_screen.dart';
import '../screens/social/user_profile_screen.dart';
import '../screens/study/ai_cards_screen.dart';
import '../screens/study/collection_screen.dart';
import '../screens/study/create_set_screen.dart';
import '../screens/study/flashcards_study_screen.dart';
import '../screens/study/review_screen.dart';
import '../screens/classes/class_add_sets_screen.dart';
import '../screens/classes/class_screen.dart';
import '../screens/classes/classes_screen.dart';
import '../services/class_service.dart';
import '../services/offline_queue.dart';
import '../screens/study/set_cards_screen.dart';
import '../screens/study/study_set_detail_screen.dart';
import '../widgets/achievements_section.dart';
import '../widgets/post_card.dart';
import '../widgets/study_set_widgets.dart';
import 'app_initializer.dart';
import 'constants.dart';
import 'nav.dart';

/// {cardId: answeredRight}, sent by the study games when they close.
/// [finished]: the game was played to the end (not left early).
typedef CardResults =
    void Function(Map<int, bool> results, bool finished);

/// What these answers would save, for a round that is still open.
typedef RoundItems =
    List<StudyItem> Function(Map<int, bool> results, bool finished);

/// All navigation in the app goes through here: route names, the
/// route table, typed `open…` helpers and the `go…` helpers that
/// clear the back stack. Screens never call Navigator.push* directly
/// (only Navigator.pop to close themselves).
class AppRoutes {
  static final RouteObserver<ModalRoute<void>> routeObserver =
      RouteObserver<ModalRoute<void>>();

  // ---- Route names ----
  static const String initializer = '/';
  static const String login = '/login';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String search = '/search';
  static const String notifications = '/notifications';
  static const String premium = '/premium';
  static const String subscription = '/subscription';
  static const String reportProblem = '/report_problem';
  static const String supportAbout = '/support_about';
  static const String blockedUsers = '/blocked_users';

  // Routes that take arguments
  static const String postsFeed = '/posts_feed';
  static const String createSet = '/create_set';
  static const String createPost = '/create_post';
  static const String htmlViewer = '/html_viewer';
  static const String studySetDetail = '/study_set_detail';
  static const String userProfile = '/user_profile';
  static const String postDetail = '/post_detail';
  static const String achievements = '/achievements';
  static const String classes = '/classes';
  static const String studyClass = '/class';
  static const String classAddSets = '/class/add_sets';
  static const String imageViewer = '/image_viewer';
  static const String premiumWelcome = '/premium_welcome';

  // Study (open full screen, like a dialog)
  static const String flashcardsStudy = '/study/flashcards';
  static const String review = '/study/review';
  static const String setCards = '/study/cards';
  static const String aiCards = '/study/ai_cards';
  static const String test = '/games/test';
  static const String testOptions = '/games/test_options';
  static const String match = '/games/match';
  static const String trueFalse = '/games/true_false';
  static const String memory = '/games/memory';
  static const String speedRound = '/games/speed_round';
  static const String modeLocked = '/games/locked';

  /// Simple, no-argument routes. Registered on MaterialApp(routes:).
  static final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    initializer: (_) => const AppInitializer(),
    login: (_) => const LoginScreen(),
    onboarding: (_) => const OnboardingScreen(),
    home: (_) => const HomeScreen(),
    profile: (_) => const ProfileScreen(),
    settings: (_) => const SettingsScreen(),
    search: (_) => const SearchScreen(),
    notifications: (_) => const NotificationsScreen(),
    premium: (_) => const PremiumScreen(),
    subscription: (_) => const SubscriptionScreen(),
    reportProblem: (_) => const ReportProblemScreen(),
    supportAbout: (_) => const SupportAboutScreen(),
    blockedUsers: (_) => const BlockedUsersScreen(),
  };

  /// Routes that carry arguments. Registered on
  /// MaterialApp(onGenerateRoute:). Callers use the typed helpers below,
  /// so the casts here always match.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      // ---------------- Social / shared ----------------
      case htmlViewer:
        final a = args as ({String title, String? htmlContent, String? url});
        return _page(
          settings,
          HtmlViewerPage(
            title: a.title,
            htmlContent: a.htmlContent,
            url: a.url,
          ),
        );

      case postsFeed:
        // Optional topic: open the plain feed, or filtered by a topic.
        return _page(settings, PostsFeedScreen(initialTopic: args as Topic?));

      case userProfile:
        final a = args as ({int userId, UserSummary? initialUser});
        return _page(
          settings,
          UserProfileScreen(userId: a.userId, initialUser: a.initialUser),
        );

      case postDetail:
        // An id (notifications, pushes) or a share code (links).
        return _page(settings, PostDetailScreen(postKey: '$args'));

      case createPost:
        // null = new post, a Post = edit it.
        return _page(settings, CreatePostScreen(post: args as Post?));

      case achievements:
        // Optional badge key to pop open.
        return _page(settings, AchievementsScreen(openKey: args as String?));

      case imageViewer:
        final a =
            args as ({List<String> urls, List<String> heroTags, int index});
        // See-through route, so the image's Hero flies over the feed.
        return PageRouteBuilder(
          settings: settings,
          opaque: false,
          barrierColor: Colors.black,
          transitionDuration: const Duration(milliseconds: 250),
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (_, _, _) => ImageViewerScreen(
            imageUrls: a.urls,
            heroTags: a.heroTags,
            initialIndex: a.index,
          ),
          transitionsBuilder: (_, anim, _, child) =>
              FadeTransition(opacity: anim, child: child),
        );

      case premiumWelcome:
        // Fades in over the paywall it replaces.
        return PageRouteBuilder(
          settings: settings,
          transitionDuration: const Duration(milliseconds: 450),
          pageBuilder: (_, _, _) =>
              PremiumWelcomeScreen(planName: args as String?),
          transitionsBuilder: (_, anim, _, child) => FadeTransition(
            opacity: CurvedAnimation(parent: anim, curve: Curves.easeOut),
            child: child,
          ),
        );

      // ---------------- Sets ----------------
      case createSet:
        // null = new set, a StudySet = edit it.
        return _page(settings, CreateSetScreen(set: args as StudySet?));

      case studySetDetail:
        final a = args as ({StudySet set, bool canReport, String? play});
        return _page(
          settings,
          StudySetDetailScreen(set: a.set, canReport: a.canReport, play: a.play),
        );

      case setCards:
        final a =
            args
                as ({
                  String title,
                  List<Flashcard> cards,
                  Map<int, String> status,
                  Set<int> starred,
                  Future<void> Function(int cardId) onToggleStar,
                  CardGroup? initialFilter,
                  bool initialStarredOnly,
                });
        return _page(
          settings,
          SetCardsScreen(
            title: a.title,
            cards: a.cards,
            status: a.status,
            starred: a.starred,
            onToggleStar: a.onToggleStar,
            initialFilter: a.initialFilter,
            initialStarredOnly: a.initialStarredOnly,
          ),
        );

      // ---------------- Study games (full screen) ----------------
      case flashcardsStudy:
        final a =
            args
                as ({
                  int setId,
                  String title,
                  List<Flashcard> cards,
                  CardResults onResults,
                });
        return _page(
          settings,
          FlashcardsStudyScreen(
            setId: a.setId,
            title: a.title,
            cards: a.cards,
            onResults: a.onResults,
          ),
          fullscreen: true,
        );

      case classes:
        return _page(settings, ClassesScreen(joinCode: args as String?));

      case studyClass:
        return _page(settings, ClassScreen(summary: args as StudyClass));

      case classAddSets:
        return _page(settings, ClassAddSetsScreen(studyClass: args as StudyClass));

      case aiCards:
        return _page(settings, AiCardsScreen(file: args as File?));

      case review:
        return _page(settings, const ReviewScreen(), fullscreen: true);

      case test:
        final a =
            args
                as ({
                  String title,
                  List<Flashcard> cards,
                  CardResults? onResults,
                  RoundItems? roundItems,
                });
        return _page(
          settings,
          TestScreen(
            title: a.title,
            cards: a.cards,
            onResults: a.onResults,
            roundItems: a.roundItems,
          ),
          fullscreen: true,
        );

      case testOptions:
        final a = args as ({TestSettings current, int maxQuestions});
        return _page(
          settings,
          TestOptionsScreen(current: a.current, maxQuestions: a.maxQuestions),
          fullscreen: true,
        );

      case match:
        final a =
            args
                as ({
                  int setId,
                  String title,
                  List<Flashcard> cards,
                  String? shareKey,
                  CardResults? onResults,
                });
        return _page(
          settings,
          MatchScreen(
            setId: a.setId,
            title: a.title,
            cards: a.cards,
            shareKey: a.shareKey,
            onResults: a.onResults,
          ),
          fullscreen: true,
        );

      case trueFalse:
        final a =
            args
                as ({
                  String title,
                  List<Flashcard> cards,
                  CardResults? onResults,
                });
        return _page(
          settings,
          TrueFalseScreen(
            title: a.title,
            cards: a.cards,
            onResults: a.onResults,
          ),
          fullscreen: true,
        );

      case memory:
        final a =
            args
                as ({
                  String title,
                  List<Flashcard> cards,
                  CardResults? onResults,
                });
        return _page(
          settings,
          MemoryScreen(title: a.title, cards: a.cards, onResults: a.onResults),
          fullscreen: true,
        );

      case speedRound:
        final a =
            args
                as ({
                  int setId,
                  String title,
                  List<Flashcard> cards,
                  String? shareKey,
                  CardResults? onResults,
                });
        return _page(
          settings,
          SpeedRoundScreen(
            setId: a.setId,
            title: a.title,
            cards: a.cards,
            shareKey: a.shareKey,
            onResults: a.onResults,
          ),
          fullscreen: true,
        );

      case modeLocked:
        final a = args as ({String modeTitle, IconData modeIcon});
        return _page(
          settings,
          ModeLockedScreen(modeTitle: a.modeTitle, modeIcon: a.modeIcon),
          fullscreen: true,
        );
    }

    return null; // falls back to `routes`
  }

  static MaterialPageRoute<dynamic> _page(
    RouteSettings s,
    Widget child, {
    bool fullscreen = false,
  }) => MaterialPageRoute(
    settings: s,
    fullscreenDialog: fullscreen,
    builder: (_) => child,
  );

  /// Pushes a named route and casts its result. (The routes are built
  /// as `MaterialPageRoute<dynamic>`, so `pushNamed<SomeType>` directly
  /// would throw a type error.)
  static Future<T?> _push<T>(
    BuildContext context,
    String name, {
    Object? arguments,
  }) async {
    final result = await Navigator.pushNamed<Object?>(
      context,
      name,
      arguments: arguments,
    );
    return result is T ? result : null;
  }

  // =====================================================================
  // Root screens — clear the back stack. [context] is optional where the
  // call can come from outside the widget tree (API errors, maintenance).
  // =====================================================================

  static NavigatorState? _nav(BuildContext? context) =>
      context != null ? Navigator.of(context) : rootNavigatorKey.currentState;

  static void _resetTo(BuildContext? context, String name) =>
      _nav(context)?.pushNamedAndRemoveUntil(name, (_) => false);

  /// Back to the start screen; it decides login, onboarding or home.
  static void restart([BuildContext? context]) => _resetTo(context, initializer);

  /// Login with nothing behind it (logout, session expired, account deleted).
  static void goLogin([BuildContext? context]) => _resetTo(context, login);

  static void goOnboarding(BuildContext context) =>
      _resetTo(context, onboarding);

  /// Home with nothing behind it. [thenPremium]: open the paywall on top,
  /// so closing it lands on Home.
  static void goHome(BuildContext context, {bool thenPremium = false}) {
    final nav = Navigator.of(context);
    nav.pushNamedAndRemoveUntil(home, (_) => false);
    if (thenPremium) nav.pushNamed(premium);
  }

  // =====================================================================
  // Typed helpers — call these instead of Navigator.push / pushNamed.
  // =====================================================================

  // ---------------- No-argument screens ----------------

  static Future<T?> openProfile<T>(BuildContext context) =>
      _push<T>(context, profile);

  static Future<T?> openSettings<T>(BuildContext context) =>
      _push<T>(context, settings);

  static Future<T?> openSearch<T>(BuildContext context) =>
      _push<T>(context, search);

  static Future<T?> openNotifications<T>(BuildContext context) =>
      _push<T>(context, notifications);

  static Future<T?> openPremium<T>(BuildContext context) =>
      _push<T>(context, premium);

  /// Suggested cards from a photo or PDF; null when nothing was added.
  /// No [file]: tells that this month's limit is reached.
  static Future<List<AiCard>?> openAiCards(BuildContext context, File? file) =>
      _push<List<AiCard>>(context, aiCards, arguments: file);

  /// "My subscription": Plus status, payments with receipts, history.
  static Future<T?> openSubscription<T>(BuildContext context) =>
      _push<T>(context, subscription);

  /// Swaps the paywall for the "Welcome to Plus" screen. [result] goes
  /// back to whoever opened the paywall.
  static Future<void> replaceWithPremiumWelcome(
    BuildContext context, {
    String? planName,
    Object? result,
  }) => Navigator.pushReplacementNamed<Object?, Object?>(
    context,
    premiumWelcome,
    arguments: planName,
    result: result,
  );

  /// Terms or privacy page from the website ([path]: 'terms' / 'privacy').
  static Future<T?> openWebPage<T>(
    BuildContext context, {
    required String path,
    required String title,
  }) => openHtmlViewer<T>(
    context,
    title: title,
    url: '${Constants.baseUrl}/$path',
  );

  static Future<T?> openReportProblem<T>(BuildContext context) =>
      _push<T>(context, reportProblem);

  static Future<T?> openSupportAbout<T>(BuildContext context) =>
      _push<T>(context, supportAbout);

  static Future<T?> openBlockedUsers<T>(BuildContext context) =>
      _push<T>(context, blockedUsers);

  // ---------------- Social / shared ----------------

  static Future<T?> openUserProfile<T>(
    BuildContext context, {
    required int userId,
    UserSummary? initialUser,
  }) => _push<T>(
    context,
    userProfile,
    arguments: (userId: userId, initialUser: initialUser),
  );

  /// [postKey]: the post id, or the share code from a link.
  static Future<T?> openPostDetail<T>(BuildContext context, Object postKey) =>
      _push<T>(context, postDetail, arguments: postKey);

  /// With posts turned off, only a topic page opens (its sets only).
  static Future<T?> openPostsFeed<T>(BuildContext context, {Topic? topic}) {
    if (topic == null && !ConfigService.postsEnabled) return Future.value();
    return _push<T>(context, postsFeed, arguments: topic);
  }

  /// New post (no [post]) or edit one. Returns the saved Post.
  static Future<Post?> openCreatePost(BuildContext context, {Post? post}) {
    if (!ConfigService.postsEnabled) return Future.value();
    return _push<Post>(
      context,
      createPost,
      arguments: post,
    ).whenComplete(CollectionScreen.refresh);
  }

  static Future<T?> openAchievements<T>(
    BuildContext context, {
    String? openKey,
  }) => _push<T>(context, achievements, arguments: openKey);

  /// HTML page from [url] (loaded with the auth token) or [htmlContent].
  static Future<T?> openHtmlViewer<T>(
    BuildContext context, {
    required String title,
    String? htmlContent,
    String? url,
  }) => _push<T>(
    context,
    htmlViewer,
    arguments: (title: title, htmlContent: htmlContent, url: url),
  );

  static Future<T?> openImageViewer<T>(
    BuildContext context, {
    required List<String> urls,
    required List<String> heroTags,
    int index = 0,
  }) => _push<T>(
    context,
    imageViewer,
    arguments: (urls: urls, heroTags: heroTags, index: index),
  );

  // ---------------- Sets ----------------

  /// [canReport] false on your own sets (no report / save buttons).
  /// [play]: starts this game ('match' or 'speed_round') on top of the page.
  static Future<T?> openStudySet<T>(
    BuildContext context,
    StudySet set, {
    bool canReport = true,
    String? play,
  }) => _push<T>(
    context,
    studySetDetail,
    arguments: (set: set, canReport: canReport, play: play),
  ).whenComplete(CollectionScreen.refresh); // progress / saved may change

  /// New set (no [set]) or edit one. Returns what the editor returns.
  static Future<Object?> openCreateSet(BuildContext context, {StudySet? set}) {
    if (!ConfigService.setsEnabled) return Future.value();
    return _push<Object?>(
      context,
      createSet,
      arguments: set,
    ).whenComplete(CollectionScreen.refresh);
  }

  static Future<T?> openSetCards<T>(
    BuildContext context, {
    required String title,
    required List<Flashcard> cards,
    required Map<int, String> status,
    required Set<int> starred,
    required Future<void> Function(int cardId) onToggleStar,
    CardGroup? initialFilter,
    bool initialStarredOnly = false,
  }) => _push<T>(
    context,
    setCards,
    arguments: (
      title: title,
      cards: cards,
      status: status,
      starred: starred,
      onToggleStar: onToggleStar,
      initialFilter: initialFilter,
      initialStarredOnly: initialStarredOnly,
    ),
  );

  // ---------------- Study games ----------------

  static Future<T?> openFlashcards<T>(
    BuildContext context, {
    required int setId,
    required String title,
    required List<Flashcard> cards,
    required CardResults onResults,
  }) => _push<T>(
    context,
    flashcardsStudy,
    arguments: (setId: setId, title: title, cards: cards, onResults: onResults),
  );

  /// My classes. [joinCode] (from a link) opens "Join class" with it.
  static Future<void> openClasses(BuildContext context, {String? joinCode}) {
    if (!ConfigService.setsEnabled) return Future.value();
    return _push<void>(context, classes, arguments: joinCode);
  }

  static Future<void> openClass(BuildContext context, StudyClass c) =>
      _push<void>(context, studyClass, arguments: c);

  static Future<void> openClassAddSets(BuildContext context, StudyClass c) =>
      _push<void>(context, classAddSets, arguments: c);

  /// Smart review: the cards that are due, from all your sets.
  static Future<T?> openReview<T>(BuildContext context) =>
      _push<T>(context, review);

  static Future<T?> openTest<T>(
    BuildContext context, {
    required String title,
    required List<Flashcard> cards,
    CardResults? onResults,
    RoundItems? roundItems,
  }) => _push<T>(
    context,
    test,
    arguments: (title: title, cards: cards, onResults: onResults, roundItems: roundItems),
  );

  /// Test options; returns the new settings, or null if closed.
  static Future<TestSettings?> openTestOptions(
    BuildContext context, {
    required TestSettings current,
    required int maxQuestions,
  }) => _push<TestSettings>(
    context,
    testOptions,
    arguments: (current: current, maxQuestions: maxQuestions),
  );

  static Future<T?> openMatch<T>(
    BuildContext context, {
    required int setId,
    required String title,
    required List<Flashcard> cards,
    String? shareKey,
    CardResults? onResults,
  }) => _push<T>(
    context,
    match,
    arguments: (setId: setId, title: title, cards: cards, shareKey: shareKey, onResults: onResults),
  );

  static Future<T?> openTrueFalse<T>(
    BuildContext context, {
    required String title,
    required List<Flashcard> cards,
    CardResults? onResults,
  }) => _push<T>(
    context,
    trueFalse,
    arguments: (title: title, cards: cards, onResults: onResults),
  );

  static Future<T?> openMemory<T>(
    BuildContext context, {
    required String title,
    required List<Flashcard> cards,
    CardResults? onResults,
  }) => _push<T>(
    context,
    memory,
    arguments: (title: title, cards: cards, onResults: onResults),
  );

  static Future<T?> openSpeedRound<T>(
    BuildContext context, {
    required int setId,
    required String title,
    required List<Flashcard> cards,
    String? shareKey,
    CardResults? onResults,
  }) => _push<T>(
    context,
    speedRound,
    arguments: (setId: setId, title: title, cards: cards, shareKey: shareKey, onResults: onResults),
  );

  /// "You've finished your free …" screen. True if they went to Premium.
  static Future<bool?> openModeLocked(
    BuildContext context, {
    required String modeTitle,
    required IconData modeIcon,
  }) => _push<bool>(
    context,
    modeLocked,
    arguments: (modeTitle: modeTitle, modeIcon: modeIcon),
  );
}
