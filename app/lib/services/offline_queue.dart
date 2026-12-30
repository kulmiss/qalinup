import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../Utils/app_logger.dart';
import '../Utils/shared_prefs_keys.dart';
import '../Utils/shared_prefs_manager.dart';
import 'api_service.dart';
import 'study_events.dart';

/// What [OfflineQueue.add] takes.
typedef StudyItem = (String type, Map<String, dynamic> body);

/// Study results wait here until the server has them, so nothing studied
/// without internet is lost.
///
/// Every result is written to the phone first, then sent in order. With
/// internet that takes a moment; without it, it stays and is sent later:
/// when home opens (app start, login), when the app comes back to the
/// front, and after any API call that works.
///
/// Safe to send twice: sessions carry a client_id, and the server ignores
/// answers it already has for that time.
class OfflineQueue {
  OfflineQueue._();

  static const _tag = 'OfflineQueue';

  /// Above this the oldest results are dropped.
  static const maxItems = 500;

  /// After this many server errors an item is given up, so one broken
  /// item can't block everything behind it.
  static const maxServerErrors = 20;

  /// After a failed try, automatic tries wait this long.
  static const retryGap = Duration(seconds: 30);

  static const progress = 'progress';
  static const session = 'session';

  /// Results still waiting after the last try (for the hint on home).
  static final pending = ValueNotifier<int>(0);

  static List<Map<String, dynamic>>? _items;

  /// Added a moment ago and never tried: sent as "now".
  static final _fresh = <String>{};
  static final _sent = <String>{};
  static Future<void>? _running;
  static DateTime? _failedAt;

  static List<Map<String, dynamic>> get _list => _items ??= _read();

  static bool get isEmpty => _list.isEmpty;

  /// The app went to the background in the middle of a round. Android may
  /// close it there, and the round is only saved when its screen closes: so
  /// it's kept on the phone, and joins the queue at the next app start.
  static Future<void> keepRound(List<StudyItem> items) {
    _list; // read first: this round is not a leftover of an earlier start
    if (items.isEmpty) return dropRound();
    return SharedPrefsManager.saveString(
      SharedPrefsKeys.openRound,
      jsonEncode([for (final (type, body) in items) _item(type, body)]),
    );
  }

  /// The round's screen closed, so it was saved the normal way.
  static Future<void> dropRound() async {
    await SharedPrefsManager.remove(SharedPrefsKeys.openRound);
  }

  /// Saves [body] on the phone and tries to send it. True if it was sent
  /// right away, false if it waits (or the server refused it).
  static Future<bool> add(String type, Map<String, dynamic> body) async {
    final item = _item(type, body);
    final id = item['client_id'] as String;
    _list.add(item);
    if (_list.length > maxItems) {
      AppLogger.w('Queue full: ${_list.length - maxItems} oldest dropped', _tag);
      _list.removeRange(0, _list.length - maxItems);
    }
    _fresh.add(id);
    final saved = _write();
    await flush();
    await saved;
    return _sent.remove(id);
  }

  static Map<String, dynamic> _item(String type, Map<String, dynamic> body) => {
    'type': type,
    'client_id': newId(),
    'created_at': DateTime.now().toUtc().toIso8601String(),
    'user': SharedPrefsManager.getString(SharedPrefsKeys.userId),
    'body': body,
  };

  /// Sends everything that waits, oldest first. Only one sender runs at a
  /// time: a second call just waits for the first.
  static Future<void> flush() {
    if (_list.isEmpty) {
      _showPending();
      return Future.value();
    }
    return _running ??= _run();
  }

  /// After an API call that worked: we're online, so try (not too often).
  static void flushAfterSuccess() {
    if (_running != null || _list.isEmpty) return;
    final failed = _failedAt;
    if (failed != null && DateTime.now().difference(failed).abs() < retryGap) {
      return;
    }
    flush();
  }

  /// Logout: the results belong to that account.
  static Future<void> clear() async {
    _list.clear();
    _fresh.clear();
    _sent.clear();
    _failedAt = null;
    _showPending();
    await dropRound();
    await _write();
  }

  static Future<void> _run() async {
    // Lets `_running` be set before anything below can finish.
    await Future<void>.value();
    var sent = 0;
    try {
      while (_list.isNotEmpty) {
        final item = _list.first;
        if (!await _maySend(item)) break;
        if (!_list.contains(item)) continue; // dropped or logged out meanwhile

        final id = '${item['client_id']}';
        try {
          await _send(item);
          _sent.add(id);
          sent++;
          _failedAt = null;
          AppLogger.i('Sent a waiting ${item['type']}', _tag);
        } catch (e) {
          if (!_isRefused(e, item)) {
            AppLogger.w('Not sent, kept for later: $e', _tag);
            _failedAt = DateTime.now();
            break;
          }
          AppLogger.w('Dropped a ${item['type']}: $e', _tag);
        } finally {
          _fresh.remove(id);
        }
        _list.remove(item);
        await _write();
      }
    } catch (e) {
      AppLogger.w('Sending waiting results failed: $e', _tag);
    } finally {
      _running = null;
      _showPending();
      if (sent > 0) StudyEvents.notifySaved();
    }
  }

