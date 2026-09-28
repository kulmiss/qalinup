import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:ilays_flutter/Utils/shared_prefs_keys.dart';
import 'package:provider/provider.dart';

import '../Providers/user_provider.dart';
import '../Services/api_service.dart';
import 'app_logger.dart';
import 'app_routes.dart';

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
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

      AppLogger.i('TOKEN: $token');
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
      final dynamic userData = await ApiService().get(
        'user/me',
        requireAuth: true,
      );

      if (userData == null) {
        throw Exception("Backend returned null user data");
      }

      AppLogger.i('User data fetched successfully.', _tag);
      AppLogger.i('UserData: $userData', _tag);

      if (userData is Map<String, dynamic>) {
        if (!mounted) return;
        await Provider.of<UserProvider>(
          context,
          listen: false,
        ).setUserData(userData);
      }

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.home);
    } catch (apiError) {
      AppLogger.e(
        'Failed to fetch user data from backend: $apiError. Forcing re-login.',
      );

      await _secureStorage.delete(key: SharedPrefsKeys.authToken);
      await _firebaseAuth.signOut();

      if (mounted) {
        await Provider.of<UserProvider>(context, listen: false).clearUserData();
      }

      _navigateToLogin();
    }
  }

  void _navigateToLogin() {
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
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
              'Loading...',
              style: TextStyle(
                fontSize: 16,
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
