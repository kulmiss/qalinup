import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import '../Utils/app_logger.dart';
import '../Utils/app_routes.dart';
import '../Utils/constants.dart';
import '../Utils/image_compressor.dart';
import '../Utils/nav.dart';
import '../Utils/shared_prefs_keys.dart';
import '../Utils/utils.dart';
import '../dialogs/maintenance_dialog.dart';
import '../dialogs/session_expired_dialog.dart';
import '../dialogs/update_required_dialog.dart';
import '../l10n/l10n.dart';
// import 'package:sentry_flutter/sentry_flutter.dart';

import '../providers/user_provider.dart';
import 'offline_queue.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  /// The server's whole answer, for errors that carry more than a message.
  final Map<String, dynamic>? body;

  ApiException(this.message, {this.statusCode, this.body});

  @override
  String toString() => message;
}

/// A file upload that tells how far it is.
class _UploadRequest extends http.MultipartRequest {
  final void Function(double sent)? onProgress;

  _UploadRequest(super.method, super.url, this.onProgress);

  @override
  http.ByteStream finalize() {
    final stream = super.finalize();
    final report = onProgress;
    final total = contentLength;
    if (report == null || total <= 0) return stream;

    var sent = 0;
    return http.ByteStream(
      stream.map((chunk) {
        sent += chunk.length;
        report((sent / total).clamp(0.0, 1.0));
        return chunk;
      }),
    );
  }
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

  /// Server time minus phone time, from the last answer. Null until the
  /// server has answered once.
  static Duration? clockSkew;

  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  ApiService._internal();

  Box get _cacheBox => Hive.box(Constants.hiveApiCache);

  final Map<String, Future<dynamic>> _inflightRequests = {};

  /// Goes up with every [forget].
  int _forgotten = 0;

  /// Drops the saved answers that match [urls], and doesn't save the answers
  /// that are still on their way: they were asked for before this.
  Future<void> forget(RegExp urls) async {
    _forgotten++;
    _inflightRequests.clear();
    await _cacheBox.deleteAll(
      _cacheBox.keys.where((k) => urls.hasMatch('$k')).toList(),
    );
  }

  /// A connection that died mid-flight -- tunnel closed, server restarted,
  /// proxy dropped us. Distinct from "no network" (SocketException) and from
  /// "server too slow" (TimeoutException), but for the caller it means the
  /// same thing: no response arrived.
  static bool _isConnectionDrop(Object e) =>
      e is http.ClientException ||
      e is HttpException ||
      e is TlsException; // cut off (or a Wi-Fi login page) while connecting

  /// A wall the server is deliberately enforcing right now. Never satisfied
  /// from cache -- stale content behind an active wall defeats the wall.
  static bool _isServerWall(Object e) =>
      e is ApiException && (e.statusCode == 503 || e.statusCode == 426);

  /// A whole list, newest answer. The server sends 20 at a time (50 at most):
  /// a full first page means there can be more.
  Future<List<dynamic>> getAll(String endpoint) async {
    final first =
        await get(endpoint, requireAuth: true, forceRefresh: true) as List;
    if (first.length < 20) return first;

    final byId = <dynamic, dynamic>{}; // a new item moves the pages: no doubles
    for (var page = 1; ; page++) {
      final List items;
      try {
        items = await get(
          '$endpoint?per_page=50&page=$page',
          requireAuth: true,
          forceRefresh: true,
        ) as List;
      } on ApiException catch (e) {
        // No internet, and this page was never saved: show what there is.
        if (e.statusCode != null) rethrow;
        return byId.isEmpty ? first : byId.values.toList();
      }
      final before = byId.length;
      for (final item in items) {
        byId.putIfAbsent((item as Map)['id'], () => item);
      }
      if (items.length < 50 || byId.length == before) break;
    }
    return byId.values.toList();
  }

