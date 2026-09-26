import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'Utils/app_routes.dart';
import 'services/config_service.dart';
import '../Utils/constants.dart';
import '../Utils/app_logger.dart';
import '../Utils/shared_prefs_manager.dart';
import '../Utils/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // 1. Load environment variables
  try {
    await dotenv.load(fileName: ".env");
    AppLogger.i(".env loaded", "MAIN");
  } catch (e) {
    AppLogger.w("Warning: .env file could not be loaded: $e", "MAIN");
  }

  // 2. Initialize Shared Preferences (or storage)
  await SharedPrefsManager.init();

  // 3. Initialize Hive + open all required boxes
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

  // 4. Initialize ConfigService
  await ConfigService.init();

  // 5. Read saved theme from preferences
  final initialTheme = _themeModeFromString(SharedPrefsManager.themeMode);

  runApp(MyApp(initialThemeMode: initialTheme));
}

// =========================================================
// THEME HELPERS
// =========================================================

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

// =========================================================
// ROOT APP
// =========================================================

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
    return MaterialApp(
      title: 'Ilays App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _themeMode,

      // 2. Setup named routes configuration
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
      navigatorObservers: [AppRoutes.routeObserver],
    );
  }
}
