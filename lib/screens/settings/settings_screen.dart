import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Providers/user_provider.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../dialogs/appearance_bottom_sheet.dart';
import '../../dialogs/logout_dialog.dart';
import '../../main.dart';
import '../../services/api_service.dart';
import '../../services/app_review_service.dart';
import '../../services/push_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/subscription_promo_card.dart';

const _supportEmail = 'info@kulmiss.com';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Push notifications (device setting, survives logout)
  bool _pushNotifications = PushService.enabled;
  bool _pushBusy = false;

  // App info
  String _version = '';
  String _buildNumber = '';
  String _packageName = 'com.kulmis.ilays';
  bool _isLoadingVersion = true;

  // Cache
  int _cachedResponses = 0;

  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
    _countCache();
  }

  Future<void> _initPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _version = info.version;
        _buildNumber = info.buildNumber;
        _packageName = info.packageName;
        _isLoadingVersion = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _version = '1.0.0';
        _buildNumber = '1';
        _isLoadingVersion = false;
      });
    }
  }

  void _countCache() {
    try {
      _cachedResponses = Hive.box(Constants.hiveApiCache).length;
    } catch (_) {
      _cachedResponses = 0;
    }
  }

  String get _versionLabel => 'v$_version (Build $_buildNumber)';

  String _getThemeModeSubtitle(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Always use light theme';
      case ThemeMode.dark:
        return 'Always use dark theme';
      case ThemeMode.system:
        return 'Match device settings';
    }
  }

  static String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  // =====================================================================
  // Push notifications
  // =====================================================================
  Future<void> _togglePush(bool on) async {
    if (_pushBusy) return;
    final previous = _pushNotifications;
    setState(() {
      _pushNotifications = on;
      _pushBusy = true;
    });

    final result = await PushService.setEnabled(on);
    if (!mounted) return;

    setState(() {
      _pushBusy = false;
      if (result != PushToggleResult.ok) _pushNotifications = previous;
    });

    switch (result) {
      case PushToggleResult.ok:
        AppToast.success(
          context,
          on ? 'Notifications on' : 'Notifications off',
          description: on
              ? "You'll get likes, reminders and updates."
              : "You won't get push notifications on this phone.",
        );
      case PushToggleResult.blocked:
        AppToast.info(
          context,
          'Notifications are blocked',
          description: 'Allow notifications for ${Constants.appNameStill} in your phone settings.',
        );
      case PushToggleResult.failed:
        AppToast.info(
          context,
          "Couldn't change notifications",
          description: 'Check your connection and try again.',
        );
    }
  }

  // =====================================================================
  // Storage
  // =====================================================================
  Future<void> _clearCache() async {
    final ok = await _confirm(
      context,
      title: 'Clear cache?',
      message:
          'Saved pages and images will be removed and downloaded again '
          'when needed. Your sets, posts and progress are not affected.',
      confirmLabel: 'Clear',
    );
    if (!ok || !mounted) return;

    try {
      await Hive.box(Constants.hiveApiCache).clear();
    } catch (_) {}
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();

    if (!mounted) return;
    setState(_countCache);
    AppToast.success(context, 'Cache cleared');
  }

  // =====================================================================
  // Support & links
  // =====================================================================
  void _openPage(String path, String title) {
    AppRoutes.openHtmlViewer(
      context,
      url: '${Constants.baseUrl}/$path',
      title: title,
    );
  }

  Future<void> _open(Uri uri, {Uri? fallback}) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    if (fallback != null) {
      try {
        if (await launchUrl(fallback, mode: LaunchMode.externalApplication)) {
          return;
        }
      } catch (_) {}
    }
    if (!mounted) return;
    AppToast.info(context, "Couldn't open the link");
  }

  void _contactUs() {
    final user = context.read<UserProvider>();
    _open(
      Uri(
        scheme: 'mailto',
        path: _supportEmail,
        queryParameters: {
          'subject': '${Constants.appNameStill} support',
          'body': '\n\n---\nApp: $_versionLabel\nAccount: ${user.email}',
        },
      ),
    );
  }

  /// Opens Ilays on the Play Store (always works, unlike the popup).
  void _rateApp() => AppReviewService.openStore();

  void _shareApp() {
    SharePlus.instance.share(
      ShareParams(
        text:
            'I study with ${Constants.appNameStill}: flashcards, quizzes and games for exams. '
            'Get it free: https://play.google.com/store/apps/details?id=$_packageName',
      ),
    );
  }

  void _copyVersion() {
    Clipboard.setData(ClipboardData(text: '${Constants.appNameStill} $_versionLabel'));
    AppToast.info(context, 'Version copied', description: _versionLabel);
  }

  // =====================================================================
  // Session
  // =====================================================================

  /// Clears everything local and goes to Login (used by logout and delete).
  Future<void> _endSession() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    if (!mounted) return;
    await context.read<UserProvider>().clearUserData();

    if (!mounted) return;
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  Future<void> _logout() async {
    final ok = await LogoutDialog.show(context);
    if (!ok || !mounted) return;

    setState(() => _loggingOut = true);

    // Server: revoke token + remove this phone's push token.
    // Never block logout on it.
    try {
      final fcm = await FirebaseMessaging.instance.getToken();
      await ApiService().post('logout', {'fcm_token': ?fcm}, requireAuth: true);
    } catch (_) {}

    await _endSession();
  }

  Future<void> _deleteAccount() async {
    final ok = await _DeleteAccountDialog.show(context);
    if (!ok || !mounted) return;

    setState(() => _loggingOut = true);

    try {
      // Can take a few seconds (pictures are removed too).
      await ApiService().delete(
        'user',
        requireAuth: true,
        timeout: const Duration(seconds: 45),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _loggingOut = false);
      AppToast.error(
        context,
        "Couldn't delete your account",
        description: e is ApiException ? e.message : 'Please try again.',
      );
      return;
    }

    // Account is gone: forget it on this phone too.
    try {
      await GoogleSignIn.instance.disconnect(); // next sign-in asks again
    } catch (_) {}
    try {
      final prefs = await SharedPreferences.getInstance();
      for (final key in prefs.getKeys().where((k) => k.startsWith('draft_'))) {
        await prefs.remove(key); // unsaved set drafts
      }
    } catch (_) {}

    if (!mounted) return;
    AppToast.success(
      context,
      'Account deleted',
      description: 'Your account and everything in it are gone.',
    );
    await _endSession();
  }

  // =====================================================================
  // UI
  // =====================================================================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final user = context.watch<UserProvider>();
    final hasPhone = user.phone.isNotEmpty;

    return Scaffold(
      appBar: CustomAppBar(
        customHeight: 70.0,
        showBackButton: true,
        title: const Text('Settings'),
        trailing: const [],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24.0),
          children: [
            // --- SUBSCRIPTION PROMO (free users only) ---
            if (!user.isPremium) ...[
              SubscriptionPromoCard(appName: Constants.appNameStill),
              const SizedBox(height: 32),
            ],

            // --- ACCOUNT ---
            _buildSectionHeader(context, 'Account'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Name',
                  subtitle: user.name.isEmpty ? 'Add your name' : user.name,
                  showArrow: user.canChangeName,
                  onTap: () {
                    if (user.canChangeName) {
                      _EditNameSheet.show(context);
                    } else {
                      AppToast.info(
                        context,
                        'Name already changed',
                        description: 'You can change your name only once.',
                      );
                    }
                  },
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.phone_outlined,
                  title: 'Phone Number',
                  subtitle: hasPhone
                      ? '+252 ${user.phone}'
                      : 'Add your WAAFI number',
                  showArrow: !hasPhone,
                  onTap: () {
                    if (!hasPhone) {
                      _EditPhoneSheet.show(context);
                    } else {
                      AppToast.info(
                        context,
                        'Phone number linked',
                        description: "This number is linked to your account and can't be changed.",
                      );
                    }
                  },
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.email_outlined,
                  title: 'Email Address',
                  subtitle: user.email.isEmpty ? '—' : user.email,
                  showArrow: false,
                  onTap: () => AppToast.info(
                    context,
                    'Email from Google',
                    description: "Your email comes from your Google account and can't be changed here.",
                  ),
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.workspace_premium_outlined,
                  iconColor: const Color(0xFFE0A800),
                  title: '${Constants.appNameStill} Plus',
                  subtitle: user.isPremium && user.premiumUntil != null
                      ? 'Active until ${_formatDate(user.premiumUntil!)}'
                      : 'Upgrade for unlimited learning',
                  onTap: () => AppRoutes.openPremium(context),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- PREFERENCES ---
            _buildSectionHeader(context, 'Preferences'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.palette_outlined,
                  title: 'Appearance',
                  subtitle: _getThemeModeSubtitle(
                    MyApp.of(context)?.themeMode ?? ThemeMode.system,
                  ),
                  onTap: () {
                    final currentMode =
                        MyApp.of(context)?.themeMode ?? ThemeMode.system;
                    AppearanceBottomSheet.show(
                      context,
                      currentMode: currentMode,
                      onModeSelected: (newMode) {
                        MyApp.of(context)?.setThemeMode(newMode);
                      },
                    );
                  },
                ),
                _buildDivider(isDarkMode),
                _SettingsSwitchTile(
                  icon: Icons.notifications_outlined,
                  title: 'Push Notifications',
                  subtitle: 'Likes, reminders and updates',
                  value: _pushNotifications,
                  busy: _pushBusy,
                  onChanged: _togglePush,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- STORAGE ---
            _buildSectionHeader(context, 'Storage'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.cleaning_services_outlined,
                  title: 'Clear cache',
                  subtitle: _cachedResponses == 0
                      ? 'Nothing saved right now'
                      : '$_cachedResponses saved pages',
                  showArrow: false,
                  onTap: _clearCache,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- SUPPORT ---
            _buildSectionHeader(context, 'Support'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & FAQ',
                  subtitle: 'Answers to common questions',
                  onTap: () => _openPage('faq', 'Help & FAQ'),
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.mail_outline_rounded,
                  title: 'Contact us',
                  subtitle: _supportEmail,
                  onTap: _contactUs,
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.bug_report_outlined,
                  title: 'Report a problem',
                  subtitle: 'Something broken? Send us the details',
                  onTap: () => AppRoutes.openReportProblem(context),
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.star_outline_rounded,
                  title: 'Rate ${Constants.appNameStill}',
                  subtitle: 'Enjoying the app? Leave a review',
                  onTap: _rateApp,
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.share_outlined,
                  title: 'Share ${Constants.appNameStill}',
                  subtitle: 'Invite your classmates',
                  onTap: _shareApp,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- LEGAL ---
            _buildSectionHeader(context, 'Legal'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  subtitle: 'The rules for using ${Constants.appNameStill}',
                  onTap: () => _openPage('terms', 'Terms of Service'),
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  subtitle: 'What we collect and why',
                  onTap: () => _openPage('privacy', 'Privacy Policy'),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- ABOUT ---
            _buildSectionHeader(context, 'About'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'App Version',
                  subtitle: _isLoadingVersion ? 'Loading...' : _versionLabel,
                  showArrow: false,
                  onTap: _copyVersion,
                ),
              ],
            ),

            const SizedBox(height: 40),

            // --- LOGOUT ---
            SizedBox(
              width: double.infinity,
              height: 60.0,
              child: ElevatedButton(
                onPressed: _loggingOut ? null : _logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.redAccent.withValues(
                    alpha: 0.6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 0,
                ),
                child: _loggingOut
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Log Out',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 12),

            // --- DELETE ACCOUNT ---
            Center(
              child: TextButton(
                onPressed: _loggingOut ? null : _deleteAccount,
                style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
                child: const Text(
                  'Delete account',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // --- APP ICON & VERSION FOOTER ---
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? Colors.white.withValues(alpha: 0.05)
                            : Colors.black.withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDarkMode
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.black.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Image.asset(
                        'assets/icon/app_icon.png',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.flutter_dash,
                          size: 30,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isLoadingVersion
                        ? 'v1.0.0 (1)'
                        : 'v$_version ($_buildNumber)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Made by Kulmiss',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildSettingsCard({
    required bool isDarkMode,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.06),
          width: 1.0,
        ),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildDivider(bool isDarkMode) {
    return Divider(
      height: 1,
      thickness: 1,
      color: isDarkMode
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.black.withValues(alpha: 0.04),
      indent: 64,
    );
  }
}

// =====================================================================
// Shared helpers
// =====================================================================

Future<Map<String, dynamic>?> _postOnce(
  String path,
  Map<String, dynamic> body,
) async {
  final res = await ApiService().post(path, body, requireAuth: true);
  if (res is Map && res['status'] == false) {
    throw Exception(res['message'] ?? 'Something went wrong.');
  }
  return res is Map && res['data'] is Map
      ? Map<String, dynamic>.from(res['data'])
      : null;
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

// =====================================================================
// Delete account dialog (type DELETE to confirm)
// =====================================================================
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  static Future<bool> show(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => const _DeleteAccountDialog(),
    );
    return ok == true;
  }

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _controller = TextEditingController();

  bool get _confirmed => _controller.text.trim().toUpperCase() == 'DELETE';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      icon: const Icon(
        Icons.warning_amber_rounded,
        color: Colors.redAccent,
        size: 40,
      ),
      title: const Text('Delete your account?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'This permanently deletes your profile, flashcard sets, posts, '
            'progress and achievements. Any remaining ${Constants.appNameStill} Plus time is lost. '
            'This cannot be undone.',
            style: TextStyle(color: text.withValues(alpha: 0.7), height: 1.4),
          ),
          const SizedBox(height: 16),
          const Text(
            'Type DELETE to confirm',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'DELETE',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _confirmed ? () => Navigator.pop(context, true) : null,
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          child: const Text('Delete forever'),
        ),
      ],
    );
  }
}

// =====================================================================
// One-time sheets (name, phone)
// =====================================================================

class _OnceSheetLayout extends StatelessWidget {
  final String title;
  final String description;
  final Widget field;
  final bool saving;
  final String buttonLabel;
  final VoidCallback onSave;

  const _OnceSheetLayout({
    required this.title,
    required this.description,
    required this.field,
    required this.saving,
    required this.buttonLabel,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.6);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                color: text,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(color: sub, fontSize: 14, height: 1.4),
            ),
            const SizedBox(height: 18),
            field,
            const SizedBox(height: 12),
            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: saving ? null : onSave,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: saving
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        buttonLabel,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditNameSheet extends StatefulWidget {
  const _EditNameSheet();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _EditNameSheet(),
    );
  }

  @override
  State<_EditNameSheet> createState() => _EditNameSheetState();
}

class _EditNameSheetState extends State<_EditNameSheet> {
  late final _controller = TextEditingController(
    text: context.read<UserProvider>().name,
  );
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = context.read<UserProvider>();
    final name = _controller.text.trim().replaceAll(RegExp(r'\s+'), ' ');

    if (name.length < 2) {
      setState(() => _error = 'Your name is too short.');
      return;
    }
    if (name == user.name) {
      setState(() => _error = 'This is already your name.');
      return;
    }

    final ok = await _confirm(
      context,
      title: 'Change your name?',
      message:
          'Your name will be "$name".\n\n'
          "You can only change it once.",
    );
    if (!ok || !mounted) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final data = await _postOnce('user/name', {'name': name});
      await user.setName('${data?['name'] ?? name}');

      if (!mounted) return;
      Navigator.pop(context);
      AppToast.success(context, 'Name updated', description: name);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return _OnceSheetLayout(
      title: 'Your name',
      description: 'This is how others see you. You can change it only once.',
      saving: _saving,
      buttonLabel: 'Save name',
      onSave: _save,
      field: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 40,
        textCapitalization: TextCapitalization.words,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        style: TextStyle(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        decoration: InputDecoration(
          labelText: 'Name',
          errorText: _error,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

class _EditPhoneSheet extends StatefulWidget {
  const _EditPhoneSheet();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _EditPhoneSheet(),
    );
  }

  @override
  State<_EditPhoneSheet> createState() => _EditPhoneSheetState();
}

class _EditPhoneSheetState extends State<_EditPhoneSheet> {
  final _controller = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  static String? _normalize(String raw) {
    var d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('252')) d = d.substring(3);
    d = d.replaceFirst(RegExp(r'^0+'), '');
    return RegExp(r'^[679]\d{8}$').hasMatch(d) ? d : null;
  }

  Future<void> _save() async {
    final user = context.read<UserProvider>();
    final phone = _normalize(_controller.text);

    if (phone == null) {
      setState(() => _error = 'Enter a valid number, e.g. 61xxxxxxx');
      return;
    }

    final ok = await _confirm(
      context,
      title: 'Link this number?',
      message:
          '+252 $phone will be linked to your account and used for '
          "WAAFI payments.\n\nIt can't be changed later.",
    );
    if (!ok || !mounted) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final data = await _postOnce('user/phone', {'phone': phone});
      await user.setPhone('${data?['phone'] ?? phone}');

      if (!mounted) return;
      Navigator.pop(context);
      AppToast.success(
        context,
        'Phone number linked',
        description: '+252 $phone',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return _OnceSheetLayout(
      title: 'Phone number',
      description:
          'Your EVC Plus, ZAAD or SAHAL number for WAAFI payments. '
          'You can set it only once.',
      saving: _saving,
      buttonLabel: 'Save number',
      onSave: _save,
      field: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.phone,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ]')),
          LengthLimitingTextInputFormatter(15),
        ],
        onSubmitted: (_) => _save(),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        style: TextStyle(
          color: text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
        decoration: InputDecoration(
          labelText: 'Phone number',
          hintText: '61xxxxxxx',
          prefixText: '+252 ',
          errorText: _error,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}

// =====================================================================
// Tiles
// =====================================================================

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showArrow;

  const _SettingsTile({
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
    final isDarkMode = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color:
                    iconColor?.withValues(alpha: 0.12) ??
                    (isDarkMode
                        ? Colors.white.withValues(alpha: 0.05)
                        : Colors.black.withValues(alpha: 0.04)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color:
                    iconColor ??
                    theme.colorScheme.onSurface.withValues(alpha: 0.7),
                size: 20,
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
                      fontSize: 15,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ],
              ),
            ),
            if (showArrow)
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final bool busy;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isDarkMode
                  ? Colors.white.withValues(alpha: 0.05)
                  : Colors.black.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              size: 20,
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
                    fontSize: 15,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          if (busy)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else
            Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
