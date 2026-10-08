import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // PUSH
import 'package:provider/provider.dart';

import 'Utils/app_routes.dart';
import 'Utils/constants.dart';
import 'Utils/app_logger.dart';
import 'Utils/nav.dart'; // PUSH
import 'Utils/shared_prefs_manager.dart';
import 'Utils/app_theme.dart';
import 'services/config_service.dart';
import 'services/ad_service.dart';
import 'services/app_open_ad_manager.dart';
import 'services/deep_link_service.dart';
import 'services/push_service.dart'; // PUSH
import 'Providers/user_provider.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // PUSH: handles messages that arrive while the app is closed.
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    AppLogger.i("Firebase initialized successfully", "MAIN");
  } catch (e) {
    AppLogger.e("Firebase initialization failed: $e");
  }

  try {
    await dotenv.load(fileName: ".env");
    AppLogger.i(".env loaded", "MAIN");
  } catch (e) {
    AppLogger.w("Warning: .env file could not be loaded: $e", "MAIN");
  }

  await SharedPrefsManager.init();

  try {
    await Hive.initFlutter();

    await Future.wait([
      Hive.openBox<dynamic>(Constants.hiveApiCache),
      Hive.openBox<dynamic>(Constants.hiveAuth),
      Hive.openBox<dynamic>(Constants.hivePdf),
      Hive.openBox<dynamic>(Constants.hiveFlashcards),
      Hive.openBox<dynamic>(Constants.hivePendingSync),
    ]);

    AppLogger.i("Hive initialized", "MAIN");
  } catch (e) {
    AppLogger.e("Hive initialization failed: $e");
  }

  await ConfigService.init();

  // AdMob (free users only; Plus members never load ads).
  await AdService.init();

  final initialTheme = _themeModeFromString(SharedPrefsManager.themeMode);

  runApp(MyApp(initialThemeMode: initialTheme));

  // Shared post links (/p/{id}) open in the app.
  DeepLinkService.init();

  // App open ads when coming back to the app (free users).
  AppOpenAdManager.init();
}

ThemeMode _themeModeFromString(String value) {
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    case 'system':
    default:
      return ThemeMode.system;
  }
}

String _themeModeToString(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.light:
      return 'light';
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.system:
      return 'system';
  }
}

class MyApp extends StatefulWidget {
  final ThemeMode initialThemeMode;

  const MyApp({super.key, required this.initialThemeMode});

  static MyAppState? of(BuildContext context) {
    return context.findAncestorStateOfType<MyAppState>();
  }

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  late ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;

  @override
  void initState() {
    super.initState();
    _themeMode = widget.initialThemeMode;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await SharedPrefsManager.setThemeMode(_themeModeToString(mode));
    if (!mounted) return;
    setState(() {
      _themeMode = mode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => UserProvider())],
      child: MaterialApp(
        title: 'Ilays App',
        debugShowCheckedModeBanner: false,

        // PUSH + deep links: open screens from anywhere.
        navigatorKey: rootNavigatorKey,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _themeMode,
        initialRoute: AppRoutes.initializer,
        routes: AppRoutes.routes,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        navigatorObservers: [AppRoutes.routeObserver],
      ),
    );
  }
}
