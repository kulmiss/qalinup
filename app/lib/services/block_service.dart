import 'package:flutter/widgets.dart';
import 'package:hive/hive.dart';

import '../Utils/app_logger.dart';
import '../Utils/constants.dart';
import '../Utils/shared_prefs_keys.dart';
import '../Utils/shared_prefs_manager.dart';
import '../models/user_summary.dart';
import 'api_service.dart';
import 'notification_service.dart';

/// Someone was just blocked or unblocked. Has no ==, so every one is new.
class BlockChange {
  final int userId;
  final bool blocked;

  const BlockChange(this.userId, {required this.blocked});
}

/// Blocking people. The server hides both people from each other; the app
/// only has to drop what is already on the screen (listen to [changed]).
class BlockService {
  BlockService._();

  static const _tag = 'BlockService';

  /// The last block or unblock.
  static final changed = ValueNotifier<BlockChange?>(null);

  /// The signed-in user: you can't block yourself.
  static bool isMe(int userId) =>
      SharedPrefsManager.getString(SharedPrefsKeys.userId) == '$userId';

  static Future<void> block(int userId) async {
    await ApiService().post('users/$userId/block', const {}, requireAuth: true);
    await _done(BlockChange(userId, blocked: true));
  }

  static Future<void> unblock(int userId) async {
    await ApiService().delete('users/$userId/block', requireAuth: true);
    await _done(BlockChange(userId, blocked: false));
  }

  /// People you blocked, newest first.
  static Future<List<UserSummary>> all() async {
    final res = await ApiService().get('blocks', requireAuth: true, forceRefresh: true);
    return [
      for (final u in res as List)
        UserSummary.fromJson(Map<String, dynamic>.from(u as Map)),
    ];
  }

  static Future<void> _done(BlockChange change) async {
    AppLogger.i('User ${change.userId} ${change.blocked ? "blocked" : "unblocked"}', _tag);
    await _forgetSavedLists();
    changed.value = change;
    NotificationService.refreshUnread(); // their likes don't count any more
  }

  /// Saved answers that list other people's things: without internet they
  /// would bring a blocked person back. Saved sets stay for offline study.
  static final _lists = RegExp(
    r'/api/v1/(home|feed|search|notifications|users/|posts/|study-sets/(recent|saved))',
  );

  static Future<void> _forgetSavedLists() async {
    try {
      final box = Hive.box<dynamic>(Constants.hiveApiCache);
      await box.deleteAll(box.keys.where((k) => _lists.hasMatch('$k')).toList());
    } catch (e) {
      AppLogger.w('Saved lists not cleared: $e', _tag);
    }
  }
}

/// A screen about one person, or something they made: it closes when that
/// person gets blocked, also when it is behind another screen.
mixin ClosesWhenBlocked<T extends StatefulWidget> on State<T> {
  /// Whose screen this is; null while loading.
  int? get authorId;

  @override
  void initState() {
    super.initState();
    BlockService.changed.addListener(_onBlockChange);
  }

  @override
  void dispose() {
    BlockService.changed.removeListener(_onBlockChange);
    super.dispose();
  }

  void _onBlockChange() {
    final change = BlockService.changed.value;
    if (!mounted || change == null || !change.blocked || change.userId != authorId) return;
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive || route.isFirst) return;
    if (route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).removeRoute(route);
    }
  }
}
