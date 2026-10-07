import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../Utils/nav.dart';
import '../screens/social/post_detail_screen.dart';

/// Opens shared links (https://ilays.kulmiss.com/p/{id}) inside the app.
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
  }

  /// Call from HomeScreen once it's shown: opens a link that arrived
  /// during startup/login.
  static void markReady() {
    _ready = true;
    final uri = _pending;
    _pending = null;
    if (uri != null) _open(uri);
  }

  static void _onLink(Uri uri) {
    AppLogger.i('Link received: $uri (ready: $_ready)', _tag);
    if (_ready) {
      _open(uri);
    } else {
      _pending = uri; // opened by markReady()
    }
  }

  static void _open(Uri uri) {
    final nav = rootNavigatorKey.currentState;
    if (nav == null) return;

    // /p/{id} -> post
    final seg = uri.pathSegments;
    if (seg.length == 2 && seg[0] == 'p') {
      final id = int.tryParse(seg[1]);
      if (id != null) {
        AppLogger.i('Opening post $id from link', _tag);
        nav.push(
          MaterialPageRoute(builder: (_) => PostDetailScreen(postId: id)),
        );
        return;
      }
    }

    AppLogger.w('Unhandled link: $uri', _tag);
  }
}
