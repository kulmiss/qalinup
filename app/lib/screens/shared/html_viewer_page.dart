import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../Utils/app_logger.dart';
import '../../Utils/constants.dart';
import '../../Utils/shared_prefs_keys.dart';
import '../../l10n/l10n.dart';
import '../../widgets/custom_app_bar.dart';

class HtmlViewerPage extends StatefulWidget {
  /// What a tapped link does: web pages open in the WebView; mailto:,
  /// tel:, whatsapp: and other app links open their app (the WebView
  /// can't, and showed an error page instead).
  @visibleForTesting
  static NavigationDecision linkDecision(String url, void Function(Uri) openOutside) {
    final uri = Uri.tryParse(url);
    const inside = {'http', 'https', 'about', 'data'};
    if (uri == null || inside.contains(uri.scheme)) {
      return NavigationDecision.navigate;
    }
    openOutside(uri);
    return NavigationDecision.prevent;
  }

  /// Already available HTML.
  final String? htmlContent;

  /// URL that should be loaded.
  ///
  /// The page will:
  ///
  /// 1. Read the authentication token.
  /// 2. Send it as a Bearer token.
  /// 3. Request the URL.
  /// 4. If the response is HTML, display it in WebView.
  /// 5. If the response is JSON, display the message in Flutter.
  final String? url;

  /// Title displayed in the app header.
  final String title;

  /// Whether the normal application header should be displayed.
  final bool showHeader;

  /// Whether this page was opened from NotificationPage.
  ///
  /// When true, the app header is automatically displayed.
  final bool openedFromNotification;

  /// Optional authentication token.
  ///
  /// If null, HtmlViewerPage automatically reads:
  ///
  /// FlutterSecureStorage -> SharedPrefsKeys.authToken
  final String? authToken;

  const HtmlViewerPage({
    super.key,
    this.htmlContent,
    this.url,
    this.title = 'Page',
    this.showHeader = true,
    this.openedFromNotification = false,
    this.authToken,
  }) : assert(
         htmlContent != null || url != null,
         'Either htmlContent or url must be provided.',
       );

  @override
  State<HtmlViewerPage> createState() => _HtmlViewerPageState();
}

class _HtmlViewerPageState extends State<HtmlViewerPage> {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  WebViewController? _controller;

  bool _isLoading = true;
  bool _hasError = false;
  bool _showMessage = false;

  String? _serverMessage;

  /// HTTP status returned by the server.
  int? _responseStatusCode;

  /// Used to avoid initializing multiple WebViews simultaneously.
  bool _isInitializing = false;

  Brightness? _lastBrightness;

  @override
  void initState() {
    super.initState();

    AppLogger.i(
      'HtmlViewerPage initialized. '
          'title="${widget.title}", '
          'hasUrl=${widget.url != null}, '
          'hasHtml=${widget.htmlContent != null}, '
          'showHeader=${widget.showHeader}, '
          'openedFromNotification=${widget.openedFromNotification}, '
          'providedAuthToken=${widget.authToken != null}',
      'HTML_VIEWER',
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final currentBrightness = Theme.of(context).brightness;

    if (_lastBrightness != currentBrightness) {
      _lastBrightness = currentBrightness;

      AppLogger.d(
        'Theme changed to ${currentBrightness.name}. '
            'Initializing/reinitializing WebView.',
        'HTML_VIEWER',
      );

      _initController();
    }
  }

  // ===========================================================================
  // HEADER
  // ===========================================================================

  bool get _shouldShowHeader {
    return widget.showHeader || widget.openedFromNotification;
  }

  // ===========================================================================
  // INITIALIZE WEBVIEW
  // ===========================================================================

  Future<void> _initController() async {
    if (!mounted) return;

    if (_isInitializing) {
      AppLogger.d(
        'WebView initialization already in progress. Skipping.',
        'HTML_VIEWER',
      );
      return;
    }

    _isInitializing = true;

    try {
      AppLogger.i('Initializing WebView controller.', 'HTML_VIEWER');

      setState(() {
        _isLoading = true;
        _hasError = false;
        _showMessage = false;
        _serverMessage = null;
        _responseStatusCode = null;
      });

      final controller = WebViewController();

      controller
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Theme.of(context).colorScheme.surface)
        ..setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: (request) {
              AppLogger.d(
                'Navigation requested: ${request.url}',
                'HTML_VIEWER',
              );

              return HtmlViewerPage.linkDecision(request.url, (uri) async {
                try {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } catch (e) {
                  AppLogger.w('Could not open $uri: $e', 'HTML_VIEWER');
                }
              });
            },

            onPageStarted: (url) {
              AppLogger.d('WebView page started: $url', 'HTML_VIEWER');

              if (!mounted) return;

              setState(() {
                _isLoading = true;
                _hasError = false;
              });
            },

            onPageFinished: (url) {
              AppLogger.i('WebView page finished: $url', 'HTML_VIEWER');

              if (!mounted) return;

              setState(() {
                _isLoading = false;
              });
            },

            onWebResourceError: (error) {
              AppLogger.w(
                'WebView resource error. '
                    'code=${error.errorCode}, '
                    'description=${error.description}, '
                    'url=${error.url}',
                'HTML_VIEWER',
              );

              /*
               * Do not immediately show an error here.
               *
               * Images, JavaScript, analytics, favicons, etc.
               * can fail without the actual HTML document failing.
               */
            },
          ),
        );

