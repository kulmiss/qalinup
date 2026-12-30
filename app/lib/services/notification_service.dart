import 'package:flutter/foundation.dart';

import '../Utils/app_logger.dart';
import '../models/app_notification.dart';
import 'api_service.dart';

/// Notifications API + the unread badge count shared across the app.
class NotificationService {
  static const _tag = 'NotificationService';

  /// Listen to this for the bell badge.
  static final unread = ValueNotifier<int>(0);

  static Future<void> refreshUnread() async {
    try {
      final res = await ApiService().get(
        'notifications/unread-count',
        requireAuth: true,
        forceRefresh: true,
      );
      final n = (Map<String, dynamic>.from(res)['count'] as num?)?.toInt() ?? 0;
      if (n != unread.value) {
        AppLogger.i('Unread notifications: $n', _tag);
        unread.value = n;
      }
    } catch (e) {
      AppLogger.w('Unread count failed: $e', _tag);
    }
  }

  /// One page of notifications: newest first (or [oldestFirst]),
  /// optionally only the unread ones.
  static Future<({List<AppNotification> items, bool more})> page(
    int page, {
    bool oldestFirst = false,
    bool unreadOnly = false,
  }) async {
    final params = [
      'page=$page',
      if (oldestFirst) 'sort=oldest',
      if (unreadOnly) 'unread=1',
    ];
    final res = await ApiService().get(
      'notifications?${params.join('&')}',
      requireAuth: true,
      forceRefresh: true,
    );
    final data = Map<String, dynamic>.from(res);
    final items = (data['items'] as List? ?? [])
        .map((e) => AppNotification.fromJson(Map<String, dynamic>.from(e)))
        .toList();
    return (items: items, more: data['has_more'] == true);
  }

  /// False when it couldn't be saved.
  static Future<bool> markAllRead() async {
    try {
      await ApiService().post('notifications/read', {}, requireAuth: true);
      unread.value = 0;
      AppLogger.i('All notifications marked read', _tag);
      return true;
    } catch (e) {
      AppLogger.w('Mark read failed: $e', _tag);
      return false;
    }
  }
}