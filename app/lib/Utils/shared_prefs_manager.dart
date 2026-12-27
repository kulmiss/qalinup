import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'shared_prefs_keys.dart';
import 'app_logger.dart';

class SharedPrefsManager {
  static const String _tag = "PREFS";

  static SharedPreferences? _prefs;

  // Initialize the SharedPreferences instance
  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // =============================================================
  // GENERIC SETTERS
  // =============================================================

  static Future<bool> saveString(String key, String value) async =>
      await _prefs?.setString(key, value) ?? false;

  static Future<bool> saveInt(String key, int value) async =>
      await _prefs?.setInt(key, value) ?? false;

  static Future<bool> saveBool(String key, bool value) async =>
      await _prefs?.setBool(key, value) ?? false;

  static Future<bool> saveDouble(String key, double value) async =>
      await _prefs?.setDouble(key, value) ?? false;

  // =============================================================
  // GENERIC GETTERS
  // =============================================================
  //
  // Every typed getter below casts internally, so a value stored under the
  // WRONG type throws rather than returning the default:
  //
  //     type 'String' is not a subtype of type 'int?' in type cast
  //
  // And because most call sites read prefs inside an async method, the throw
  // escapes as an UNCAUGHT ZONE ERROR -- it kills the frame, not just the
  // read. This happened for real: `region_id` held a region NAME while three
  // screens read it with getInt().
  //
  // A type mismatch is always a bug, but it is a bug that has already shipped
  // to devices, and the value stays until something removes it. So each getter
  // is guarded: recover the value if it converts cleanly, otherwise drop the
  // key so the next launch reads clean, and log loudly either way.
  //
  // The remove() is fire-and-forget on purpose -- these getters are sync, and
  // the return value is what the caller is waiting on.

  static String getString(String key, {String defaultValue = ""}) {
    try {
      return _prefs?.getString(key) ?? defaultValue;
    } catch (e) {
      return _recover<String>(
        key,
            (raw) => raw is String ? raw : raw?.toString(),
        defaultValue,
        e,
      );
    }
  }

  static int getInt(String key, {int defaultValue = 0}) {
    try {
      return _prefs?.getInt(key) ?? defaultValue;
    } catch (e) {
      return _recover<int>(
        key,
            (raw) => switch (raw) {
          int v => v,
          double v => v.toInt(),
          String v => int.tryParse(v.trim()),
          bool v => v ? 1 : 0,
          _ => null,
        },
        defaultValue,
        e,
      );
    }
  }

  static bool getBool(String key, {bool defaultValue = false}) {
    try {
      return _prefs?.getBool(key) ?? defaultValue;
    } catch (e) {
      return _recover<bool>(
        key,
            (raw) => switch (raw) {
          bool v => v,
        // 1/0 and "true"/"false" both appear in the wild -- PHP booleans
        // arrive as ints, and some config rows ship them as strings.
          int v => v != 0,
          String v => switch (v.trim().toLowerCase()) {
            'true' || '1' => true,
            'false' || '0' => false,
            _ => null,
          },
          _ => null,
        },
        defaultValue,
        e,
      );
    }
  }

  static double getDouble(String key, {double defaultValue = 0.0}) {
    try {
      return _prefs?.getDouble(key) ?? defaultValue;
    } catch (e) {
      return _recover<double>(
        key,
            (raw) => switch (raw) {
          double v => v,
          int v => v.toDouble(),
          String v => double.tryParse(v.trim()),
          _ => null,
        },
        defaultValue,
        e,
      );
    }
  }

  /// Shared tail of the four guarded getters: read the raw value, try to
  /// convert it, and clear the key when it can't be salvaged.
  ///
  /// `_prefs.get` returns Object? without casting, so it is safe on a key of
  /// any type -- that is what makes recovery possible at all.
  static T _recover<T>(
      String key,
      T? Function(Object? raw) convert,
      T defaultValue,
      Object error,
      ) {
    Object? raw;

    try {
      raw = _prefs?.get(key);
    } catch (_) {
      raw = null;
    }

    final T? converted = convert(raw);

    if (converted != null) {
      AppLogger.w(
        'Type mismatch under "$key": stored ${raw.runtimeType}, wanted $T '
            '— recovered as $converted',
        _tag,
      );
      return converted;
    }

    AppLogger.e(
      'Type mismatch under "$key": stored ${raw.runtimeType} ($raw), '
          'wanted $T and could not convert — clearing the key',
      tag: _tag,
      error: error,
    );

    remove(key);
    return defaultValue;
  }

  // =============================================================
  // SPECIFIC CONVENIENCE METHODS (Using the Generic logic)
  // =============================================================

  static bool get isPremium => getBool(SharedPrefsKeys.isPremium);

  static bool get isTrial => getBool(SharedPrefsKeys.isTrial);

  static Future<bool> getPremium() async {
    await init();
    return getBool(SharedPrefsKeys.isPremium);
  }

  static Future<void> setPremium(bool value) async =>
      await saveBool(SharedPrefsKeys.isPremium, value);

  static Future<void> setIsTrial(bool value) async =>
      await saveBool(SharedPrefsKeys.isTrial, value);

  static String get themeMode =>
      getString(SharedPrefsKeys.themeMode, defaultValue: 'system');

  static Future<void> setThemeMode(String mode) async =>
      await saveString(SharedPrefsKeys.themeMode, mode);

  // =============================================================
  // UTILITY METHODS
  // =============================================================

  static bool contains(String key) => _prefs?.containsKey(key) ?? false;

  static Future<bool> remove(String key) async =>
      await _prefs?.remove(key) ?? false;

  static Future<bool> clearAll() async => await _prefs?.clear() ?? false;

  static Future<void> saveAppConfig(Map<String, dynamic> data) async {
    await saveString(SharedPrefsKeys.cachedConfig, jsonEncode(data));
  }

  static int getDaysRemaining() =>
      getDouble(SharedPrefsKeys.daysRemaining).toInt();
}