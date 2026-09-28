import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
// import 'package:sentry_flutter/sentry_flutter.dart';

import '../Utils/app_logger.dart';
import '../Utils/constants.dart';
import '../Utils/shared_prefs_keys.dart';
import '../Utils/utils.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class ApiService {
  static const String _tag = "ApiService";

  static bool _handlingUnauthorized = false;

  static bool _handlingMaintenance = false;

  static bool _handlingUpdateRequired = false;

  /// Last 503 payload from the server. AppInitializer reads this to render
  /// the maintenance screen without re-fetching while the API refuses traffic.
  static Map<String, dynamic>? maintenancePayload;

  /// Last 426 payload from the server. Same idea as maintenancePayload, but
  /// for a forced update -- the server's own verdict, using its own copy.
  static Map<String, dynamic>? updatePayload;

  static const Duration cacheTTL = Duration(minutes: 10);

  static const Duration requestTimeout = Duration(seconds: 20);

  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  ApiService._internal();

  Box get _cacheBox => Hive.box(Constants.hiveApiCache);

  final Map<String, Future<dynamic>> _inflightRequests = {};

  /// A connection that died mid-flight -- tunnel closed, server restarted,
  /// proxy dropped us. Distinct from "no network" (SocketException) and from
  /// "server too slow" (TimeoutException), but for the caller it means the
  /// same thing: no response arrived.
  static bool _isConnectionDrop(Object e) =>
      e is http.ClientException || e is HttpException;

  /// A wall the server is deliberately enforcing right now. Never satisfied
  /// from cache -- stale content behind an active wall defeats the wall.
  static bool _isServerWall(Object e) =>
      e is ApiException && (e.statusCode == 503 || e.statusCode == 426);

  // =========================
  // CORE GET METHOD
  // =========================
  Future<dynamic> get(
    String endpoint, {
    bool forceRefresh = false,
    bool requireAuth = false,
    Duration? timeout,
  }) async {
    final url = Uri.parse("${Constants.baseUrl}/api/v1/$endpoint");
    final cacheKey = url.toString();

    // 1. DEDUPLICATION: Return the existing future if a request is already in-flight
    if (_inflightRequests.containsKey(cacheKey)) {
      return await _inflightRequests[cacheKey]!;
    }

    // 2. CACHE HIT: Return cached data if available and not forced to refresh
    if (Constants.isCaching &&
        !forceRefresh &&
        _cacheBox.containsKey(cacheKey)) {
      try {
        final raw = _cacheBox.get(cacheKey);
        if (raw != null) {
          final cachedMap = Map<String, dynamic>.from(raw);
          final timestamp = DateTime.parse(cachedMap['timestamp']);
          final isExpired = DateTime.now().difference(timestamp) > cacheTTL;

          // If cache is valid, return immediately
          if (!isExpired) {
            AppLogger.i("Cache Hit: $endpoint", _tag);
            return jsonDecode(cachedMap['data']);
          }

          // If expired, trigger a background refresh without blocking the UI
          _executeFetch(
            url,
            cacheKey,
            endpoint,
            requireAuth: requireAuth,
            timeout: timeout ?? requestTimeout,
          ).catchError(
            (e) => AppLogger.w("Background refresh failed: $e", _tag),
          );

          // Return the stale data while the background fetch updates the cache
          return jsonDecode(cachedMap['data']);
        }
      } catch (e) {
        AppLogger.w("Cache read failed: $e", _tag);
        await _cacheBox.delete(cacheKey);
      }
    }

    // 3. EXECUTION: Start the fetch and track it in _inflightRequests
    final Future<dynamic> request = _executeFetch(
      url,
      cacheKey,
      endpoint,
      requireAuth: requireAuth,
      timeout: timeout ?? requestTimeout,
    );

    _inflightRequests[cacheKey] = request;

    try {
      // Wait for the actual data to resolve
      return await request;
    } finally {
      // Remove from map once completed (success or failure)
      _inflightRequests.remove(cacheKey);
    }
  }

  // =========================
  // CORE POST METHOD
  // =========================

  Future<dynamic> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool requireAuth = false,
    Duration? timeout,
  }) async {
    final String? token = await _storage.read(key: SharedPrefsKeys.authToken);
    final headers = await _getHeaders(token ?? "", requireAuth: requireAuth);

    final url = Uri.parse("${Constants.baseUrl}/api/v1/$endpoint");

    try {
      AppLogger.i("POST Request: $url", _tag);

      // =========================
      // SENTRY BREADCRUMB
      // =========================

      // await Sentry.addBreadcrumb(
      //   Breadcrumb(
      //     category: 'api',
      //     message: 'POST $endpoint',
      //     level: SentryLevel.info,
      //   ),
      // );

      final response = await http
          .post(url, headers: headers, body: jsonEncode(body))
          .timeout(timeout ?? const Duration(seconds: 20));

      return _processResponse(response);
    } on SocketException {
      throw ApiException("No internet connection.");
    } on TimeoutException {
      throw ApiException("Connection timed out.");
    } catch (e, stack) {
      // A dropped connection on a WRITE is ambiguous: the server may well
      // have processed the request before the socket died. Surface it as a
      // distinct message so callers don't blindly retry a non-idempotent
      // POST -- dedupe belongs server-side.
      if (_isConnectionDrop(e)) {
        AppLogger.w("Connection dropped during POST $endpoint: $e", _tag);
        throw ApiException("Connection lost. The request may not have saved.");
      }

      await _logError(e, stack, "POST $endpoint");

      rethrow;
    }
  }

  // =========================
  // MULTIPART POST (file uploads)
  // =========================

  /// Same headers, auth and error handling as [post], but sends
  /// multipart/form-data so files can be attached.
  Future<dynamic> postMultipart(
    String endpoint, {
    Map<String, String> fields = const {},
    Map<String, File> files = const {},
    bool requireAuth = false,
    Duration? timeout,
  }) async {
    final String? token = await _storage.read(key: SharedPrefsKeys.authToken);
    final headers = await _getHeaders(token ?? "", requireAuth: requireAuth)
      // MultipartRequest sets its own Content-Type with the boundary.
      ..remove("Content-Type");

    final url = Uri.parse("${Constants.baseUrl}/api/v1/$endpoint");

    try {
      AppLogger.i("MULTIPART POST Request: $url", _tag);

      final request = http.MultipartRequest('POST', url)
        ..headers.addAll(headers)
        ..fields.addAll(fields);

      for (final entry in files.entries) {
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, entry.value.path),
        );
      }

      // Uploads get a longer default timeout than JSON posts.
      final streamed = await request.send().timeout(
        timeout ?? const Duration(seconds: 60),
      );
      final response = await http.Response.fromStream(streamed);

      return _processResponse(response);
    } on SocketException {
      throw ApiException("No internet connection.");
    } on TimeoutException {
      throw ApiException("Upload timed out.");
    } catch (e, stack) {
      if (_isConnectionDrop(e)) {
        AppLogger.w("Connection dropped during MULTIPART $endpoint: $e", _tag);
        throw ApiException("Connection lost. The post may not have saved.");
      }

      await _logError(e, stack, "MULTIPART $endpoint");
      rethrow;
    }
  }

  Future<dynamic> delete(
    String endpoint, {
    bool requireAuth = false,
    Duration? timeout,
  }) async {
    final String? token = await _storage.read(key: SharedPrefsKeys.authToken);
    final headers = await _getHeaders(token ?? "", requireAuth: requireAuth);
    final url = Uri.parse("${Constants.baseUrl}/api/v1/$endpoint");

    try {
      AppLogger.i("DELETE Request: $url", _tag);
      final response = await http
          .delete(url, headers: headers)
          .timeout(timeout ?? requestTimeout);
      return _processResponse(response);
    } on SocketException {
      throw ApiException("No internet connection.");
    } on TimeoutException {
      throw ApiException("Connection timed out.");
    } catch (e, stack) {
      if (_isConnectionDrop(e)) {
        throw ApiException("Connection lost. The request may not have saved.");
      }
      await _logError(e, stack, "DELETE $endpoint");
      rethrow;
    }
  }

  Future<dynamic> put(
    String endpoint,
    Map<String, dynamic> body, {
    bool requireAuth = false,
    Duration? timeout,
  }) async {
    final String? token = await _storage.read(key: SharedPrefsKeys.authToken);
    final headers = await _getHeaders(token ?? "", requireAuth: requireAuth);
    final url = Uri.parse("${Constants.baseUrl}/api/v1/$endpoint");

    try {
      AppLogger.i("PUT Request: $url", _tag);
      final response = await http
          .put(url, headers: headers, body: jsonEncode(body))
          .timeout(timeout ?? requestTimeout);
      return _processResponse(response);
    } on SocketException {
      throw ApiException("No internet connection.");
    } on TimeoutException {
      throw ApiException("Connection timed out.");
    } catch (e, stack) {
      if (_isConnectionDrop(e)) {
        throw ApiException("Connection lost. The request may not have saved.");
      }
      await _logError(e, stack, "PUT $endpoint");
      rethrow;
    }
  }

  // =========================
  // AUTH & TRIAL
  // =========================

  Future<Map<String, dynamic>> checkTrialStatus() async {
    try {
      final data = await post("auth/trial", {}, requireAuth: true);

      return Map<String, dynamic>.from(data);
    } catch (e) {
      return {
        'is_trial_active': false,
        'days_remaining': 0,
        'is_first_time': false,
      };
    }
  }

  // =========================
  // PRIVATE HELPERS
  // =========================

  Future<Map<String, String>> _getHeaders(
    String token, {
    bool requireAuth = false,
  }) async {
    final Map<String, String> headers = {
      "X-APP-ID": Constants.appId,
      "X-API-KEY": Constants.key,
      "X-App-Version": await Utils.getAppVersion(),
      'ngrok-skip-browser-warning': 'true',
      "Content-Type": "application/json",
      "Accept": "application/json",
    };

    if (requireAuth && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }

    return headers;
  }

  /// Last-resort read of whatever is in Hive for this key. Returns a
  /// sentinel-free result: null means "nothing usable cached".
  dynamic _cachedOrNull(String cacheKey) {
    if (!Constants.isCaching || !_cacheBox.containsKey(cacheKey)) return null;
    try {
      return jsonDecode(_cacheBox.get(cacheKey)['data']);
    } catch (_) {
      return null;
    }
  }

  // =========================
  // EXECUTION & CACHING
  // =========================
  Future<dynamic> _executeFetch(
    Uri url,
    String cacheKey,
    String endpoint, {
    bool requireAuth = false,
    Duration timeout = requestTimeout,
  }) async {
    try {
      final String? token = await _storage.read(key: SharedPrefsKeys.authToken);
      final headers = await _getHeaders(token ?? "", requireAuth: requireAuth);

      final response = await http.get(url, headers: headers).timeout(timeout);

      // 1. Await resolution of the response so 'data' is the actual result (Map/List)
      final dynamic data = await _processResponse(response);

      // 2. Save to Cache ONLY if we have valid resolved data, encoded as a String
      if (Constants.isCaching) {
        await _cacheBox.put(cacheKey, {
          "data": jsonEncode(data),
          "timestamp": DateTime.now().toIso8601String(),
        });
      }

      return data;
    } on SocketException {
      // 3. Fallback to cache on network failure, decoding from String back to dynamic
      final cached = _cachedOrNull(cacheKey);
      if (cached != null) return cached;

      throw ApiException("No internet and no cached data.");
    } on TimeoutException {
      final cached = _cachedOrNull(cacheKey);
      if (cached != null) return cached;

      throw ApiException("Request timed out.");
    } catch (e, st) {
      // Maintenance and forced updates are deliberate, not failures to paper
      // over: do NOT fall back to cache here, or the user sits on stale
      // content behind a wall the server is actively enforcing.
      if (_isServerWall(e)) rethrow;

      // ADDED: a mid-response connection drop (ClientException /
      // HttpException) used to sail past both handlers above and rethrow,
      // so a flaky tunnel produced a null profile instead of the cached one.
      if (_isConnectionDrop(e)) {
        AppLogger.w("Connection dropped on GET $endpoint: $e", _tag);

        final cached = _cachedOrNull(cacheKey);
        if (cached != null) return cached;

        throw ApiException("Connection lost. Please try again.");
      }

      await _logError(e, st, "GET $endpoint");
      rethrow;
    }
  }

  // =========================
  // RESPONSE PROCESSING
  // =========================

  dynamic _processResponse(http.Response response) async {
    if (response.body.isEmpty) {
      throw ApiException(
        "Empty response from server",
        statusCode: response.statusCode,
      );
    }

    dynamic body;

    try {
      body = jsonDecode(response.body);
    } on FormatException {
      throw ApiException(
        "Invalid server response",
        statusCode: response.statusCode,
      );
    }

    // =========================
    // MAINTENANCE (503)
    // =========================

    if (response.statusCode == 503) {
      final map = body is Map
          ? Map<String, dynamic>.from(body)
          : <String, dynamic>{};

      final message =
          map['message']?.toString() ??
          "The system is under maintenance. Please try again later.";

      // Stored before the guard so every caller -- not just the first --
      // leaves the payload available to whoever renders the wall.
      maintenancePayload = {
        'title': map['title']?.toString() ?? 'Scheduled Maintenance',
        'message': message,
        'until': map['until']?.toString(),
      };

      // Parallel requests all 503 at once. Only the first one tears down the
      // stack; the rest just throw so they don't stack navigations.
      if (_handlingMaintenance) {
        throw ApiException(message, statusCode: 503);
      }
      _handlingMaintenance = true;

      try {
        // Drop deduplicated futures so nothing resolves into a screen that
        // is being removed.
        _inflightRequests.clear();

        // ADDED LOGGER
        AppLogger.w(
          "Navigating to AppInitializer: System under maintenance (503)",
          _tag,
        );

        // Constants.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        //   AppRoutes.appInitializer,
        //       (route) => false,
        // );
      } catch (e) {
        AppLogger.e("Maintenance handling failed: $e", tag: _tag);
      }

      throw ApiException(message, statusCode: 503);
    }

    // =========================
    // UPDATE REQUIRED (426)
    // =========================

    if (response.statusCode == 426) {
      final map = body is Map
          ? Map<String, dynamic>.from(body)
          : <String, dynamic>{};

      final message =
          map['message']?.toString() ??
          "Please update to the latest version to continue.";

      updatePayload = {
        'title': map['title']?.toString() ?? 'Update Required',
        'message': message,
        'minimum_version': map['minimum_version']?.toString(),
        'force_update': map['force_update'] == true,
      };

      if (_handlingUpdateRequired) {
        throw ApiException(message, statusCode: 426);
      }
      _handlingUpdateRequired = true;

      try {
        _inflightRequests.clear();

        // ADDED LOGGER
        AppLogger.w(
          "Navigating to AppInitializer: Force update required (426)",
          _tag,
        );

        // Constants.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        //   AppRoutes.appInitializer,
        //       (route) => false,
        // );
      } catch (e) {
        AppLogger.e("Update-required handling failed: $e", tag: _tag);
      }

      throw ApiException(message, statusCode: 426);
    }

    if (response.statusCode == 401) {
      // No token means there is no session to expire -- this is an ordinary
      // unauthenticated call (login screen, app initializer), not a timeout.
      // performLogout() deletes the token, so every 401 after the first one
      // lands here and stays quiet.
      final existingToken = await _storage.read(key: SharedPrefsKeys.authToken);

      if (existingToken == null || existingToken.isEmpty) {
        AppLogger.w(
          "401 with no stored token -- skipping session dialog.",
          _tag,
        );
        throw ApiException(
          "Unauthorized. Please login again.",
          statusCode: 401,
        );
      }

      // Parallel requests can all 401 at once. Only the first one runs the
      // logout + dialog; the rest just throw so they don't stack modals.
      if (_handlingUnauthorized) {
        throw ApiException(
          "Unauthorized. Please login again.",
          statusCode: 401,
        );
      }
      _handlingUnauthorized = true;

      try {
        // 1. Clear session data immediately so the app is "logged out"
        // await Utils.performLogout();

        // Drop any deduplicated futures so nothing resolves with stale
        // rejections after the session ends.
        _inflightRequests.clear();

        final context = Constants.navigatorKey.currentContext;

        if (context != null && context.mounted) {
          // 2. Show dialog on the current screen
          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (dialogContext) =>
                Utils.buildSessionExpiredDialog(dialogContext),
          );
        }

        // 3. Only navigate AFTER the user acknowledges the dialog

        // ADDED LOGGER
        AppLogger.w(
          "Navigating to AppInitializer: Session expired / Unauthorized (401)",
          _tag,
        );

        // Constants.navigatorKey.currentState?.pushNamedAndRemoveUntil(
        //   AppRoutes.appInitializer,
        //       (route) => false,
        // );
      } catch (e) {
        AppLogger.e("Session-expired handling failed: $e", tag: _tag);
      }

      // Deliberately no finally-reset here. The flag stays set through the
      // whole logout -> dialog -> login window; it clears on the first 2xx.
      throw ApiException("Unauthorized. Please login again.", statusCode: 401);
    }
    // =========================
    // SUCCESS
    // =========================

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // A 2xx means we have a working session again, so the next genuine
      // expiry is allowed to raise the dialog.
      _handlingUnauthorized = false;

      // ...and the API is serving again, so the next wall may navigate.
      _handlingMaintenance = false;
      maintenancePayload = null;

      _handlingUpdateRequired = false;
      updatePayload = null;

      return body is Map && body.containsKey('data') ? body['data'] : body;
    }

    // =========================
    // API ERROR
    // =========================

    throw ApiException(
      body is Map && body.containsKey('message')
          ? body['message']
          : "Error ${response.statusCode}",
      statusCode: response.statusCode,
    );
  }

  // =========================
  // ERROR REPORTING
  // =========================

  Future<void> _logError(dynamic error, StackTrace stack, String reason) async {
    // =========================
    // FILTER EXPECTED ERRORS
    // =========================
    //
    // ADDED: connection drops. A closed tunnel or a restarted server is an
    // environment problem, not a code defect -- reporting every one buries
    // real crashes in Sentry noise.

    final bool isExpected =
        error is SocketException ||
        error is TimeoutException ||
        _isConnectionDrop(error) ||
        _isServerWall(error) ||
        (error is ApiException &&
            error.statusCode != null &&
            error.statusCode! < 500);

    if (isExpected) {
      AppLogger.w("Handled API Error [$reason]: $error", _tag);

      return;
    }

    AppLogger.e("Unexpected API Error [$reason]: $error");

    try {
      // =========================
      // SENTRY
      // =========================

      // await Sentry.captureException(
      //   error,
      //   stackTrace: stack,
      //   withScope: (scope) {
      //     scope.setTag("service", "api");
      //
      //     scope.setTag("reason", reason);
      //
      //     scope.level = SentryLevel.error;
      //
      //     final Map<String, dynamic> apiContext = {
      //       "base_url": Constants.baseUrl,
      //       "reason": reason,
      //     };
      //
      //     if (error is ApiException) {
      //       apiContext["status_code"] = error.statusCode;
      //       apiContext["message"] = error.message;
      //     }
      //
      //     // FIXED: the context map was built and then discarded -- the
      //     // status code and message never reached Sentry.
      //     scope.setContexts("api", apiContext);
      //   },
      // );

      // =========================
      // CRASHLYTICS
      // =========================

      await FirebaseCrashlytics.instance.recordError(
        error,
        stack,
        reason: reason,
        fatal: false,
      );
    } catch (e) {
      AppLogger.e("Failed to report error to monitoring services: $e");
    }
  }

  // =========================
  // MODEL MAPPING
  // =========================

  Future<List<T>> fetchList<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    bool forceRefresh = false,
    bool requireAuth = false,
  }) async {
    try {
      final data = await get(
        endpoint,
        requireAuth: requireAuth,
        forceRefresh: forceRefresh,
      );

      return (data is List) ? data.map((e) => fromJson(e)).toList() : [];
    } catch (e) {
      AppLogger.e("fetchList failed [$endpoint]: $e");

      return [];
    }
  }

  Future<T?> fetchSingle<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    bool forceRefresh = false,
    bool requireAuth = false,
  }) async {
    try {
      final data = await get(
        endpoint,
        requireAuth: requireAuth,
        forceRefresh: forceRefresh,
      );

      if (data is Map<String, dynamic>) {
        return fromJson(data);
      }

      if (data is List && data.isNotEmpty) {
        return fromJson(data[0]);
      }

      return null;
    } catch (e) {
      AppLogger.e("fetchSingle failed [$endpoint]: $e");

      return null;
    }
  }

  Future<List<Map<String, dynamic>>> fetchPlans() async {
    try {
      final data = await get('payment/plans', requireAuth: true);
      if (data is List) {
        return data.map((e) => Map<String, dynamic>.from(e)).toList();
      }
      return [];
    } catch (e) {
      AppLogger.e("fetchPlans failed: $e");
      return [];
    }
  }
}
