import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/constants.dart';
import '../../Utils/shared_prefs_keys.dart';
import '../../dialogs/appearance_bottom_sheet.dart';
import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../services/api_service.dart';
import '../../Utils/app_theme.dart';
import '../../widgets/auto_text.dart';

// import '../services/push_service.dart'; // uncomment if you have it

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const String tag = "LOGIN_SCREEN";

  bool isLoading = false;
  bool _googleSignInReady = false;

  final GoogleSignIn signIn = GoogleSignIn.instance;
  final FlutterSecureStorage secureStorage = const FlutterSecureStorage();

  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _privacyTap;

  @override
  void initState() {
    super.initState();
    _termsTap = TapGestureRecognizer()
      ..onTap = () => _openPage('terms', tr('Terms & Conditions'));
    _privacyTap = TapGestureRecognizer()
      ..onTap = () => _openPage('privacy', tr('Privacy Policy'));
    initializeGoogleSignIn();
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // TERMS / PRIVACY + APPEARANCE
  // ---------------------------------------------------------------------------

  void _openPage(String path, String title) =>
      AppRoutes.openWebPage(context, path: path, title: title);

  IconData _themeIcon(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
    }
  }

  void _openAppearance() {
    final currentMode = MyApp.of(context)?.themeMode ?? ThemeMode.system;
    AppearanceBottomSheet.show(
      context,
      currentMode: currentMode,
      onModeSelected: (newMode) {
        MyApp.of(context)?.setThemeMode(newMode);
        if (mounted) setState(() {});
      },
    );
  }

  /// English / Soomaali picker (same as in Settings).
  void _openLanguage() {
    final theme = Theme.of(context);

    Widget option(String code, String label) {
      final selected = AppLang.code == code;
      return ListTile(
        title: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? AppTheme.accentText(context) : theme.colorScheme.onSurface,
          ),
        ),
        trailing: selected
            ? Icon(Icons.check_circle_rounded, color: AppTheme.accentText(context))
            : null,
        onTap: () {
          Navigator.pop(context);
          if (!selected) MyApp.of(context)?.setLanguage(code);
        },
      );
    }

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  tr('Choose your language'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              option('en', 'English'),
              option('so', 'Soomaali'),
            ],
          )),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // GOOGLE SIGN IN INIT
  // ---------------------------------------------------------------------------

  Future<void> initializeGoogleSignIn() async {
    try {
      AppLogger.d("Initializing Google Sign-In...", tag);

      await signIn.initialize(
        serverClientId: '1013560111866-s9ee5dptvb12a94pmf5er6tgaacn6qam.apps.googleusercontent.com', // ← your server client id
      );

      if (!mounted) return;

      setState(() => _googleSignInReady = true);
      AppLogger.i("Google Sign-In initialized successfully", tag);
    } catch (e, stackTrace) {
      _googleSignInReady = false;
      AppLogger.e(
        "Google Sign-In initialization failed",
        tag: tag,
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  // ---------------------------------------------------------------------------
  // SIGN IN FLOW
  // ---------------------------------------------------------------------------

  Future<void> signInWithGoogle() async {
    if (isLoading) return;

    if (!_googleSignInReady) {
      if (mounted) {
        AppToast.warning(
          context,
          tr("Please wait"),
          description: tr("Google Sign-In is still initializing. Try again."),
        );
      }
      return;
    }

    try {
      setState(() => isLoading = true);

      // 1. Google Authentication
      final GoogleSignInAccount googleUser = await signIn.authenticate();
      AppLogger.i("Google account selected: ${googleUser.email}", tag);

      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final String? idToken = googleAuth.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception("Google ID token is missing");
      }

      // 2. Firebase Authentication
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);

      final firebaseUser = userCredential.user;
      if (firebaseUser == null) {
        throw Exception("Firebase user is null");
      }

      AppLogger.i("Firebase login success: ${firebaseUser.email}", tag);

      // 3. Send to Laravel (the server verifies the ID token)
      final String? firebaseIdToken = await firebaseUser.getIdToken();
      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw Exception("Firebase ID token is missing");
      }

      final data = await ApiService().post("auth/login", {
        'id_token': firebaseIdToken,
        'name': firebaseUser.displayName,
        'email': firebaseUser.email,
        'uid': firebaseUser.uid,
        'photo': firebaseUser.photoURL,
      });

      // Never log the response itself: it holds the login token.
      AppLogger.i("Laravel login response received", tag);

      if (data is! Map) {
        throw Exception("Invalid backend response");
      }

      final Map<String, dynamic> response = Map<String, dynamic>.from(data);

      // 4. Check backend status
      final bool backendStatus = _parseBool(response['status']);
      if (!backendStatus) {
        throw ApiException(
          response['message']?.toString() ?? "Couldn't sign you in.",
        );
      }

      // 5. Save token
      final dynamic rawToken = response['token'];
      if (rawToken == null || rawToken.toString().trim().isEmpty) {
        throw Exception("Token missing from backend response");
      }

      await secureStorage.write(
        key: SharedPrefsKeys.authToken,
        value: rawToken.toString(),
      );

      AppLogger.i("Laravel token saved securely", tag);

      // Optional: register push notifications
      // await PushService.register();

      if (!mounted) return;

      setState(() => isLoading = false);

      // 6. Navigate
      AppRoutes.restart(context);
    } catch (e, stackTrace) {
      if (mounted) setState(() => isLoading = false);

      AppLogger.e(
        "Google Sign-In failed",
        tag: tag,
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      // User closed the Google account picker: not an error.
      if (e is GoogleSignInException &&
          e.code == GoogleSignInExceptionCode.canceled) {
        return;
      }

      AppToast.error(
        context,
        tr("Couldn't sign in"),
        description: e is ApiException
            ? AppErrors.friendly(e)
            : tr('Please check your connection and try again.'),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // APPLE SIGN IN (COMING SOON)
  // ---------------------------------------------------------------------------

  void signInWithApple() {
    AppToast.info(
      context,
      tr("Coming Soon"),
      description: tr("Apple Sign-In will be available in a future update."),
    );
  }

  bool _parseBool(dynamic value) {
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      final v = value.trim().toLowerCase();
      return v == 'true' || v == '1' || v == 'yes';
    }
    return false;
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        systemOverlayStyle: theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          // Language
          TextButton.icon(
            onPressed: _openLanguage,
            icon: Icon(
              Icons.translate_rounded,
              size: 20,
              color: colorScheme.onSurface,
            ),
            label: Text(
              AppLang.isSomali ? 'Soomaali' : 'English',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              shape: const StadiumBorder(),
            ),
          ),
          // Appearance
          IconButton(
            tooltip: tr('Appearance'),
            onPressed: _openAppearance,
            icon: Icon(
              _themeIcon(MyApp.of(context)?.themeMode ?? ThemeMode.system),
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colorScheme.primary.withValues(alpha: 0.9),
                        colorScheme.primary.withValues(alpha: 0.65),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colorScheme.primary.withValues(alpha: 0.35),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    size: 52,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 36),

                Text(
                  tr('The best way to study.\nSign up for free.'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                    color: colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 16),

                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: Text(
                    trf('Make flashcards, play study games and learn faster with {0}.', [Constants.appNameStill]),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      height: 1.45,
                      color: colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ),

                const SizedBox(height: 48),

                // Google Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: (isLoading || !_googleSignInReady)
                        ? null
                        : signInWithGoogle,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isDark
                          ? colorScheme.surfaceContainerHigh
                          : Colors.white,
                      side: BorderSide(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.15)
                            : Colors.grey.shade300,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                        : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.g_mobiledata_rounded,
                          size: 28,
                          color: isDark ? Colors.white : Colors.redAccent,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: AutoText(
                            _googleSignInReady
                                ? tr('Continue with Google')
                                : tr('Preparing Google...'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Apple Button (Coming Soon)
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: OutlinedButton(
                    onPressed: isLoading ? null : signInWithApple,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: isDark
                          ? colorScheme.surfaceContainerHigh
                          : Colors.white,
                      side: BorderSide(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.15)
                            : Colors.grey.shade300,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.apple_rounded,
                          size: 26,
                          color: colorScheme.onSurface,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: AutoText(
                            tr('Continue with Apple'),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Terms
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text.rich(
                    TextSpan(
                      text: tr('By continuing, you agree to our '),
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 12.5,
                        color: colorScheme.onSurface.withValues(alpha: 0.55),
                      ),
                      children: [
                        TextSpan(
                          text: tr('Terms of Service'),
                          recognizer: _termsTap,
                          style: TextStyle(
                            color: AppTheme.accentText(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: tr(' and ')),
                        TextSpan(
                          text: tr('Privacy Policy'),
                          recognizer: _privacyTap,
                          style: TextStyle(
                            color: AppTheme.accentText(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}