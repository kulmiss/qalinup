import 'package:flutter/material.dart';

import '../models/study_set.dart';
import '../models/topic.dart';
import '../models/user_summary.dart';
import '../screens/auth/login_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/premium/premium_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/shared/html_viewer_page.dart';
import '../screens/shared/notifications_screen.dart';
import '../screens/shared/search_screen.dart';
import '../screens/social/create_post_screen.dart';
import '../screens/social/post_detail_screen.dart';
import '../screens/social/posts_feed_screen.dart';
import '../screens/social/profile_screen.dart';
import '../screens/social/user_profile_screen.dart';
import '../screens/study/create_set_screen.dart';
import '../screens/study/study_set_detail_screen.dart';
import 'app_initializer.dart';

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
  static const String postsFeed = '/posts_feed';
  static const String createSet = '/create_set';
  static const String createPost = '/create_post';
  static const String premium = '/premium';

  // Routes that take arguments
  static const String htmlViewer = '/html_viewer';
  static const String studySetDetail = '/study_set_detail';
  static const String userProfile = '/user_profile';
  static const String postDetail = '/post_detail';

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
    createSet: (_) => const CreateSetScreen(),
    createPost: (_) => const CreatePostScreen(),
    premium: (_) => const PremiumScreen(),
  };

  /// Routes that carry typed arguments. Registered on
  /// MaterialApp(onGenerateRoute:). Each reads settings.arguments and
  /// casts it, so callers keep compile-time-checked helper methods below.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    switch (settings.name) {
      case htmlViewer:
        final a = args as Map<String, dynamic>;
        return _page(
          settings,
          HtmlViewerPage(htmlContent: a['htmlContent'], title: a['title']),
        );

      case postsFeed:
        // Optional topic: open the plain feed, or filtered by a topic.
        return _page(settings, PostsFeedScreen(initialTopic: args as Topic?));

      case studySetDetail:
        return _page(settings, StudySetDetailScreen(set: args as StudySet));

      case userProfile:
        final a = args as Map<String, dynamic>;
        return _page(
          settings,
          UserProfileScreen(
            userId: a['userId'] as int,
            initialUser: a['initialUser'] as UserSummary?,
          ),
        );

      case postDetail:
        return _page(settings, PostDetailScreen(postId: args as int));
    }

    return null; // falls back to `routes`
  }

  static MaterialPageRoute<dynamic> _page(RouteSettings s, Widget child) =>
      MaterialPageRoute(settings: s, builder: (_) => child);

  // ---------------- Typed helpers ----------------
  // Call these instead of Navigator.pushNamed with raw arguments, so the
  // argument types are checked at compile time.

  static Future<T?> openStudySet<T>(BuildContext context, StudySet set) =>
      Navigator.pushNamed<T>(context, studySetDetail, arguments: set);

  static Future<T?> openUserProfile<T>(
    BuildContext context, {
    required int userId,
    UserSummary? initialUser,
  }) => Navigator.pushNamed<T>(
    context,
    userProfile,
    arguments: {'userId': userId, 'initialUser': initialUser},
  );

  static Future<T?> openPostDetail<T>(BuildContext context, int postId) =>
      Navigator.pushNamed<T>(context, postDetail, arguments: postId);

  static Future<T?> openPostsFeed<T>(BuildContext context, {Topic? topic}) =>
      Navigator.pushNamed<T>(context, postsFeed, arguments: topic);

  static Future<T?> openHtmlViewer<T>(
    BuildContext context, {
    required String htmlContent,
    required String title,
  }) => Navigator.pushNamed<T>(
    context,
    htmlViewer,
    arguments: {'htmlContent': htmlContent, 'title': title},
  );
}
