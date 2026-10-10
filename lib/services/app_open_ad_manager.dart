import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import '../Utils/app_logger.dart';
import 'ad_service.dart';

/// App open ad for free users: shown when they come back to the app
/// after being away a while, and once on start if one is ready.
///
/// Rules so it never gets annoying:
/// - only after 30s+ in the background (not after a share sheet or
///   picking a photo),
/// - at most once every 4 minutes,
/// - an ad older than 4 hours is thrown away (AdMob's limit).
class AppOpenAdManager {
  AppOpenAdManager._();

  static const _tag = 'AppOpenAd';
  static const _minAway = Duration(seconds: 30);
  static const _minGap = Duration(minutes: 4);
  static const _maxAge = Duration(hours: 4);

  static AppOpenAd? _ad;
  static DateTime? _loadedAt;
  static DateTime? _lastShown;
  static DateTime? _wentAway;
  static bool _showing = false;
  static bool _loading = false;
  static AppLifecycleListener? _listener;

  /// Call once after AdService.init().
  static void init() {
    _listener ??= AppLifecycleListener(
      onHide: () => _wentAway = DateTime.now(),
      onShow: _onBack,
    );
    // Load once AdMob has finished starting up.
    AdService.init().then((_) => load());
  }

  static bool get _fresh =>
      _ad != null &&
      _loadedAt != null &&
      DateTime.now().difference(_loadedAt!) < _maxAge;

  static void load() {
    if (_loading || _fresh || !AdService.adsEnabled) return;
    _loading = true;
    AppOpenAd.load(
      adUnitId: AdService.appOpenId,
      request: const AdRequest(),
      adLoadCallback: AppOpenAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _ad?.dispose();
          _ad = ad;
          _loadedAt = DateTime.now();
          AppLogger.i('App open ad loaded', _tag);
        },
        onAdFailedToLoad: (e) {
          _loading = false;
          AppLogger.w('App open ad failed to load: ${e.message}', _tag);
        },
      ),
    );
  }

  /// Back from the background.
  static void _onBack() {
    final away = _wentAway;
    _wentAway = null;
    if (away == null || DateTime.now().difference(away) < _minAway) return;
    showIfReady();
  }

  /// Shows the ad if one is loaded and the rules allow it.
  /// Also called once from HomeScreen on start.
  static void showIfReady() {
    if (_showing || !AdService.adsEnabled) return;
    if (_lastShown != null && DateTime.now().difference(_lastShown!) < _minGap) {
      return;
    }
    if (!_fresh) {
      _ad?.dispose();
      _ad = null;
      load();
      return;
    }

    final ad = _ad!;
    _ad = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdShowedFullScreenContent: (_) {
        _showing = true;
        _lastShown = DateTime.now();
        AppLogger.i('App open ad shown', _tag);
      },
      onAdDismissedFullScreenContent: (ad) {
        _showing = false;
        ad.dispose();
        load(); // ready for next time
      },
      onAdFailedToShowFullScreenContent: (ad, e) {
        _showing = false;
        AppLogger.w('App open ad failed to show: ${e.message}', _tag);
        ad.dispose();
        load();
      },
    );
    ad.show();
  }
}
