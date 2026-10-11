import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../Utils/app_logger.dart';
import '../Utils/nav.dart';

/// AdMob setup and ad unit ids. Ads are only for free users:
/// Ilays Plus members never see (or load) any ad.
///
/// Real ids come from .env (ADMOB_BANNER_ID, ADMOB_NATIVE_ID,
/// ADMOB_APP_OPEN_ID). Debug builds always use Google's test ids, so
/// testing never counts as invalid clicks on your account.
class AdService {
  static const _tag = 'Ads';

  // Google's official Android test ids.
  static const _testBanner = 'ca-app-pub-3940256099942544/9214589741';
  static const _testNative = 'ca-app-pub-3940256099942544/2247696110';
  static const _testAppOpen = 'ca-app-pub-3940256099942544/9257395921';

  static bool _ready = false;
  static Future<void>? _initFuture;

  /// Started once in main() (not awaited, so it never slows app start).
  /// Ads `await AdService.init()` before loading -- same future every time.
  static Future<void> init() => _initFuture ??= _init();

  static Future<void> _init() async {
    try {
      await MobileAds.instance.initialize();
      _ready = true;
      AppLogger.i('AdMob initialized (test ids: $kDebugMode)', _tag);
    } catch (e) {
      AppLogger.e('AdMob init failed: $e', tag: _tag);
    }
  }

  static bool get ready => _ready;

  /// False for Ilays Plus members (and before the SDK is ready).
  static bool get adsEnabled {
    if (!_ready) return false;
    final ctx = rootNavigatorKey.currentContext;
    if (ctx == null) return true;
    return !ctx.read<UserProvider>().isPremium;
  }

  static String get bannerId => _id('ADMOB_BANNER_ID', _testBanner);
  static String get nativeId => _id('ADMOB_NATIVE_ID', _testNative);
  static String get appOpenId => _id('ADMOB_APP_OPEN_ID', _testAppOpen);

  static String _id(String key, String test) {
    if (kDebugMode) return test;
    final v = dotenv.maybeGet(key)?.trim() ?? '';
    return v.isEmpty ? test : v;
  }
}
