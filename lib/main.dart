import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart'; // PUSH
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'Utils/app_logger.dart';
import 'Utils/app_routes.dart';
import 'Utils/app_theme.dart';
import 'Utils/constants.dart';
import 'Utils/nav.dart'; // PUSH
import 'Utils/shared_prefs_manager.dart';
import 'firebase_options.dart';
import 'l10n/l10n.dart';
import 'providers/user_provider.dart';
import 'services/ad_service.dart';
import 'services/app_open_ad_manager.dart';
import 'services/config_service.dart';
import 'services/deep_link_service.dart';
import 'services/push_service.dart'; // PUSH

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // In release, a widget that fails to build shows a calm message
  // instead of a grey box (the error still goes to Crashlytics).
  if (kReleaseMode) {
    ErrorWidget.builder = (details) => const _BuildErrorBox();
  }

  // Everything here is independent, so run it all at the same time
  // instead of one after another.
  await Future.wait([
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]),
    _initFirebase(),
    _loadEnv(),
    SharedPrefsManager.init(),
    _initHive(),
  ]);

  // Uses the cached config right away; refreshes from the server in the
  // background (only waits for the network on the very first launch).
  // English or Somali, as picked in Settings.
  await AppLang.load();

  await ConfigService.init();

  // AdMob starts in the background -- ads wait for it, the app doesn't.
  AdService.init();

  final initialTheme = _themeModeFromString(SharedPrefsManager.themeMode);

  runApp(MyApp(initialThemeMode: initialTheme));

  // Shared post links (/p/{id}) open in the app.
  DeepLinkService.init();

  // App open ads when coming back to the app (free users).
  AppOpenAdManager.init();
}

Future<void> _initFirebase() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // PUSH: handles messages that arrive while the app is closed.
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);

    // Every uncaught error and crash goes to Crashlytics, so problems in
    // the field show up in the Firebase console.
    // (Release only: in debug you still see errors in the console.)
    if (kReleaseMode) {
      FlutterError.onError =
          FirebaseCrashlytics.instance.recordFlutterFatalError;
      PlatformDispatcher.instance.onError = (error, stack) {
        FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
        return true;
      };
    }
    AppLogger.i("Firebase initialized successfully", "MAIN");
  } catch (e) {
    AppLogger.e("Firebase initialization failed: $e");
  }
}

Future<void> _loadEnv() async {
  try {
    await dotenv.load(fileName: ".env");
    AppLogger.i(".env loaded", "MAIN");
  } catch (e) {
    AppLogger.w("Warning: .env file could not be loaded: $e", "MAIN");
  }
}

Future<void> _initHive() async {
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

  /// Switch the app language. The app rebuilds from the start screen.
  Future<void> setLanguage(String code) async {
    await AppLang.set(code);
    if (!mounted) return;
    setState(() {});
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
        // New key on language change: every screen rebuilds in it.
        key: ValueKey(AppLang.code),
        title: trf('{0} App', [Constants.appNameStill]),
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

        // Tap anywhere outside a text field to close the keyboard.
        builder: (context, child) => GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

/// Shown in release instead of a broken widget.
class _BuildErrorBox extends StatelessWidget {
  const _BuildErrorBox();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: Text(
          tr('Something went wrong here.'),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: TextStyle(color: Color(0xFF586380), fontSize: 14),
        ),
      ),
    );
  }
}
