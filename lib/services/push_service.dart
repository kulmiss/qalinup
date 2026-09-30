import 'dart:convert';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../Utils/app_logger.dart';
import '../Utils/app_routes.dart';
import '../Utils/nav.dart';
import '../screens/post_detail_screen.dart';
import 'api_service.dart';
import 'notification_service.dart';

/// Called by Firebase when a message arrives while the app is closed.
/// The system tray already shows `notification` messages, so nothing to do.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {}

/// Firebase push: permission, device token, showing messages while the app
/// is open, and opening the right screen when one is tapped.
class PushService {
  static const _tag = 'PushService';

  static final _fm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();

  /// Must match the channel id the server sends (android.channel_id).
  static const _channel = AndroidNotificationChannel(
    'ilays_default',
    'Activity',
    description: 'Likes and other activity on your posts',
    importance: Importance.high,
  );

  static bool _started = false;
  static String? _token;

  /// Call once the user is logged in (the token is saved to their account).
  static Future<void> init() async {
    if (_started) return;
    _started = true;

    try {
      final perm = await _fm.requestPermission();
      AppLogger.i('Push permission: ${perm.authorizationStatus.name}', _tag);

      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        ),
        // Tapped a notification we showed while the app was open.
        onDidReceiveNotificationResponse: (r) {
          final data = r.payload == null
              ? <String, dynamic>{}
              : Map<String, dynamic>.from(jsonDecode(r.payload!));
          _open(data);
        },
      );
      await _local
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(_channel);

      // Token -> server, now and whenever Firebase rotates it.
      final token = await _fm.getToken();
      if (token != null) await _register(token);
      _fm.onTokenRefresh.listen(_register);

      // App open: Android doesn't show it by itself, so we do.
      FirebaseMessaging.onMessage.listen((m) {
        AppLogger.i('Push while open: ${m.data}', _tag);
        NotificationService.refreshUnread();
        final n = m.notification;
        if (n == null) return;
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
    } catch (e) {
      AppLogger.e('Push init failed: $e', tag: _tag);
    }
  }

  static Future<void> _register(String token) async {
    _token = token;
    try {
      await ApiService().post(
        'devices',
        {'token': token, 'platform': Platform.isIOS ? 'ios' : 'android'},
        requireAuth: true,
      );
      AppLogger.i('Push token registered', _tag);
    } catch (e) {
      AppLogger.w('Push token register failed: $e', _tag);
    }
  }

  /// Call on logout so this phone stops getting the old account's pushes.
  static Future<void> unregister() async {
    final token = _token ?? await _fm.getToken();
    if (token == null) return;
    try {
      await ApiService().post('devices/remove', {'token': token}, requireAuth: true);
      AppLogger.i('Push token removed', _tag);
    } catch (e) {
      AppLogger.w('Push token remove failed: $e', _tag);
    } finally {
      _started = false;
    }
  }

  /// Opens the screen a notification points to.
  static void _open(Map<String, dynamic> data) {
    AppLogger.i('Push tapped: $data', _tag);
    NotificationService.refreshUnread();

    // Achievement unlocked -> your Profile (where badges live).
    if (data['type'] == 'achievement') {
      rootNavigatorKey.currentState?.pushNamed(AppRoutes.profile);
      return;
    }

    final postId = int.tryParse('${data['post_id'] ?? ''}');
    if (postId == null) return;

    rootNavigatorKey.currentState?.push(
      MaterialPageRoute(builder: (_) => PostDetailScreen(postId: postId)),
    );
  }
}