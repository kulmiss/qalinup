import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:provider/provider.dart';

import '../Utils/app_logger.dart';
import '../Utils/app_routes.dart';
import '../Utils/nav.dart';
import '../Utils/shared_prefs_keys.dart';
import '../Utils/shared_prefs_manager.dart';
import '../providers/user_provider.dart';
import 'api_service.dart';
import 'deep_link_service.dart';
import 'notification_service.dart';

/// Called by Firebase when a message arrives while the app is closed.
/// The system tray already shows `notification` messages, so nothing to do.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {}

/// Result of turning push on from Settings.
enum PushToggleResult { ok, blocked, failed }

/// Firebase push: permission, device token, showing messages while the app
/// is open, and opening the right screen when one is tapped.
class PushService {
  static const _tag = 'PushService';

  static final _fm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();

  /// Must match the channel id the server sends (android.channel_id).
  /// White-on-transparent "Q" (android/app/src/main/res/drawable-*).
  /// Android paints it as a flat silhouette, so it must have no background.
  static const _icon = '@drawable/ic_stat_icon_removebg_preview';

  /// Brand blue for the icon circle in the notification shade.
  static const _iconColor = Color(0xFF3B82F6);

  static const _channel = AndroidNotificationChannel(
    'ilays_default',
    'Activity',
    description: 'Likes and other activity on your posts',
    importance: Importance.high,
  );

  /// Listeners and the local plugin: set up once per app run.
  static bool _setupDone = false;
  static String? _token;

  /// The user's choice in Settings (device setting, survives logout).
  static bool get enabled => SharedPrefsManager.getBool(
    SharedPrefsKeys.notificationsEnabled,
    defaultValue: true,
  );

  /// Call once the user is logged in (the token is saved to their account).
  /// Safe to call again after logging in with another account.
  static Future<void> init() async {
    try {
      await _setup();

      if (!enabled) {
        AppLogger.i('Push disabled in settings -- not registering', _tag);
        return;
      }

      final perm = await _fm.requestPermission();
      AppLogger.i('Push permission: ${perm.authorizationStatus.name}', _tag);

      final token = await _fm.getToken();
      if (token != null) await _register(token);
    } catch (e) {
      AppLogger.e('Push init failed: $e', tag: _tag);
    }
  }

