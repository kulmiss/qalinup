import 'dart:io';
import 'dart:math';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../Utils/app_logger.dart';
import '../Utils/constants.dart';
import '../Utils/shared_prefs_keys.dart';
import '../Utils/shared_prefs_manager.dart';
import 'api_service.dart';

/// Sends this phone's details to the server once per app launch.
///
/// Top-level fields (model, OS, app version, timezone...) go into their
/// own columns for fast queries. Everything else goes into `meta`, a JSON
/// column with ~50 entries grouped by topic.
///
/// Only technical data about the phone and the app: nothing personal
/// (no device name, contacts, location or hardware serial numbers).
///
/// Usage (after the user is logged in and user/me has loaded):
///
///     DeviceInfoService.sync(); // no await, runs in the background
class DeviceInfoService {
  DeviceInfoService._();

  static const _tag = 'DeviceInfo';

  /// Only one successful send per launch.
  static bool _sent = false;

  /// Prevents two sends running at the same time.
  static bool _sending = false;

  // =====================================================================
  // Public
  // =====================================================================

  /// Fire-and-forget: never blocks or breaks app start.
  static Future<void> sync() async {
    if (_sent || _sending) return;
    _sending = true;

    try {
      final data = await collect();
      await ApiService().post('devices/info', data, requireAuth: true);
      _sent = true;
      AppLogger.i(
        'Device info sent: ${data['manufacturer']} ${data['model']}, '
        'app ${data['app_version']} (${data['build_number']}), '
        '${_count(data['meta'])} meta entries',
        _tag,
      );
    } catch (e) {
      // Not sent: the next launch (or login) tries again.
      AppLogger.w('Device info failed: $e', _tag);
    } finally {
      _sending = false;
    }
  }

  /// Call on logout so the next account sends its own check-in.
  static void reset() => _sent = false;

  @visibleForTesting
  static bool get sentThisLaunch => _sent;

  @visibleForTesting
  static set sentThisLaunch(bool v) => _sent = v;

  /// Everything we send. Public so it can be shown in a debug screen.
  static Future<Map<String, dynamic>> collect() async {
    final pkg = await PackageInfo.fromPlatform();
    final now = DateTime.now();
    final hw = await _hardware();

    return {
      'device_uid': await _deviceUid(),
      'platform': Platform.isIOS ? 'ios' : 'android',
      'app_version': pkg.version,
      'build_number': pkg.buildNumber,
      'locale': PlatformDispatcher.instance.locale.toLanguageTag(),
      'timezone': now.timeZoneName,
      'utc_offset': now.timeZoneOffset.inMinutes,
      'screen': _screenSize(),
      'manufacturer': hw.manufacturer,
      'model': hw.model,
      'os_version': hw.osVersion,
      'sdk_int': hw.sdkInt,
      'is_physical': hw.isPhysical,
      'meta': await _meta(pkg, hw),
    };
  }

  // =====================================================================
  // Meta (~50 entries)
  // =====================================================================

  static Future<Map<String, dynamic>> _meta(
    PackageInfo pkg,
    _Hardware hw,
  ) async {
    final dispatcher = PlatformDispatcher.instance;
    final view = dispatcher.views.isEmpty ? null : dispatcher.views.first;
    final a11y = dispatcher.accessibilityFeatures;

    return _clean({
      // ---- Phone (Android/iOS details) ----
      'device': hw.details,

      // ---- Display ----
      'display': {
        'physical_width': view?.physicalSize.width.round(),
        'physical_height': view?.physicalSize.height.round(),
        'pixel_ratio': view?.devicePixelRatio,
        'refresh_rate': view?.display.refreshRate,
        'safe_top': view?.padding.top.round(),
        'safe_bottom': view?.padding.bottom.round(),
        'brightness': dispatcher.platformBrightness.name, // light / dark
        'text_scale': dispatcher.textScaleFactor,
      },

      // ---- Accessibility ----
      'accessibility': {
        'bold_text': a11y.boldText,
        'high_contrast': a11y.highContrast,
        'reduce_motion': a11y.reduceMotion,
        'disable_animations': a11y.disableAnimations,
        'invert_colors': a11y.invertColors,
        'screen_reader': a11y.accessibleNavigation,
      },

      // ---- Language & time ----
      'region': {
        'locales': dispatcher.locales
            .take(5)
            .map((l) => l.toLanguageTag())
            .toList(),
        'system_locale': Platform.localeName,
        'uses_24h': dispatcher.alwaysUse24HourFormat,
        'local_time': DateTime.now().toIso8601String(),
      },

      // ---- App ----
      'app': {
        'package': pkg.packageName,
        'name': pkg.appName,
        'installer': pkg.installerStore, // com.android.vending = Play Store
        'build_mode': kReleaseMode
            ? 'release'
            : (kProfileMode ? 'profile' : 'debug'),
        'theme': SharedPrefsManager.themeMode,
        'push_enabled_in_app': SharedPrefsManager.getBool(
          SharedPrefsKeys.notificationsEnabled,
          defaultValue: true,
        ),
        'push_permission': await _pushPermission(),
        'cache_entries': _cacheEntries(),
      },

      // ---- Runtime ----
      'runtime': {
        'cpu_cores': Platform.numberOfProcessors,
        'os_full': Platform.operatingSystemVersion,
        'dart': Platform.version.split(' ').first,
        'memory_mb': (ProcessInfo.currentRss / 1048576).round(),
        'memory_peak_mb': (ProcessInfo.maxRss / 1048576).round(),
      },
    });
  }

