import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:play_install_referrer/play_install_referrer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Utils/app_errors.dart';
import '../Utils/app_logger.dart';
import '../Utils/app_routes.dart';
import '../Utils/app_toast.dart';
import '../Utils/constants.dart';
import '../Utils/nav.dart';
import '../l10n/l10n.dart';
import '../models/study_set.dart';
import '../providers/user_provider.dart';
import '../widgets/plus_buttons.dart';
import 'api_service.dart';
import 'config_service.dart';

/// Opens shared links inside the app:
///   https://ilays.kulmiss.com/p/{code}             -> post
///   https://ilays.kulmiss.com/u/{id}               -> user profile
///   https://ilays.kulmiss.com/s/{code}             -> flashcard set
///   https://ilays.kulmiss.com/s/{code}?play=match  -> Match challenge
///   ({code} = the item's share code; old links with the numeric id
///   still open public items.)
///   https://ilays.kulmiss.com/c/{code}             -> join a class
///   https://ilays.kulmiss.com/open                 -> just opens the app (emails)
///   https://ilays.kulmiss.com/open/plus            -> Plus (emails)
///
/// Links wait until HomeScreen is up (splash/login done), then open on
/// top of it — so the initializer's route replace can't wipe them out.
class DeepLinkService {
  static const _tag = 'DeepLink';

  static final _links = AppLinks();
  static StreamSubscription<Uri>? _sub;

  static bool _ready = false;
  static Uri? _pending;

  /// Call once in main(), after runApp.
  static void init() {
    _sub ??= _links.uriLinkStream.listen(
      _onLink,
      onError: (e) => AppLogger.e('Link stream error: $e', tag: _tag),
    );
    _checkInstallReferrer();
  }

  static const _referrerKey = 'install_referrer_checked';