  /// One-time: local notifications, channel and Firebase listeners.
  static Future<void> _setup() async {
    if (_setupDone) return;
    _setupDone = true;

    await _local.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
      ),
      // Tapped a notification we showed while the app was open.
      onDidReceiveNotificationResponse: (r) => _open(_payload(r)),
    );
    await _local
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);

    await openedFromOwn();

    // Firebase rotated the token: send the new one (if push is on).
    _fm.onTokenRefresh.listen(_register);

    // App open: Android doesn't show it by itself, so we do.
    FirebaseMessaging.onMessage.listen((m) {
      AppLogger.i('Push while open: ${m.data}', _tag);
      NotificationService.refreshUnread();
      handleData(m.data);

      final n = m.notification;
      if (n == null || !enabled) return;

      _local.show(
        id: m.hashCode,
        title: n.title,
        body: n.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: _icon,
            color: _iconColor,
          ),
        ),
        payload: jsonEncode(m.data),
      );
    });

    // Tapped while the app was in the background.
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(m.data));

    // Tapped while the app was closed (opened the app).
    final initial = await _fm.getInitialMessage();
    if (initial != null) {
      // Wait for the first screen to be on the navigator.
      WidgetsBinding.instance.addPostFrameCallback((_) => _open(initial.data));
    }
  }

  /// Tapped a notification we showed ourselves, but the app was closed since:
  /// it starts the app and nobody else tells us which one it was.
  @visibleForTesting
  static Future<void> openedFromOwn() async {
    try {
      final launch = await _local.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if (launch?.didNotificationLaunchApp != true || response == null) return;
      // Wait for the first screen to be on the navigator.
      WidgetsBinding.instance.addPostFrameCallback((_) => _open(_payload(response)));
    } catch (e) {
      AppLogger.w('Launch notification not read: $e', _tag); // the rest goes on
    }
  }

  static Map<String, dynamic> _payload(NotificationResponse r) =>
      r.payload == null ? {} : Map<String, dynamic>.from(jsonDecode(r.payload!));

  static Future<void> _register(String token) async {
    _token = token;
    if (!enabled) return;

    try {
      await ApiService().post('devices', {
        'token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
      }, requireAuth: true);
      AppLogger.i('Push token registered', _tag);
    } catch (e) {
      AppLogger.w('Push token register failed: $e', _tag);
    }
  }

  /// Removes this phone's token from the current account.
  static Future<void> _removeToken() async {
    final token = _token ?? await _fm.getToken();
    if (token == null) return;
    await ApiService().post('devices/remove', {
      'token': token,
    }, requireAuth: true);
    AppLogger.i('Push token removed', _tag);
  }

  /// Settings toggle. Saves the choice and registers or removes the token.
  static Future<PushToggleResult> setEnabled(bool on) async {
    try {
      if (on) {
        final perm = await _fm.requestPermission();
        if (perm.authorizationStatus == AuthorizationStatus.denied) {
          AppLogger.w('Push blocked by the system', _tag);
          return PushToggleResult.blocked;
        }

        await SharedPrefsManager.saveBool(
          SharedPrefsKeys.notificationsEnabled,
          true,
        );
        await _setup();

        final token = await _fm.getToken();
        if (token != null) await _register(token);
      } else {
        await _removeToken();
        await SharedPrefsManager.saveBool(
          SharedPrefsKeys.notificationsEnabled,
          false,
        );
      }

      AppLogger.i('Push ${on ? 'enabled' : 'disabled'} from settings', _tag);
      return PushToggleResult.ok;
    } catch (e) {
      AppLogger.w('Push toggle failed: $e', _tag);
      return PushToggleResult.failed;
    }
  }

  /// Call on logout so this phone stops getting the old account's pushes.
  /// Listeners stay; init() registers again for the next account.
  static Future<void> unregister() async {
    try {
      await _removeToken();
    } catch (e) {
      AppLogger.w('Push token remove failed: $e', _tag);
    }
  }

  /// What a push changes in the app itself (shown or tapped).
  /// "Plus is on" can come long after the payment screen gave up (the
  /// webhook confirmed it): switch the open app to Plus now.
  @visibleForTesting
  static Future<void> handleData(Map<String, dynamic> data) async {
    if (data['type'] != 'premium_activated') return;
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return;
    final user = ctx.read<UserProvider>();

    try {
      final until = DateTime.tryParse('${data['premium_until'] ?? ''}');
      if (until != null) {
        await user.setSubscription({'premium_until': until.toIso8601String()});
      } else {
        // No date in the push: ask the server.
        final res = await ApiService().get('subscription', forceRefresh: true, requireAuth: true);
        if (res is Map) await user.setSubscription(Map<String, dynamic>.from(res));
      }
      AppLogger.i('Plus turned on from a push (until ${user.premiumUntil})', _tag);
    } catch (e) {
      AppLogger.w('Plus refresh from push failed: $e', _tag);
    }
  }

  /// Opens the screen a notification points to.
  static void _open(Map<String, dynamic> data) {
    AppLogger.i('Push tapped: $data', _tag);
    NotificationService.refreshUnread();
    handleData(data);

    // Someone beat your score -> that set's game, to take it back.
    if (data['type'] == 'leaderboard') {
      final setId = int.tryParse('${data['set_id'] ?? ''}');
      if (setId != null) {
        DeepLinkService.openSet(
          setId,
          play: data['mode'] == 'speed_round' ? 'speed' : 'match',
        );
      }
      return;
    }

    // Daily reminder -> the set it mentions (or just the app).
    if (data['type'] == 'reminder') {
      final setId = int.tryParse('${data['set_id'] ?? ''}');
      if (setId != null) DeepLinkService.openSet(setId);
      return;
    }

    // Achievement unlocked -> all achievements, with this badge's
    // sheet popped up.
    if (data['type'] == 'achievement') {
      final ctx = rootNavigatorKey.currentContext;
      final key = '${data['key'] ?? ''}';
      if (ctx != null) {
        AppRoutes.openAchievements(ctx, openKey: key.isEmpty ? null : key);
      }
      return;
    }

    final postId = int.tryParse('${data['post_id'] ?? ''}');
    if (postId == null) return;

    final ctx = rootNavigatorKey.currentContext;
    if (ctx != null) AppRoutes.openPostDetail(ctx, postId);
  }
}