  static Future<String?> _pushPermission() async {
    try {
      final s = await FirebaseMessaging.instance.getNotificationSettings();
      return s.authorizationStatus.name; // authorized / denied / ...
    } catch (_) {
      return null;
    }
  }

  static int? _cacheEntries() {
    try {
      return Hive.box(Constants.hiveApiCache).length;
    } catch (_) {
      return null;
    }
  }

  // =====================================================================
  // Hardware
  // =====================================================================

  static Future<_Hardware> _hardware() async {
    final info = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        final a = await info.androidInfo;
        final raw = a.data;
        final v = raw['version'] is Map ? raw['version'] as Map : const {};

        return _Hardware(
          manufacturer: a.manufacturer,
          model: a.model,
          osVersion: a.version.release,
          sdkInt: a.version.sdkInt,
          isPhysical: a.isPhysicalDevice,
          details: {
            'brand': raw['brand'],
            'device': raw['device'],
            'product': raw['product'],
            'board': raw['board'],
            'hardware': raw['hardware'],
            'bootloader': raw['bootloader'],
            'build_id': raw['id'],
            'build_display': raw['display'],
            'build_type': raw['type'],
            'build_tags': raw['tags'],
            'fingerprint': raw['fingerprint'],
            'abis': raw['supportedAbis'],
            'abis_64': raw['supported64BitAbis'],
            'low_ram': raw['isLowRamDevice'],
            'security_patch': v['securityPatch'],
            'os_incremental': v['incremental'],
            'os_codename': v['codename'],
            'os_base': v['baseOS'],
            'preview_sdk': v['previewSdkInt'],
          },
        );
      }

      if (Platform.isIOS) {
        final i = await info.iosInfo;
        return _Hardware(
          manufacturer: 'Apple',
          model: i.utsname.machine,
          osVersion: i.systemVersion,
          isPhysical: i.isPhysicalDevice,
          details: {
            'system_name': i.systemName,
            'model_family': i.model,
            'localized_model': i.localizedModel,
            'kernel': i.utsname.release,
            'kernel_version': i.utsname.version,
          },
        );
      }
    } catch (e) {
      AppLogger.w('Hardware info failed: $e', _tag);
    }

    return const _Hardware();
  }

  // =====================================================================
  // Helpers
  // =====================================================================

  /// Random id created once per install. Device-scoped: survives logout,
  /// so the server can tell one phone from another.
  static Future<String> _deviceUid() async {
    await SharedPrefsManager.init();

    final saved = SharedPrefsManager.getString(SharedPrefsKeys.deviceUid);
    if (saved.isNotEmpty) return saved;

    final r = Random.secure();
    final id = List.generate(
      16,
      (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();

    await SharedPrefsManager.saveString(SharedPrefsKeys.deviceUid, id);
    return id;
  }

  /// Logical screen size, e.g. "393x851".
  static String? _screenSize() {
    final views = PlatformDispatcher.instance.views;
    if (views.isEmpty) return null;

    final view = views.first;
    final size = view.physicalSize / view.devicePixelRatio;
    return '${size.width.round()}x${size.height.round()}';
  }

  /// Drops nulls and empty groups so the JSON stays small.
  static Map<String, dynamic> _clean(Map<String, dynamic> map) {
    final out = <String, dynamic>{};
    map.forEach((k, v) {
      if (v == null) return;
      if (v is Map) {
        final inner = _clean(Map<String, dynamic>.from(v));
        if (inner.isNotEmpty) out[k] = inner;
        return;
      }
      if (v is double) {
        out[k] = double.parse(v.toStringAsFixed(2));
        return;
      }
      out[k] = v;
    });
    return out;
  }

  /// Number of leaf entries, for the log line.
  static int _count(dynamic v) {
    if (v is Map) return v.values.fold(0, (sum, e) => sum + _count(e));
    return 1;
  }
}

/// Phone details from device_info_plus.
class _Hardware {
  final String? manufacturer;
  final String? model;
  final String? osVersion;
  final int? sdkInt;
  final bool? isPhysical;
  final Map<String, dynamic> details;

  const _Hardware({
    this.manufacturer,
    this.model,
    this.osVersion,
    this.sdkInt,
    this.isPhysical,
    this.details = const {},
  });
}