      _controller = controller;

      AppLogger.d('WebView controller ready.', 'HTML_VIEWER');

      await _loadContent(controller);
    } catch (e, stackTrace) {
      AppLogger.e(
        'Failed to initialize/load HTML content.',
        tag: 'HTML_VIEWER',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
        _showMessage = false;
        _serverMessage = null;
      });
    } finally {
      _isInitializing = false;
    }
  }

  // ===========================================================================
  // LOAD CONTENT
  // ===========================================================================

  Future<void> _loadContent(WebViewController controller) async {
    try {
      AppLogger.i('Starting content load.', 'HTML_VIEWER');

      if (widget.url != null) {
        AppLogger.i('Authenticated URL mode.', 'HTML_VIEWER');

        await _loadAuthenticatedUrl(controller, widget.url!);

        return;
      }

      if (widget.htmlContent != null) {
        AppLogger.i('Local HTML mode.', 'HTML_VIEWER');

        final themedHtml = _getThemedHtml(context, widget.htmlContent!);

        await controller.loadHtmlString(themedHtml);

        if (!mounted) return;

        setState(() {
          _isLoading = false;
          _hasError = false;
          _showMessage = false;
          _serverMessage = null;
          _responseStatusCode = 200;
        });

        AppLogger.i('HTML content loaded into WebView.', 'HTML_VIEWER');
      }
    } catch (e, stackTrace) {
      AppLogger.e(
        'Failed to load HTML content.',
        tag: 'HTML_VIEWER',
        error: e,
        stackTrace: stackTrace,
      );

      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _hasError = true;
        _showMessage = false;
      });
    }
  }

  // ===========================================================================
  // AUTHENTICATED URL
  // ===========================================================================

  Future<void> _loadAuthenticatedUrl(
    WebViewController controller,
    String url,
  ) async {
    AppLogger.i('Preparing authenticated request.', 'HTML_VIEWER_AUTH');

    AppLogger.i('URL: $url', 'HTML_VIEWER_AUTH');

    final uri = Uri.tryParse(url);

    if (uri == null || uri.host.isEmpty) {
      AppLogger.e('Invalid URL.', tag: 'HTML_VIEWER_AUTH');

      throw Exception('Invalid URL');
    }

    // -------------------------------------------------------------------------
    // GET TOKEN
    // -------------------------------------------------------------------------

    String? token = widget.authToken;

    if (token != null && token.trim().isNotEmpty) {
      AppLogger.i(
        'Using authentication token supplied to HtmlViewerPage.',
        'HTML_VIEWER_AUTH',
      );
    } else {
      AppLogger.i(
        'No token supplied by caller. '
            'Reading token from FlutterSecureStorage.',
        'HTML_VIEWER_AUTH',
      );

      try {
        token = await _secureStorage.read(key: SharedPrefsKeys.authToken);
      } catch (e, stackTrace) {
        AppLogger.e(
          'Failed to read authentication token from '
          'FlutterSecureStorage.',
          tag: 'HTML_VIEWER_AUTH',
          error: e,
          stackTrace: stackTrace,
        );

        token = null;
      }
    }

    // No token is fine: public pages (terms, privacy, about...) load
    // without login. The token is only attached when we have one.
    final cleanToken = token?.trim() ?? '';
    final hasToken = cleanToken.isNotEmpty;

    AppLogger.i('Auth token available: $hasToken', 'HTML_VIEWER_AUTH');

    // -------------------------------------------------------------------------
    // HTTP REQUEST
    // -------------------------------------------------------------------------

    // The login token only ever goes to our own server, never to
    // another site opened in this viewer.
    final ownHost = Uri.tryParse(Constants.baseUrl)?.host ?? '';
    final sameServer = uri.scheme == 'https' && uri.host == ownHost;

    AppLogger.i(
      'Sending HTTP request. withAuth=${hasToken && sameServer}',
      'HTML_VIEWER_AUTH',
    );

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'text/html,application/xhtml+xml,application/json',
        // Pages (terms, privacy, FAQ...) come back in the app's language.
        if (sameServer) 'X-App-Locale': AppLang.code,
        if (hasToken && sameServer) 'Authorization': 'Bearer $cleanToken',
      },
    );

    final statusCode = response.statusCode;

    final contentType = response.headers['content-type'] ?? '';

    final body = response.body;

    _responseStatusCode = statusCode;

    AppLogger.i('Server response status: $statusCode', 'HTML_VIEWER_AUTH');

    AppLogger.i('Server content-type: $contentType', 'HTML_VIEWER_AUTH');

    AppLogger.d('Server response length: ${body.length}', 'HTML_VIEWER_AUTH');

    // -------------------------------------------------------------------------
    // FIRST: CHECK FOR JSON
    //
    // This must happen BEFORE the HTTP status check because Laravel
    // can return:
    //
    // 200 JSON
    // 404 JSON
    // 422 JSON
    // 500 JSON
    //
    // and all of them can contain a useful "message".
    // -------------------------------------------------------------------------

    final jsonResponse = _tryParseJson(body);

    if (jsonResponse != null) {
      AppLogger.i('Server returned JSON response.', 'HTML_VIEWER_AUTH');

      final message = _extractMessageFromJson(jsonResponse);

      if (message != null && message.trim().isNotEmpty) {
        AppLogger.i('Displaying server JSON message.', 'HTML_VIEWER_AUTH');

        await _showServerMessage(message.trim());

        return;
      }

      /*
       * JSON response without a useful message.
       */
      AppLogger.w(
        'Server returned JSON but no usable message was found.',
        'HTML_VIEWER_AUTH',
      );

      if (statusCode >= 200 && statusCode < 300) {
        await _showServerMessage(tr('No content is available at the moment.'));

        return;
      }

      throw Exception('Server returned HTTP $statusCode.');
    }

    // -------------------------------------------------------------------------
    // 401
    // -------------------------------------------------------------------------

    if (statusCode == 401) {
      AppLogger.e(
        'Authentication token rejected by Laravel.',
        tag: 'HTML_VIEWER_AUTH',
      );

      throw Exception('Authentication expired. Please sign in again.');
    }

    // -------------------------------------------------------------------------
    // 403
    // -------------------------------------------------------------------------

    if (statusCode == 403) {
      AppLogger.e('Server returned HTTP 403.', tag: 'HTML_VIEWER_AUTH');

      await _showServerMessage(tr('You do not have permission to view this page.'));

      return;
    }

    // -------------------------------------------------------------------------
    // 404
    // -------------------------------------------------------------------------

    if (statusCode == 404) {
      AppLogger.e('Server returned HTTP 404.', tag: 'HTML_VIEWER_AUTH');

      /*
       * This is the exact situation shown in your logs.
       *
       * Laravel returned its normal HTML "404 Not Found" page.
       *
       * Do NOT attempt to render that Laravel error page inside
       * the WebView.
       */
      await _showServerMessage(tr('The requested page could not be found.'));

      return;
    }

    // -------------------------------------------------------------------------
    // OTHER HTTP ERRORS
    // -------------------------------------------------------------------------

    if (statusCode < 200 || statusCode >= 300) {
      AppLogger.e('Server returned HTTP $statusCode.', tag: 'HTML_VIEWER_AUTH');

      throw Exception('Server returned HTTP $statusCode.');
    }

    // -------------------------------------------------------------------------
    // SUCCESS HTML
    // -------------------------------------------------------------------------

    final lowerContentType = contentType.toLowerCase();

    final isHtml =
        lowerContentType.contains('text/html') ||
        lowerContentType.contains('application/xhtml') ||
        lowerContentType.isEmpty;

    if (!isHtml) {
      AppLogger.w(
        'Successful response does not appear to be HTML.',
        'HTML_VIEWER_AUTH',
      );
    }

    if (!mounted) return;
    final themedHtml = _getThemedHtml(context, body);

    /*
     * baseUrl is important because the returned HTML may contain:
     *
     * /css/...
     * /images/...
     * /js/...
     */
    await controller.loadHtmlString(themedHtml, baseUrl: uri.origin);

    AppLogger.i('Authenticated HTML loaded successfully.', 'HTML_VIEWER_AUTH');

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _hasError = false;
      _showMessage = false;
      _serverMessage = null;
    });
  }

  // ===========================================================================
  // JSON PARSER
  // ===========================================================================

  dynamic _tryParseJson(String body) {
    final trimmed = body.trim();

    if (trimmed.isEmpty) {
      return null;
    }

    /*
     * Fast check.
     *
     * JSON objects normally start with "{"
     * JSON arrays normally start with "[".
     */
    if (!trimmed.startsWith('{') && !trimmed.startsWith('[')) {
      return null;
    }

    try {
      return jsonDecode(trimmed);
    } catch (e) {
      AppLogger.d(
        'Response looked like JSON but could not be decoded.',
        'HTML_VIEWER_AUTH',
      );

      return null;
    }
  }

  // ===========================================================================
  // EXTRACT JSON MESSAGE
  // ===========================================================================

  String? _extractMessageFromJson(dynamic json) {
    if (json is! Map) {
      return null;
    }

    // -------------------------------------------------------------------------
    // Standard Laravel:
    //
    // {
    //   "message": "No weekly leaderboard report..."
    // }
    // -------------------------------------------------------------------------

    final message = json['message'];

    if (message is String && message.trim().isNotEmpty) {
      return message.trim();
    }

    // -------------------------------------------------------------------------
    // Nested:
    //
    // {
    //   "data": {
    //     "message": "..."
    //   }
    // }
    // -------------------------------------------------------------------------

    final data = json['data'];

    if (data is Map) {
      final nestedMessage = data['message'];

      if (nestedMessage is String && nestedMessage.trim().isNotEmpty) {
        return nestedMessage.trim();
      }
    }

    // -------------------------------------------------------------------------
    // Error:
    //
    // {
    //   "error": "..."
    // }
    // -------------------------------------------------------------------------

    final error = json['error'];

    if (error is String && error.trim().isNotEmpty) {
      return error.trim();
    }

    // -------------------------------------------------------------------------
    // Errors as object:
    //
    // {
    //   "error": {
    //     "message": "..."
    //   }
    // }
    // -------------------------------------------------------------------------

    if (error is Map) {
      final errorMessage = error['message'];

      if (errorMessage is String && errorMessage.trim().isNotEmpty) {
        return errorMessage.trim();
      }
    }

    return null;
  }

  // ===========================================================================
  // SHOW SERVER MESSAGE
  // ===========================================================================

  Future<void> _showServerMessage(String message) async {
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _hasError = false;
      _showMessage = true;
      _serverMessage = message;
    });

    AppLogger.i('Server message displayed.', 'HTML_VIEWER');
  }

  // ===========================================================================
  // THEMED HTML
  // ===========================================================================

  String _getThemedHtml(BuildContext context, String originalHtml) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String colorToHex(Color color) {
      return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
    }

    final bgHex = colorToHex(colorScheme.surface);

    final textMainHex = colorToHex(colorScheme.onSurface);

    final textMutedHex = colorToHex(colorScheme.onSurfaceVariant);

    final cardBgHex = colorToHex(colorScheme.surfaceContainerHighest);

    final borderColorHex = colorToHex(
      colorScheme.outline.withValues(alpha: 0.15),
    );

    final primaryHex = colorToHex(colorScheme.primary);

    final accentGlowHex = colorToHex(
      colorScheme.primary.withValues(alpha: 0.15),
    );

    final overrideStyle =
        '''
<style>
  :root {
    --primary-color: $primaryHex !important;
    --bg-color: $bgHex !important;
    --card-bg: $cardBgHex !important;
    --text-main: $textMainHex !important;
    --text-muted: $textMutedHex !important;
    --border-color: $borderColorHex !important;
    --accent-glow: $accentGlowHex !important;
  }

  html {
    background-color: var(--bg-color) !important;
  }

  body {
    background-color: var(--bg-color) !important;
    color: var(--text-main) !important;

    font-family:
      -apple-system,
      BlinkMacSystemFont,
      "Segoe UI",
      Roboto,
      Helvetica,
      Arial,
      sans-serif;

    margin: 0;
    padding: 16px;

    line-height: 1.5;
  }

  details {
    background: var(--card-bg) !important;
    border-color: var(--border-color) !important;
  }

  summary {
    color: var(--text-main) !important;
  }

  .faq-content,
  .subtitle,
  .footer-note,
  p,
  li {
    color: var(--text-muted) !important;
  }

  .faq-content {
    border-top-color: var(--border-color) !important;
  }

  h1,
  h2,
  h3,
  h4,
  h5,
  h6 {
    color: var(--text-main) !important;
  }

  a {
    color: var(--primary-color) !important;
  }

  img {
    max-width: 100%;
    height: auto;
    border-radius: 12px;
  }

  table {
    max-width: 100%;
    overflow-x: auto;
  }

  * {
    box-sizing: border-box;
  }
</style>
''';

    final lowerHtml = originalHtml.toLowerCase();

    if (lowerHtml.contains('</head>')) {
      return originalHtml.replaceFirst(
        RegExp(r'</head>', caseSensitive: false),
        '$overrideStyle</head>',
      );
    }

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta
    name="viewport"
    content="width=device-width, initial-scale=1.0"
  >

  $overrideStyle