  /// Signed in, as the person who studied this? (After the session
  /// expired, results wait for the same person to log in again.)
  static Future<bool> _maySend(Map<String, dynamic> item) async {
    final token = await const FlutterSecureStorage().read(
      key: SharedPrefsKeys.authToken,
    );
    if (token == null || token.isEmpty) return false;

    final owner = '${item['user'] ?? ''}';
    final me = SharedPrefsManager.getString(SharedPrefsKeys.userId);
    if (owner.isEmpty || owner == me) return true;
    if (me.isEmpty) return false; // profile not loaded yet

    AppLogger.w('Dropped a result of another account', _tag);
    _list.remove(item);
    await _write();
    return true;
  }

  static Future<void> _send(Map<String, dynamic> item) async {
    final at = DateTime.tryParse('${item['created_at']}') ?? DateTime.now();
    final body = Map<String, dynamic>.from(item['body'] as Map);
    final isSession = item['type'] == session;
    if (isSession) body['client_id'] = item['client_id'];

    // Just studied: the server uses its own clock, like it always did.
    final justNow =
        _fresh.contains(item['client_id']) &&
        DateTime.now().difference(at).inSeconds.abs() < 60;
    if (!justNow) {
      final skew = await _clockSkew();
      body[isSession ? 'studied_at' : 'answered_at'] = at
          .add(skew)
          .toUtc()
          .toIso8601String();
    }

    await ApiService().post(
      isSession ? 'study-sessions' : 'flashcards/progress',
      body,
      requireAuth: true,
    );
  }

  /// How far the phone's clock is off, so a wrong clock doesn't make the
  /// server refuse the study time. Learned from any answer of the server.
  static Future<Duration> _clockSkew() async {
    if (ApiService.clockSkew == null) {
      await ApiService().get(
        'notifications/unread-count',
        requireAuth: true,
        forceRefresh: true,
      );
    }
    final skew = ApiService.clockSkew;
    if (skew == null) throw ApiException('No internet connection.');
    // Small differences are normal (and the header has no milliseconds).
    return skew.abs() < const Duration(minutes: 2) ? Duration.zero : skew;
  }

  /// True when sending again can't help: the server said no (4xx), or it
  /// failed on this item again and again.
  static bool _isRefused(Object e, Map<String, dynamic> item) {
    final code = e is ApiException ? e.statusCode : null;
    if (code == null) return false; // no internet, timeout, dropped
    // Log in again, update the app, too many calls, maintenance: later.
    if (const [401, 408, 426, 429, 503].contains(code)) return false;
    // Our server always answers in JSON. Without it this is a page of
    // something in between: a Wi-Fi login page (same as no internet) or a
    // blocked request (tried again, but not forever).
    final ours = (e as ApiException).body != null;
    if (!ours && code < 400) return false;
    if (ours && code >= 400 && code < 500) return true;

    final errors = (int.tryParse('${item['errors'] ?? 0}') ?? 0) + 1;
    item['errors'] = errors;
    _write();
    return errors >= maxServerErrors;
  }

  /// Cards answered on this phone that the server doesn't know about yet:
  /// {cardId: knewIt}, latest answer wins.
  static Map<int, bool> waitingAnswers() {
    final me = SharedPrefsManager.getString(SharedPrefsKeys.userId);
    return {
      for (final item in _list)
        if (item['type'] == progress && '${item['user'] ?? ''}' == me)
          for (final r in ((item['body'] as Map)['results'] as List? ?? []))
            if (r is Map && int.tryParse('${r['id']}') != null)
              int.parse('${r['id']}'): r['known'] == true,
    };
  }

  /// A round is one "progress" and one "session" (a review: one session
  /// per set), so counting both would double the number.
  static void _showPending() {
    final sessions = _list.where((i) => i['type'] == session).length;
    pending.value = max(sessions, _list.length - sessions);
  }

  static List<Map<String, dynamic>> _read() {
    final waiting = _readKey(SharedPrefsKeys.offlineQueue);
    final round = _readKey(SharedPrefsKeys.openRound);
    if (round.isNotEmpty) {
      AppLogger.i('A round the phone closed halfway is saved', _tag);
      waiting.addAll(round);
      SharedPrefsManager.saveString(SharedPrefsKeys.offlineQueue, jsonEncode(waiting))
          .then((_) => dropRound());
    }
    return waiting;
  }

  static List<Map<String, dynamic>> _readKey(String key) {
    try {
      final raw = SharedPrefsManager.getString(key);
      if (raw.isEmpty) return [];
      return (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .where((e) => e['body'] is Map && e['client_id'] is String)
          .toList();
    } catch (e) {
      AppLogger.w('Waiting results unreadable, starting empty: $e', _tag);
      return [];
    }
  }

  static Future<void> _write() => SharedPrefsManager.saveString(
    SharedPrefsKeys.offlineQueue,
    jsonEncode(_list),
  );

  /// Random uuid (v4).
  static String newId() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final hex = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  /// Forgets what's in memory, like closing the app (tests).
  @visibleForTesting
  static void restartForTest() {
    _items = null;
    _fresh.clear();
    _sent.clear();
    _running = null;
    _failedAt = null;
    pending.value = 0;
  }
}
