import 'dart:convert';

import '../Utils/constants.dart';
import '../Utils/shared_prefs_keys.dart';
import '../Utils/shared_prefs_manager.dart';
import '../Utils/app_logger.dart';
import '../Utils/utils.dart';
import '../models/app_config.dart';
import 'api_service.dart';

class ConfigService {
  static const String _tag = 'CONFIG_SERVICE';

  // =========================================================
  // INTERNAL STATE
  // =========================================================

  static Map<String, String?> _configMap = {};

  static Future<void>? _initFuture;
  static bool _initialized = false;

  // =========================================================
  // PUBLIC INIT (CALL THIS ONCE IN main())
  // =========================================================

  static Future<void> init() {
    return _initFuture ??= _initialize();
  }

  static Future<void> _initialize() async {
    AppLogger.i("ConfigService initializing...", _tag);

    loadFromCache();

    // Have a cached copy: start with it and refresh in the background,
    // so a slow network never holds up app start.
    if (_configMap.isNotEmpty) {
      _initialized = true;
      fetchConfigList();
      AppLogger.i("ConfigService ready (cache, refreshing)", _tag);
      return;
    }

    // First launch (no cache yet): wait, but not forever.
    try {
      await fetchConfigList().timeout(const Duration(seconds: 6));
      _initialized = true;

      AppLogger.i("ConfigService ready", _tag);
    } catch (e) {
      AppLogger.e("Config init failed: $e", tag: _tag);
    }
  }

  // =========================================================
  // CACHE LOADING
  // =========================================================

  static void loadFromCache() {
    final String cachedData = SharedPrefsManager.getString(
      SharedPrefsKeys.cachedConfig,
    );

    if (cachedData.isEmpty) {
      AppLogger.w("No cached config found", _tag);
      return;
    }

    try {
      final List<dynamic> decoded = jsonDecode(cachedData);

      final List<AppConfig> configs = decoded
          .map((item) => AppConfig.fromJson(item))
          .toList();

      _updateInternalMap(configs);

      AppLogger.i("Loaded ${configs.length} configs from cache", _tag);
    } catch (e) {
      AppLogger.e("Cache load failed: $e", tag: _tag);
    }
  }

  // =========================================================
  // REMOTE FETCH
  // =========================================================

  static Future<List<AppConfig>> fetchConfigList() async {
    AppLogger.i("Fetching config list...", _tag);

    try {
      final response = await ApiService().get("config", forceRefresh: true);

      final Map<String, dynamic> dataMap =
          (response is Map && response.containsKey('data'))
          ? response['data']
          : (response is Map ? response : {});

      final List<AppConfig> configs = dataMap.entries.map((entry) {
        return AppConfig(key: entry.key, value: entry.value?.toString());
      }).toList();

      await SharedPrefsManager.saveString(
        SharedPrefsKeys.cachedConfig,
        jsonEncode(configs.map((c) => c.toJson()).toList()),
      );

      _updateInternalMap(configs);

      AppLogger.i("Fetched ${configs.length} configs from API", _tag);

      return configs;
    } catch (e) {
      AppLogger.e("Fetch failed, using cache: $e", tag: _tag);

      loadFromCache();
      return [];
    }
  }

  // =========================================================
  // INTERNAL MAP UPDATE
  // =========================================================

  static void _updateInternalMap(List<AppConfig> configs) {
    _configMap = {for (final item in configs) item.key: item.value};
    final String hex = _configMap['primary_color'] ?? '#3B82F6';
    final String pvpFee = _configMap['pvp_entry_fee'] ?? '0';
    bool showAds = ConfigService.getBool('show_ads');
    Constants.pvpFee = pvpFee;
    Constants.pvpPracticeReward = _configMap['pvp_bot_practice_reward'] ?? '0';
    Constants.appAccent = Utils.parseColor(hex);
    Constants.showAd = showAds;

    // App name from the server's configs table ("app_name"); the .env
    // APP_NAME stays as the fallback until configs have loaded.
    final appName = _configMap['app_name']?.trim() ?? '';
    if (appName.isNotEmpty) Constants.appNameStill = appName;
  }

