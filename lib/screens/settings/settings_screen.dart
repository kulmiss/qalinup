import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hive/hive.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../dialogs/appearance_bottom_sheet.dart';
import '../../dialogs/logout_dialog.dart';
import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../providers/user_provider.dart';
import '../../services/api_service.dart';
import '../../services/push_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/auto_text.dart';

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

  String _getThemeModeSubtitle(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return tr('Always use light theme');
      case ThemeMode.dark:
        return tr('Always use dark theme');
      case ThemeMode.system:
        return tr('Match device settings');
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
          on ? tr('Notifications on') : tr('Notifications off'),
          description: on
              ? tr("You'll get likes, reminders and updates.")
              : tr("You won't get push notifications on this phone."),
        );
      case PushToggleResult.blocked:
        AppToast.info(
          context,
          tr('Notifications are blocked'),
          description: trf('Allow notifications for {0} in your phone settings.', [Constants.appNameStill]),
        );
      case PushToggleResult.failed:
        AppToast.info(
          context,
          tr("Couldn't change notifications"),
          description: tr('Check your connection and try again.'),
        );
    }
  }

  // =====================================================================
  // Storage
  // =====================================================================
  /// English / Soomaali picker.
  void _showLanguageSheet(BuildContext context) {
    final theme = Theme.of(context);
    Widget option(String code, String label) {
      final selected = AppLang.code == code;
      return ListTile(
        title: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: selected ? _blue : theme.colorScheme.onSurface,
          ),
        ),
        trailing: selected
            ? const Icon(Icons.check_circle_rounded, color: _blue)
            : null,
        onTap: () {
          Navigator.pop(context);
          if (!selected) MyApp.of(context)?.setLanguage(code);
        },
      );
    }

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  tr('Choose your language'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              option('en', 'English'),
              option('so', 'Soomaali'),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _clearCache() async {
    final ok = await _confirm(
      context,
      title: tr('Clear cache?'),
      message:
          tr('Saved pages and images will be removed and downloaded again when needed. Your sets, posts and progress are not affected.'),
      confirmLabel: tr('Clear'),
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
    AppToast.success(context, tr('Cache cleared'));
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
    AppRoutes.goLogin(context);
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
        tr("Couldn't delete your account"),
        description: e is ApiException ? e.message : tr('Please try again.'),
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
      tr('Account deleted'),
      description: tr('Your account and everything in it are gone.'),
    );
    await _endSession();
  }

  // =====================================================================
  // UI
  // =====================================================================
  static const _blue = Color(0xFF4255FF);
  static const _green = Color(0xFF18AE79);
  static const _orange = Color(0xFFFF8A00);
  static const _gold = Color(0xFFFFB300);
  static const _purple = Color(0xFF8B5CF6);
  static const _pink = Color(0xFFEC4899);
  static const _teal = Color(0xFF14B8A6);
  static const _indigo = Color(0xFF6366F1);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final user = context.watch<UserProvider>();
    final hasPhone = user.phone.isNotEmpty;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.4);

    return Scaffold(
      appBar: CustomAppBar(
        customHeight: 70.0,
        showBackButton: true,
        title: Text(tr('Settings')),
        trailing: const [],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            // --- ACCOUNT ---
            _buildSectionHeader(context, tr('Account')),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.person_rounded,
                  iconColor: _blue,
                  title: tr('Name'),
                  subtitle: user.name.isEmpty ? tr('Add your name') : user.name,
                  showArrow: user.canChangeName,
                  onTap: () {
                    if (user.canChangeName) {
                      _EditNameSheet.show(context);
                    } else {
                      AppToast.info(
                        context,
                        tr('Name already changed'),
                        description: tr('You can change your name only once.'),
                      );
                    }
                  },
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.phone_rounded,
                  iconColor: _green,
                  title: tr('Phone Number'),
                  subtitle: hasPhone
                      ? '+252 ${user.phone}'
                      : tr('Add your mobile money number'),
                  showArrow: !hasPhone,
                  onTap: () {
                    if (!hasPhone) {
                      _EditPhoneSheet.show(context);
                    } else {
                      AppToast.info(
                        context,
                        tr('Phone number linked'),
                        description: tr("This number is linked to your account and can't be changed."),
                      );
                    }
                  },
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.alternate_email_rounded,
                  iconColor: _orange,
                  title: tr('Email Address'),
                  subtitle: user.email.isEmpty ? '—' : user.email,
                  showArrow: false,
                  onTap: () => AppToast.info(
                    context,
                    tr('Email from Google'),
                    description: tr("Your email comes from your Google account and can't be changed here."),
                  ),
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.workspace_premium_rounded,
                  iconColor: _gold,
                  title: trf('{0} Plus', [Constants.appNameStill]),
                  subtitle: user.isPremium && user.premiumUntil != null
                      ? trf('Active until {0}', [_formatDate(user.premiumUntil!)])
                      : tr('Upgrade for unlimited learning'),
                  onTap: () => AppRoutes.openPremium(context),
                ),
              ],
            ),

            // --- PREFERENCES ---
            _buildSectionHeader(context, tr('Preferences')),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.palette_rounded,
                  iconColor: _purple,
                  title: tr('Appearance'),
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
                _SettingsTile(
                  icon: Icons.translate_rounded,
                  iconColor: _blue,
                  title: tr('Language'),
                  subtitle: AppLang.isSomali ? 'Soomaali' : 'English',
                  onTap: () => _showLanguageSheet(context),
                ),
                _buildDivider(isDarkMode),
                _SettingsSwitchTile(
                  icon: Icons.notifications_rounded,
                  iconColor: _pink,
                  title: tr('Push Notifications'),
                  subtitle: tr('Likes, reminders and updates'),
                  value: _pushNotifications,
                  busy: _pushBusy,
                  onChanged: _togglePush,
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.cleaning_services_rounded,
                  iconColor: _teal,
                  title: tr('Clear cache'),
                  subtitle: _cachedResponses == 0
                      ? tr('Nothing saved right now')
                      : trf('{0} saved pages', [_cachedResponses]),
                  showArrow: false,
                  onTap: _clearCache,
                ),
              ],
            ),

            // --- SUPPORT & ABOUT ---
            _buildSectionHeader(context, tr('Help & Info')),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.support_agent_rounded,
                  iconColor: _indigo,
                  title: tr('Support & About'),
                  subtitle: tr('Help, contact us, legal and app info'),
                  onTap: () => AppRoutes.openSupportAbout(context),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // --- LOGOUT ---
            SizedBox(
              width: double.infinity,
              height: 56.0,
              child: TextButton.icon(
                onPressed: _loggingOut ? null : _logout,
                style: TextButton.styleFrom(
                  backgroundColor: Colors.redAccent.withValues(alpha: 0.1),
                  foregroundColor: Colors.redAccent,
                  disabledForegroundColor:
                      Colors.redAccent.withValues(alpha: 0.5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: _loggingOut
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.redAccent,
                        ),
                      )
                    : const Icon(Icons.logout_rounded, size: 20),
                label: AutoText(
                  tr('Log Out'),
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // --- DELETE ACCOUNT ---
            Center(
              child: TextButton(
                onPressed: _loggingOut ? null : _deleteAccount,
                style: TextButton.styleFrom(foregroundColor: muted),
                child: Text(
                  tr('Delete account'),
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- FOOTER ---
            Center(
              child: Text(
                trf('{0} {1}  ·  Made by Kulmiss', [Constants.appNameStill, _isLoadingVersion ? '' : 'v$_version ($_buildNumber)']),
                style: TextStyle(fontSize: 12, color: muted),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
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
    );
  }

  Widget _buildSettingsCard({
    required bool isDarkMode,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 28),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDarkMode
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.black.withValues(alpha: 0.05),
        ),
        boxShadow: isDarkMode
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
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
      indent: 68,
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
          child: Text(tr('Cancel')),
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
      scrollable: true, // keyboard + longer Somali text on small phones
      // Scrolls instead of overflowing when the keyboard opens.
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      icon: const Icon(
        Icons.warning_amber_rounded,
        color: Colors.redAccent,
        size: 40,
      ),
      title: Text(tr('Delete your account?')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            trf('This permanently deletes your profile, flashcard sets, posts, progress and achievements. Any remaining {0} Plus time is lost. This cannot be undone.', [Constants.appNameStill]),
            style: TextStyle(color: text.withValues(alpha: 0.7), height: 1.4),
          ),
          const SizedBox(height: 16),
          Text(
            tr('Type DELETE to confirm'),
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: tr('DELETE'),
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
          child: Text(tr('Cancel')),
        ),
        FilledButton(
          onPressed: _confirmed ? () => Navigator.pop(context, true) : null,
          style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
          child: Text(tr('Delete forever')),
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
                    borderRadius: BorderRadius.circular(16),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
      setState(() => _error = tr('Your name is too short.'));
      return;
    }
    if (name == user.name) {
      setState(() => _error = tr('This is already your name.'));
      return;
    }

    final ok = await _confirm(
      context,
      title: tr('Change your name?'),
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
      AppToast.success(context, tr('Name updated'), description: name);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppErrors.friendly(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return _OnceSheetLayout(
      title: tr('Your name'),
      description: tr('This is how others see you. You can change it only once.'),
      saving: _saving,
      buttonLabel: tr('Save name'),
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
          labelText: tr('Name'),
          errorText: _error,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
      setState(() => _error = tr('Enter a valid number, e.g. 61xxxxxxx'));
      return;
    }

    final ok = await _confirm(
      context,
      title: tr('Link this number?'),
      message:
          '+252 $phone will be linked to your account and used for '
          "payments.\n\nIt can't be changed later.",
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
        tr('Phone number linked'),
        description: '+252 $phone',
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = AppErrors.friendly(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).colorScheme.onSurface;

    return _OnceSheetLayout(
      title: tr('Phone number'),
      description:
          tr('Your EVC Plus, ZAAD or SAHAL number for payments. You can set it only once.'),
      saving: _saving,
      buttonLabel: tr('Save number'),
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
          labelText: tr('Phone number'),
          hintText: '61xxxxxxx',
          prefixText: '+252 ',
          errorText: _error,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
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
                    maxLines: 2,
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
  final Color? iconColor;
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
    this.iconColor,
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
              color: iconColor?.withValues(alpha: 0.12) ??
                  (isDarkMode
                      ? Colors.white.withValues(alpha: 0.05)
                      : Colors.black.withValues(alpha: 0.04)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor ??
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
