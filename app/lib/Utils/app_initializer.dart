import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ilays_flutter/Utils/shared_prefs_keys.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../services/api_service.dart';
import '../services/device_info_service.dart';
import '../screens/onboarding/onboarding_screen.dart';
import 'app_logger.dart';
import 'app_routes.dart';
import '../l10n/l10n.dart';

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();

  /// Updates premium/profile from the server without blocking the user.
  /// Offline or slow network: they keep using the saved data.
  /// Expired session (401): ApiService already sends them to Login.
  @visibleForTesting
  static Future<void> refreshUserInBackground(UserProvider user) async {
    final version = user.version;
    try {
      final dynamic response = await ApiService().get(
        'user/me',
        useSaved: false, // older than what's on this phone (Plus just bought)
        requireAuth: true,
      );
      if (response is! Map) return;
      // Logged out, or changed their name or photo meanwhile: this answer is old.
      if (user.version != version) return;

      final Map<String, dynamic> userData = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'])
          : Map<String, dynamic>.from(response);

      await user.setUserData(userData);
      DeviceInfoService.sync();
      AppLogger.i('User data refreshed in background.', _AppInitializerState._tag);
    } catch (e) {
      AppLogger.w('Background user refresh failed: $e', _AppInitializerState._tag);
    }
  }
}

class _AppInitializerState extends State<AppInitializer> {
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  static const String _tag = 'APP_INITIALIZER';

  @override
  void initState() {
    super.initState();
    _checkInitialSession();
  }

  Future<void> _checkInitialSession() async {
    try {
      AppLogger.d('Checking authentication session...', _tag);

      final String? token = await _secureStorage.read(
        key: SharedPrefsKeys.authToken,
      );
      final User? firebaseUser = _firebaseAuth.currentUser;

      if (!mounted) return;

      final bool hasValidToken = token != null && token.trim().isNotEmpty;
      final bool hasFirebaseUser = firebaseUser != null;

      if (!hasValidToken || !hasFirebaseUser) {
        AppLogger.i(
          'Session incomplete (Token: $hasValidToken, Firebase User: $hasFirebaseUser). Navigating to Login.',
          _tag,
        );
        _navigateToLogin();
        return;
      }

      // Fast path: user saved on this phone -> open Home right away and
      // refresh the profile from the server in the background.
      final user = context.read<UserProvider>();
      await user.loadUserData();
      if (!mounted) return;

      if (user.isLoggedIn) {
        AppLogger.i('Cached user found. Opening app, refreshing in background.', _tag);
        OnboardingScreen.continueAfterLogin(context);
        AppInitializer.refreshUserInBackground(user);
        return;
      }

      // No saved user yet (first start after login/update): wait for it.
      AppLogger.i(
        'Valid token and Firebase user found. Fetching user profile...',
        _tag,
      );

      await _fetchUserData();
    } catch (e, stackTrace) {
      AppLogger.e(
        'Error checking authentication session',
        tag: _tag,
        error: e,
        stackTrace: stackTrace,
      );

      _navigateToLogin();
    }
  }

  Future<void> _fetchUserData() async {
    try {
      final dynamic response = await ApiService().get(
        'user/me',
        forceRefresh: true,
        requireAuth: true,
      );

      if (response is! Map) {
        throw Exception('Backend returned no user data');
      }

      // Works whether ApiService returns the whole body or just "data".
      final Map<String, dynamic> userData = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'])
          : Map<String, dynamic>.from(response);

      AppLogger.i(
        'User data fetched (premium: ${userData['subscription']?['is_premium']}, '
        'onboarded: ${userData['onboarding']?['done']}).',
        _tag,
      );

      if (!mounted) return;
      await context.read<UserProvider>().setUserData(userData);

      // Phone details -> server, in the background.
      DeviceInfoService.sync();

      // Home, or the walkthrough if this account hasn't finished it.
      if (!mounted) return;
      OnboardingScreen.continueAfterLogin(context);
    } catch (apiError) {
      AppLogger.e(
        'Failed to fetch user data from backend: $apiError. Forcing re-login.',
        tag: _tag,
      );

      await _secureStorage.delete(key: SharedPrefsKeys.authToken);
      await _firebaseAuth.signOut();

      if (mounted) {
        await context.read<UserProvider>().clearUserData(
          keepUnsentStudy: true,
        );
      }

      _navigateToLogin();
    }
  }

  void _navigateToLogin() {
    if (!mounted) return;
    AppRoutes.goLogin(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(strokeWidth: 3),
            const SizedBox(height: 24),
            Text(
              tr('Loading...'),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