  // =========================
  // CORE GET METHOD
  // =========================
  Future<dynamic> get(
    String endpoint, {
    bool forceRefresh = false,
    bool requireAuth = false,
    Duration? timeout,

    /// Save the answer under this name instead of [endpoint]. For URLs that
    /// change every day (home?today=…), so the last one still opens offline.
    String? cacheAs,

    /// False: only the server's own answer will do, like whether a payment
    /// went through. Without internet this throws.
    bool useSaved = true,
  }) async {
    final url = Uri.parse("${Constants.baseUrl}/api/v1/$endpoint");
    final cacheKey = "${Constants.baseUrl}/api/v1/${cacheAs ?? endpoint}";

    if (!useSaved) {
      return _executeFetch(
        url,
        cacheKey,
        endpoint,
        requireAuth: requireAuth,
        timeout: timeout ?? requestTimeout,
        useSaved: false,
      );
    }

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
      // Remove from map once completed (success or failure), unless a
      // newer request took the place meanwhile.
      if (identical(_inflightRequests[cacheKey], request)) {
        _inflightRequests.remove(cacheKey);
      }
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

    /// How much of the upload is sent, 0 to 1.
    void Function(double sent)? onProgress,

    /// Shown when the connection breaks halfway.
    String droppedMessage = "Connection lost. The post may not have saved.",
  }) async {
    final String? token = await _storage.read(key: SharedPrefsKeys.authToken);
    final headers = await _getHeaders(token ?? "", requireAuth: requireAuth)
      // MultipartRequest sets its own Content-Type with the boundary.
      ..remove("Content-Type");

    final url = Uri.parse("${Constants.baseUrl}/api/v1/$endpoint");

    try {
      AppLogger.i("MULTIPART POST Request: $url", _tag);

      final request = _UploadRequest('POST', url, onProgress)
        ..headers.addAll(headers)
        ..fields.addAll(fields);

      for (final entry in files.entries) {
        // Photos are shrunk first so uploads are fast and light.
        final file = await ImageCompressor.compress(entry.value);
        request.files.add(
          await http.MultipartFile.fromPath(entry.key, file.path),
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
        throw ApiException(droppedMessage);
      }

      await _logError(e, stack, "MULTIPART $endpoint");
      rethrow;
    }
  }

  /// Deletes something for good. "Not found" is fine: an earlier try arrived
  /// but its answer got lost, or it was deleted on another phone.
  Future<void> deleteForGood(String endpoint) => orGone(delete(endpoint, requireAuth: true));

  /// Waits for [request]; it's also done when the server says it's not there.
  static Future<void> orGone(Future<dynamic> request) async {
    try {
      await request;
    } on ApiException catch (e) {
      // With a body: from our server, not a broken address on the way.
      if (e.statusCode != 404 || e.body == null) rethrow;
      AppLogger.i('Already gone', _tag);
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
  // PRIVATE HELPERS
  // =========================

  Future<Map<String, String>> _getHeaders(
    String token, {
    bool requireAuth = false,
  }) async {
    final Map<String, String> headers = {
      "X-API-KEY": Constants.key,
      "X-App-Version": await Utils.getAppVersion(),
      "X-App-Version-Name": await Utils.getAppVersionName(),
      // App language ('en' / 'so'): the server sends pushes in it.
      "X-App-Locale": AppLang.code,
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
    bool useSaved = true,
  }) async {
    dynamic saved() => useSaved ? _cachedOrNull(cacheKey) : null;
    final forgotten = _forgotten;
    try {
      final String? token = await _storage.read(key: SharedPrefsKeys.authToken);
      final headers = await _getHeaders(token ?? "", requireAuth: requireAuth);

      final response = await http.get(url, headers: headers).timeout(timeout);

      // 1. Await resolution of the response so 'data' is the actual result (Map/List)
      final dynamic data = await _processResponse(response);

      // 2. Save to Cache ONLY if we have valid resolved data, encoded as a
      // String, and nobody logged out meanwhile: the next account on this
      // phone must not see this one's data.
      final sameLogin =
          await _storage.read(key: SharedPrefsKeys.authToken) == token;
      if (Constants.isCaching && sameLogin && forgotten == _forgotten) {
        await _cacheBox.put(cacheKey, {
          "data": jsonEncode(data),
          "timestamp": DateTime.now().toIso8601String(),
        });
      }

      return data;
    } on SocketException {
      // 3. Fallback to cache on network failure, decoding from String back to dynamic
      final cached = saved();
      if (cached != null) return cached;

      throw ApiException("No internet and no cached data.");
    } on TimeoutException {
      final cached = saved();
      if (cached != null) return cached;

      throw ApiException("Request timed out.");
    } catch (e, st) {
      // Maintenance and forced updates are deliberate, not failures to paper
      // over: do NOT fall back to cache here, or the user sits on stale
      // content behind a wall the server is actively enforcing.
      if (_isServerWall(e)) rethrow;

      // A mid-response connection drop (ClientException / HttpException)
      // falls back to cache like the handlers above.
      if (_isConnectionDrop(e)) {
        AppLogger.w("Connection dropped on GET $endpoint: $e", _tag);

        final cached = saved();
        if (cached != null) return cached;

        throw ApiException("Connection lost. Please try again.");
      }

      await _logError(e, st, "GET $endpoint");
      rethrow;
    }
  }

  // =========================
  // SESSION EXPIRED (401)
  // =========================

  /// Shows the blocking "log in again" dialog, then clears the whole
  /// session and sends the user to Login.
  Future<void> _handleSessionExpired() async {
    // 1. Token goes first, so every parallel 401 takes the quiet path.
    await _storage.delete(key: SharedPrefsKeys.authToken);
    _inflightRequests.clear();

    AppLogger.w("Session expired (401) -- asking user to log in again", _tag);

    // 2. Blocking dialog on whatever screen is open.
    final dialogContext = rootNavigatorKey.currentContext;
    if (dialogContext != null && dialogContext.mounted) {
      await SessionExpiredDialog.show(dialogContext);
    }

    // 3. Clear user data, cache and sign-ins.
    final ctx = rootNavigatorKey.currentContext;
    if (ctx != null && ctx.mounted) {
      await ctx.read<UserProvider>().clearUserData(keepUnsentStudy: true);
    }

    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    // 4. Login, with nothing behind it.
    AppRoutes.goLogin();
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

    // "ai_unavailable" is only the AI being down, not our server.
    if (response.statusCode == 503 &&
        !(body is Map && body['ai_unavailable'] == true)) {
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
        _inflightRequests.clear();

        AppLogger.w("Maintenance (503): showing dialog", _tag);

        MaintenanceDialog.show(
          title: maintenancePayload!['title'] as String,
          message: message,
          until: maintenancePayload!['until'] as String?,
        );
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

        AppLogger.w("Force update required (426): showing dialog", _tag);

        UpdateRequiredDialog.show(
          title: updatePayload!['title'] as String,
          message: message,
        );
      } catch (e) {
        AppLogger.e("Update-required handling failed: $e", tag: _tag);
      }

      throw ApiException(message, statusCode: 426);
    }

    // =========================
    // UNAUTHORIZED (401)
    // =========================

    if (response.statusCode == 401) {
      const message = "Unauthorized. Please login again.";

      // Logging out with an already-expired token is fine -- no dialog.
      final path = response.request?.url.path ?? '';
      if (path.endsWith('/logout')) {
        throw ApiException(message, statusCode: 401);
      }

      // No token means there is no session to expire -- an ordinary
      // unauthenticated call (login screen), or a parallel request after
      // the first 401 already deleted the token. Stay quiet.
      final existingToken = await _storage.read(key: SharedPrefsKeys.authToken);

      if (existingToken == null || existingToken.isEmpty) {
        AppLogger.w(
          "401 with no stored token -- skipping session dialog.",
          _tag,
        );
        throw ApiException(message, statusCode: 401);
      }

      // Only the first 401 runs the dialog; the rest just throw.
      if (_handlingUnauthorized) {
        throw ApiException(message, statusCode: 401);
      }
      _handlingUnauthorized = true;

      try {
        await _handleSessionExpired();
      } catch (e) {
        AppLogger.e("Session-expired handling failed: $e", tag: _tag);
      }

      // The flag stays set through the logout -> dialog -> login window;
      // it clears on the first 2xx after the user logs back in.
      throw ApiException(message, statusCode: 401);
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

      // Something was saved: a GET that is still on its way was asked before
      // that. The next one asks again instead of sharing the old answer.
      if (response.request?.method != 'GET') _inflightRequests.clear();

      // We're online: send study results that were kept on the phone.
      clockSkew = _skewOf(response);
      OfflineQueue.flushAfterSuccess();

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
      body: body is Map ? Map<String, dynamic>.from(body) : null,
    );
  }

  static Duration _skewOf(http.Response response) {
    try {
      return HttpDate.parse(
        response.headers['date']!,
      ).difference(DateTime.now());
    } catch (_) {
      return Duration.zero; // no (readable) Date header: trust the phone
    }
  }

  // =========================
  // ERROR REPORTING
  // =========================

  Future<void> _logError(dynamic error, StackTrace stack, String reason) async {
    // Expected errors (offline, timeouts, dropped tunnels, server walls,
    // 4xx) are logged locally only -- reporting them buries real crashes.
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