  /// First launch after installing from a shared link: the Play Store
  /// passes what was shared ("s/12?play=match") as the install referrer,
  /// so we open it just like the link itself. Runs once per install.
  static Future<void> _checkInstallReferrer() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_referrerKey) ?? false) return;
      await prefs.setBool(_referrerKey, true);

      final details = await PlayInstallReferrer.installReferrer;

      // Only a fresh install: someone updating an old install shouldn't
      // be sent to a link they shared weeks ago.
      final installedAt = DateTime.fromMillisecondsSinceEpoch(
        details.installBeginTimestampSeconds * 1000,
      );
      if (DateTime.now().difference(installedAt).inHours > 24) return;
      final raw = Uri.decodeComponent(details.installReferrer ?? '').trim();

      // Normal installs say "utm_source=google-play&utm_medium=organic".
      if (!RegExp(r'^/?([spc]/[A-Za-z0-9]{1,16}|u/\d+)(\?.*)?$').hasMatch(raw)) {
        AppLogger.i('Install referrer: none ($raw)', _tag);
        return;
      }

      final path = raw.startsWith('/') ? raw : '/$raw';
      final uri = Uri.parse('${Constants.baseUrl}$path');
      AppLogger.i('Install referrer link: $uri', _tag);
      _onLink(uri); // waits for Home (and login) like any link
    } catch (e) {
      // Not installed from Play, emulator, etc.
      AppLogger.w('Install referrer failed: $e', _tag);
    }
  }

  /// Call from HomeScreen once it's shown: opens a link that arrived
  /// during startup/login.
  static void markReady() {
    _ready = true;
    final uri = _pending;
    _pending = null;
    if (uri != null) _open(uri);
  }

  /// Home screens alive right now (a new Home can open before the old
  /// one is gone, e.g. AppRoutes.goHome).
  static int _homes = 0;

  /// Call from HomeScreen.initState.
  static void homeOpened() => _homes++;

  /// Call from HomeScreen.dispose. When the last Home is gone (logout,
  /// session expired), links wait for the next login again.
  static void homeClosed() {
    if (_homes > 0) _homes--;
    if (_homes == 0) _ready = false;
  }

  @visibleForTesting
  static Uri? get pendingLink => _pending;

  @visibleForTesting
  static void resetForTest() {
    _ready = false;
    _pending = null;
    _homes = 0;
  }

  /// Opens one of our own links (/s/12, /p/5, /u/3) inside the app,
  /// e.g. from a sponsored card. Returns false if it isn't ours.
  static bool openInApp(Uri uri) {
    final ours = Uri.tryParse(Constants.baseUrl)?.host;
    if (ours == null || uri.host != ours || _segments(uri).length != 2) {
      return false;
    }
    _onLink(uri);
    return true;
  }

  /// Path parts without empty ones, so "/s/12/" and "//s/12" work too.
  static List<String> _segments(Uri uri) =>
      uri.pathSegments.where((s) => s.isNotEmpty).toList();

  static void _onLink(Uri uri) {
    AppLogger.i('Link received: $uri (ready: $_ready)', _tag);
    if (_ready) {
      _open(uri);
    } else {
      _pending = uri; // opened by markReady()
    }
  }

  static void _open(Uri uri) {
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) {
      // No screen to open it on yet: try again once Home is up.
      _ready = false;
      _pending = uri;
      return;
    }

    final seg = _segments(uri);

    // Email buttons. The app is already on Home, so /open needs nothing more.
    if (seg.isNotEmpty && seg[0] == 'open') {
      final target = seg.length > 1 ? seg[1] : '';
      AppLogger.i('Opened from email (${target.isEmpty ? 'home' : target})', _tag);
      if (target == 'plus') {
        ctx.read<UserProvider>().isPremium
            ? PlusMembershipSheet.show(ctx)
            : AppRoutes.openPremium(ctx);
      }
      return;
    }

    // Sets and posts: a share code (or an old numeric id). Users: an id.
    final key = seg.length == 2 && RegExp(r'^[A-Za-z0-9]{1,16}$').hasMatch(seg[1])
        ? seg[1]
        : null;
    final id = key == null ? null : int.tryParse(key);

    if (key != null) {
      switch (seg[0]) {
        case 'p': // post (ignored while posts are turned off)
          if (!ConfigService.postsEnabled) return;
          AppLogger.i('Opening post $key from link', _tag);
          AppRoutes.openPostDetail(ctx, key);
          return;

        case 'u': // user profile
          if (id == null) break;
          AppLogger.i('Opening profile $id from link', _tag);
          AppRoutes.openUserProfile(ctx, userId: id);
          return;

        case 's': // flashcard set (?play=match / ?play=speed opens the game)
          if (!ConfigService.setsEnabled) return; // sets turned off
          openSet(key, play: uri.queryParameters['play']);
          return;

        case 'c': // class: asks before joining
          AppLogger.i('Opening class code from link', _tag);
          AppRoutes.openClasses(ctx, joinCode: key);
          return;
      }
    }

    AppLogger.w('Unhandled link: $uri', _tag);
  }

  /// Opens a set page, then the game in [play] ('match' or 'speed')
  /// on top of it. Used by links, challenges and leaderboard pushes.
  /// The set page needs a full StudySet, so load it first.
  /// [key]: the set id, or the share code from a link.
  static Future<void> openSet(Object key, {String? play}) async {
    AppLogger.i('Opening set $key (play: ${play ?? "-"})', _tag);
    try {
      final res = await ApiService().get(
        'study-sets/$key',
        requireAuth: true,
        forceRefresh: true,
      );
      final data = Map<String, dynamic>.from(res);
      final set = StudySet.fromJson(data);
      final ctx = rootNavigatorKey.currentContext;
      if (ctx == null || !ctx.mounted) return;

      // Set page first, so "back" from the game lands on the set.
      AppRoutes.openStudySet(ctx, set);

      final mode = switch (play) {
        'match' => 'match',
        'speed' || 'speed_round' => 'speed_round',
        _ => null,
      };
      if (mode == null || set.flashcards.length < 2) return;

      // Free users who already played it here: it's locked, so the set
      // page (with its 🔒 → Plus) is where they land instead.
      final played = (data['modes_played'] as List? ?? []).contains(mode);
      final premium = ctx.read<UserProvider>().isPremium;
      if (played && !premium) {
        AppLogger.i('$mode locked on set ${set.id} (already played)', _tag);
        return;
      }

      AppLogger.i('Starting $mode challenge on set ${set.id}', _tag);
      if (mode == 'match') {
        AppRoutes.openMatch(
          ctx,
          setId: set.id,
          title: set.title,
          cards: set.flashcards,
          shareKey: set.shareKey,
        );
      } else {
        AppRoutes.openSpeedRound(
          ctx,
          setId: set.id,
          title: set.title,
          cards: set.flashcards,
          shareKey: set.shareKey,
        );
      }
    } catch (e) {
      AppLogger.e('Set $key from link failed: $e', tag: _tag);
      final ctx = rootNavigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        AppToast.error(
          ctx,
          tr("Couldn't open set"),
          // Only the server knows that; no internet says nothing about the set.
          description: e is ApiException && e.statusCode == 404
              ? tr('It may be private or deleted')
              : AppErrors.friendly(e),
        );
      }
    }
  }
}