</head>

<body>
  $originalHtml
</body>
</html>
''';
  }

  // ===========================================================================
  // RETRY
  // ===========================================================================

  Future<void> _retry() async {
    if (!mounted) return;

    AppLogger.i('Retry requested.', 'HTML_VIEWER');

    setState(() {
      _isLoading = true;
      _hasError = false;
      _showMessage = false;
      _serverMessage = null;
    });

    final controller = _controller;

    if (controller == null) {
      await _initController();
      return;
    }

    await _loadContent(controller);
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final controller = _controller;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: theme.brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colorScheme.surface,

        // ---------------------------------------------------------------------
        // HEADER
        // ---------------------------------------------------------------------
        appBar: _shouldShowHeader
            ? CustomAppBar(
                showBackButton: true,
                title: Text(
                  widget.title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              )
            : null,

        // ---------------------------------------------------------------------
        // BODY
        // ---------------------------------------------------------------------
        // Keep content clear of the system bars (top too when there's
        // no header).
        body: SafeArea(
          top: !_shouldShowHeader,
          child: _showMessage
            ? _buildServerMessage(
                colorScheme,
                _serverMessage ?? tr('No content is available at the moment.'),
              )
            : controller == null
            ? Center(
                child: CircularProgressIndicator(color: colorScheme.primary),
              )
            : Stack(
                children: [
                  WebViewWidget(controller: controller),

                  if (_isLoading)
                    IgnorePointer(
                      child: Container(
                        color: colorScheme.surface.withValues(alpha: 0.15),
                        alignment: Alignment.center,
                        child: CircularProgressIndicator(
                          color: colorScheme.primary,
                        ),
                      ),
                    ),

                  if (_hasError) _buildErrorOverlay(colorScheme),
                ],
              ),
        ),
      ),
    );
  }

  // ===========================================================================
  // SERVER MESSAGE
  // ===========================================================================

  Widget _buildServerMessage(ColorScheme colorScheme, String message) {
    final statusCode = _responseStatusCode;

    final bool isNotFound = statusCode == 404;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isNotFound
                    ? Icons.search_off_rounded
                    : Icons.info_outline_rounded,
                size: 40,
                color: colorScheme.primary,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              isNotFound ? tr('Page not found') : tr('Nothing to show'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: _retry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(tr('Try again')),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // ERROR
  // ===========================================================================

  Widget _buildErrorOverlay(ColorScheme colorScheme) {
    return Container(
      color: colorScheme.surface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: colorScheme.error.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: colorScheme.error,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            tr('Unable to open this page'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            tr('The page could not be loaded. Please check your connection and try again.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: colorScheme.onSurfaceVariant, height: 1.4),
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: _retry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(tr('Try again')),
          ),
        ],
      ),
    );
  }
}