  // =========================================================
  // GETTERS
  // =========================================================

  /// Returns an unmodifiable copy of all loaded configs.
  static Map<String, String?> get all => Map.unmodifiable(_configMap);

  /// Returns the list of all config keys.
  static List<String> get keys => _configMap.keys.toList();

  static String? getValue(String key, {String? defaultValue}) {
    return _configMap[key] ?? defaultValue;
  }

  static bool getBool(String key) {
    final value = getValue(key);
    return value == '1' || value?.toLowerCase() == 'true';
  }

  /// Posts on/off, from the `posts_enabled` row in Laravel configs.
  /// Missing row = on, so nothing changes until you add it.
  static bool get postsEnabled =>
      getValue('posts_enabled') == null || getBool('posts_enabled');

  /// Flashcard sets on/off, from the `sets_enabled` row. Missing row = on.
  static bool get setsEnabled =>
      getValue('sets_enabled') == null || getBool('sets_enabled');

  /// Feed `type` for what's turned on (null = posts and sets).
  static String? get feedType {
    if (postsEnabled && setsEnabled) return null;
    return postsEnabled ? 'posts' : 'sets';
  }

  static int getInt(String key, {int defaultValue = 0}) {
    final value = getValue(key);
    return int.tryParse(value ?? '') ?? defaultValue;
  }

  static double getDouble(String key, {double defaultValue = 0}) {
    final value = getValue(key);
    return double.tryParse(value ?? '') ?? defaultValue;
  }

  // =========================================================
  // STATE CHECK
  // =========================================================

  static bool get isReady => _initialized && _configMap.isNotEmpty;

  static bool has(String key) {
    final value = _configMap[key];
    return value != null && value.isNotEmpty;
  }

  static Map<String, String> getGroup(String key) {
    final raw = getValue(key);
    if (raw == null || raw.isEmpty) return const {};

    final trimmed = raw.trim();
    if (!trimmed.startsWith('{')) return const {};

    Map<String, String> decode(String source) {
      final decoded = jsonDecode(source);
      if (decoded is! Map) throw const FormatException('not an object');
      return {for (final e in decoded.entries) '${e.key}': '${e.value}'};
    }

    try {
      return decode(trimmed);
    } catch (_) {
      try {
        final repaired = trimmed.replaceAllMapped(
          RegExp(r'"\s*[\r\n]+\s*"'),
          (m) => '",\n"',
        );
        final result = decode(repaired);
        AppLogger.w(
          "Config row '$key' is malformed JSON (missing comma). Parsed after "
          "repair, but FIX THE ROW -- the repair is a guess, not a contract.",
          _tag,
        );
        return result;
      } catch (e) {
        AppLogger.e("Config row '$key' is not valid JSON: $raw", tag: _tag);
        return const {};
      }
    }
  }

  static List<dynamic> getList(String key) {
    final raw = getValue(key);
    if (raw == null || raw.isEmpty) return const [];

    final trimmed = raw.trim();
    if (!trimmed.startsWith('[')) return const [];

    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! List) {
        AppLogger.e(
          "Config row '$key' decoded to ${decoded.runtimeType}, expected a list",
          tag: _tag,
        );
        return const [];
      }
      return decoded;
    } catch (e) {
      AppLogger.e(
        "Config row '$key' is not a valid JSON array: $raw",
        tag: _tag,
      );
      return const [];
    }
  }

  static List<int> getIntList(String key) {
    return getList(key)
        .map((e) => e is num ? e.toInt() : int.tryParse('$e'))
        .whereType<int>()
        .toList();
  }

  static List<Map<String, dynamic>> getMapList(String key) {
    return getList(key)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static String? getFrom(String group, String field, {String? defaultValue}) {
    final value = getGroup(group)[field];
    if (value != null && value.isNotEmpty) return value;
    return getValue(field, defaultValue: defaultValue);
  }

  static bool getBoolFrom(String group, String field) {
    final value = getFrom(group, field);
    return value == '1' || value?.toLowerCase() == 'true';
  }
}
