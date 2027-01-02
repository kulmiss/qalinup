import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../providers/user_provider.dart';
import '../../services/app_review_service.dart';
import '../../services/config_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../l10n/l10n.dart';
import '../../Utils/app_theme.dart';

const _moreApps = 'https://play.google.com/store/apps/developer?id=kulmiss.com';

/// Support contacts come from the `support` config row (JSON):
/// {"email": "...", "whatsapp": "+252...", "website": "https://..."}
const _defaultEmail = 'info@kulmiss.com';
const _defaultWebsite = 'https://ilays.kulmiss.com';

class SupportAboutScreen extends StatefulWidget {
  const SupportAboutScreen({super.key});

  @override
  State<SupportAboutScreen> createState() => _SupportAboutScreenState();
}

class _SupportAboutScreenState extends State<SupportAboutScreen> {
  String _version = '';
  String _buildNumber = '';
  String _packageName = 'com.kulmis.ilays';

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _version = info.version;
        _buildNumber = info.buildNumber;
        _packageName = info.packageName;
      });
    } catch (_) {}
  }

  String get _versionLabel =>
      _version.isEmpty ? tr('Loading...') : trf('v{0} (Build {1})', [_version, _buildNumber]);

  Map<String, String> get _support => ConfigService.getGroup('support');

  String get _supportEmail {
    final email = _support['email']?.trim() ?? '';
    return email.isEmpty ? _defaultEmail : email;
  }

  String get _website {
    final url = _support['website']?.trim() ?? '';
    return url.isEmpty ? _defaultWebsite : url;
  }

  String get _whatsApp =>
      (_support['whatsapp'] ?? '').replaceAll(RegExp(r'[^0-9]'), '');

  // =====================================================================
  // Actions
  // =====================================================================
  void _openPage(String path, String title) =>
      AppRoutes.openWebPage(context, path: path, title: title);

  Future<void> _open(Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (!mounted) return;
    AppToast.info(context, tr("Couldn't open the link"));
  }

  String get _supportFooter {
    final email = context.read<UserProvider>().email;
    return trf('\n\n---\nApp: {0} {1}\nAccount: {2}', [Constants.appNameStill, _versionLabel, email]);
  }

  void _whatsAppSupport() {
    _open(Uri.https('wa.me', '/$_whatsApp', {
      'text': 'Hi, I need help with ${Constants.appNameStill}.$_supportFooter',
    }));
  }

  void _emailSupport() {
    _open(Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: {
        'subject': '${Constants.appNameStill} support',
        'body': _supportFooter,
      },
    ));
  }

  void _shareApp() {
    SharePlus.instance.share(
      ShareParams(
        text:
            'I study with ${Constants.appNameStill}: flashcards, quizzes and games for exams. Get it free: https://play.google.com/store/apps/details?id=$_packageName',
      ),
    );
  }

  void _copyVersion() {
    Clipboard.setData(
      ClipboardData(text: '${Constants.appNameStill} $_versionLabel'),
    );
    AppToast.info(context, tr('Version copied'), description: _versionLabel);
  }

  void _openLicenses() {
    showLicensePage(
      context: context,
      applicationName: Constants.appNameStill,
      applicationVersion: _versionLabel,
      applicationLegalese: '© ${DateTime.now().year} Kulmiss',
    );
  }

  // =====================================================================
  // UI
  // =====================================================================
  @override
  Widget build(BuildContext context) {
    final app = Constants.appNameStill;

    return Scaffold(
      appBar: CustomAppBar(
        customHeight: 70.0,
        showBackButton: true,
        title: Text(tr('Support & About')),
        trailing: const [],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _Section(tr('Get help'), [
              _Tile(
                icon: Icons.help_rounded,
                iconColor: const Color(0xFF4255FF),
                title: tr('Help Center'),
                subtitle: tr('Answers to common questions'),
                onTap: () => _openPage('faq', tr('Help Center')),
              ),
              if (_whatsApp.isNotEmpty)
                _Tile(
                  icon: Icons.chat_rounded,
                  iconColor: const Color(0xFF25D366),
                  title: tr('WhatsApp support'),
                  subtitle: tr('Chat with us, we reply fast ⚡'),
                  onTap: _whatsAppSupport,
                ),
              _Tile(
                icon: Icons.mail_rounded,
                iconColor: const Color(0xFFFF8A00),
                title: tr('Email support'),
                subtitle: _supportEmail,
                onTap: _emailSupport,
              ),
              _Tile(
                icon: Icons.bug_report_rounded,
                iconColor: Colors.redAccent,
                title: tr('Report a bug'),
                subtitle: tr('Something broken? Send us the details'),
                onTap: () => AppRoutes.openReportProblem(context),
              ),
            ]),
            _Section(tr('Spread the word'), [
              _Tile(
                icon: Icons.star_rounded,
                iconColor: const Color(0xFFFFB300),
                title: trf('Rate {0}', [app]),
                subtitle: tr('Enjoying the app? Leave a review'),
                onTap: AppReviewService.openStore,
              ),
              _Tile(
                icon: Icons.share_rounded,
                iconColor: const Color(0xFF14B8A6),
                title: trf('Share {0}', [app]),
                subtitle: tr('Invite your classmates'),
                onTap: _shareApp,
              ),
              _Tile(
                icon: Icons.apps_rounded,
                iconColor: const Color(0xFF8B5CF6),
                title: tr('More apps by Kulmiss'),
                subtitle: tr('Our other learning apps'),
                onTap: () => _open(Uri.parse(_moreApps)),
              ),
            ]),
            _Section(tr('About'), [
              _Tile(
                icon: Icons.info_rounded,
                iconColor: const Color(0xFF6366F1),
                title: tr('About us'),
                subtitle: tr('Who we are and what we do'),
                onTap: () => _openPage('about', tr('About us')),
              ),
              _Tile(
                icon: Icons.language_rounded,
                iconColor: const Color(0xFF0EA5E9),
                title: tr('Website'),
                subtitle: tr('Visit us on the web'),
                onTap: () => _open(Uri.parse(_website)),
              ),
              _Tile(
                icon: Icons.verified_rounded,
                iconColor: const Color(0xFF18AE79),
                title: tr('App version'),
                subtitle: _versionLabel,
                showArrow: false,
                onTap: _copyVersion,
              ),
            ]),
            _Section(tr('Legal'), [
              _Tile(
                icon: Icons.privacy_tip_rounded,
                iconColor: const Color(0xFFEC4899),
                title: tr('Privacy Policy'),
                subtitle: tr('What we collect and why'),
                onTap: () => _openPage('privacy', tr('Privacy Policy')),
              ),
              _Tile(
                icon: Icons.description_rounded,
                iconColor: const Color(0xFF64748B),
                title: tr('Terms & Conditions'),
                subtitle: trf('The rules for using {0}', [app]),
                onTap: () => _openPage('terms', tr('Terms & Conditions')),
              ),
              _Tile(
                icon: Icons.code_rounded,
                iconColor: const Color(0xFF475569),
                title: tr('Open source licenses'),
                subtitle: trf('Libraries that power {0}', [app]),
                onTap: _openLicenses,
              ),
            ]),
            const SizedBox(height: 8),
            Center(
              child: Text(
                tr('Made with ❤️ by Kulmiss'),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.35),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Section card (header + tiles with dividers)
// =====================================================================
class _Section extends StatelessWidget {
  final String title;
  final List<Widget> tiles;

  const _Section(this.title, this.tiles);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final line = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : Colors.black.withValues(alpha: 0.04);

    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 10),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ),
          Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: isDark ? Colors.white.withValues(alpha: 0.04) : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.05),
              ),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: Column(
              children: [
                for (var i = 0; i < tiles.length; i++) ...[
                  if (i > 0)
                    Divider(height: 1, thickness: 1, color: line, indent: 68),
                  tiles[i],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Tile
// =====================================================================
class _Tile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showArrow;

  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor?.withValues(alpha: 0.12) ??
                    (isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.04)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                color: iconColor == null
                    ? onSurface.withValues(alpha: 0.7)
                    : isDark
                    ? AppTheme.readable(theme, iconColor!)
                    : iconColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: onSurface.withValues(alpha: 0.3),
              ),
          ],
        ),
      ),
    );
  }
}
