import 'package:flutter/material.dart';

import '../screens/home_screen.dart';
import '../screens/html_viewer_page.dart';
import '../screens/login_screen.dart';
import '../screens/profile_screen.dart';

class AppRoutes {
  static final RouteObserver<ModalRoute<void>> routeObserver =
      RouteObserver<ModalRoute<void>>();

  static const String login = '/login';
  static const String home = '/home';
  static const String profile = '/profile';
  static const String appInitializer = '/app_initializer';
  static const String subjectsQuiz = '/subjects_quiz';
  static const String quiz = '/quiz';
  static const String lesson = '/lesson';
  static const String flashcards = '/flashcards';
  static const String credits = '/credits';
  static const String pdfViewer = '/pdf_viewer';
  static const String notifications = '/notifications';
  static const String support = '/support';
  static const String matchResult = '/match_result';
  static const String search = '/search';
  static const String leaderboard = '/leaderboard';
  static const String arena = '/arena';
  static const String pointsHistory = '/points_history';
  static const String htmlViewer = '/html_viewer';
  static const String onboarding = '/onboarding';
  static const String matchHistory = '/match_history';
  static const String welcomeOffer = '/welcome_offer';

  static final Map<String, WidgetBuilder> routes = <String, WidgetBuilder>{
    login: (_) => const LoginScreen(),
    home: (_) => const HomeScreen(),
    profile: (_) => const ProfileScreen(),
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
