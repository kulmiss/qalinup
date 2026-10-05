import 'package:flutter/material.dart';

import '../screens/create_post_screen.dart';
import '../screens/create_set_screen.dart';
import '../screens/home_screen.dart';
import '../screens/html_viewer_page.dart';
import '../screens/login_screen.dart';
import '../screens/premium_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/search_screen.dart';
import '../screens/settings_screen.dart';
import 'app_initializer.dart';

class AppRoutes {
  static final RouteObserver<ModalRoute<void>> routeObserver =
      RouteObserver<ModalRoute<void>>();

  // Define root/initializer route
  static const String initializer = '/';

  static const String login = '/login';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String settings = '/settings';
  static const String search = '/search';
  static const String htmlViewer = '/html_viewer';
  static const String createSet = '/create_set';
  static const String createPost = '/create_post';
  static const String premium = '/premium';

  static final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    initializer: (_) => const AppInitializer(),
    login: (_) => const LoginScreen(),
    home: (_) => const HomeScreen(),
    profile: (_) => const ProfileScreen(),
    settings: (_) => const SettingsScreen(),
    search: (_) => const SearchScreen(),
    createSet: (_) => const CreateSetScreen(),
    createPost: (_) => const CreatePostScreen(),
    premium: (_) => const PremiumScreen(),
    htmlViewer: (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

      return HtmlViewerPage(
        htmlContent: args['htmlContent'],
        title: args['title'],
      );
    },
  };
}
