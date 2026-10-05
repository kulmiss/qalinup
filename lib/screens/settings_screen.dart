import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../Providers/user_provider.dart';
import '../Utils/app_toast.dart';
import '../dialogs/appearance_bottom_sheet.dart';
import '../main.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/subscription_promo_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Mock settings toggles
  bool _pushNotifications = true;
  bool _soundEffects = false;
  bool _biometricLogin = true;

  // Real version and build number states
  String _version = '';
  String _buildNumber = '';
  bool _isLoadingVersion = true;

  @override
  void initState() {
    super.initState();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    try {
      final info = await PackageInfo.fromPlatform();
      setState(() {
        _version = info.version; // e.g. "1.2.4"
        _buildNumber = info.buildNumber; // e.g. "42"
        _isLoadingVersion = false;
      });
    } catch (e) {
      setState(() {
        _version = '1.0.0';
        _buildNumber = '1';
        _isLoadingVersion = false;
      });
    }
  }

  // Helper string representation for the subtitle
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
            // --- SUBSCRIPTION PROMO WIDGET ---
            SubscriptionPromoCard(appName: Constants.appNameStill),

            const SizedBox(height: 32),

            // --- ACCOUNT SECTION ---
            _buildSectionHeader(context, 'Account'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                // Name (can be changed once)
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

                // Phone (can be set once)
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

                // Email (from Google)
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
              ],
            ),

            const SizedBox(height: 32),

            // --- PREFERENCES SECTION ---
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
                  subtitle: 'Receive updates and reminders',
                  value: _pushNotifications,
                  onChanged: (val) => setState(() => _pushNotifications = val),
                ),
                _buildDivider(isDarkMode),
                _SettingsSwitchTile(
                  icon: Icons.volume_up_outlined,
                  title: 'Sound Effects',
                  subtitle: 'Play audio feedback on actions',
                  value: _soundEffects,
                  onChanged: (val) => setState(() => _soundEffects = val),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- SECURITY SECTION ---
            _buildSectionHeader(context, 'Security'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsSwitchTile(
                  icon: Icons.fingerprint_rounded,
                  title: 'Biometric Unlock',
                  subtitle: 'Use FaceID or Fingerprint',
                  value: _biometricLogin,
                  onChanged: (val) => setState(() => _biometricLogin = val),
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.security_rounded,
                  title: 'Privacy & Data',
                  subtitle: 'Manage your data permissions',
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 32),

            // --- ABOUT & SUPPORT ---
            _buildSectionHeader(context, 'About & Support'),
            const SizedBox(height: 12),
            _buildSettingsCard(
              isDarkMode: isDarkMode,
              children: [
                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & FAQ',
                  subtitle: 'Get answers to common questions',
                  onTap: () {},
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  subtitle: 'Read our legal agreements',
                  onTap: () {},
                ),
                _buildDivider(isDarkMode),
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: 'App Version',
                  subtitle: _isLoadingVersion
                      ? 'Loading...'
                      : 'v$_version (Build $_buildNumber)',
                  showArrow: false,
                  onTap: () {},
                ),
              ],
            ),

            const SizedBox(height: 40),

            // --- LOGOUT BUTTON (Filled Red) ---
            SizedBox(
              width: double.infinity,
              height: 60.0,
              child: ElevatedButton(
                onPressed: () {
                  // Handle logout
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Log Out',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // --- ACTUAL APP ICON & REAL VERSION FOOTER ---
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
// Shared helpers for the one-time sheets
// =====================================================================

/// Calls POST [path] and throws the server's message on {status: false}.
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

/// "This can't be undone" confirmation. Returns true on confirm.
Future<bool> _confirmOnce(
  BuildContext context, {
  required String title,
  required String message,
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
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Sheet layout shared by name and phone.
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

// =====================================================================
// One-time name change sheet
// =====================================================================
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

    final ok = await _confirmOnce(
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

// =====================================================================
// One-time phone sheet (same number is used for WAAFI payments)
// =====================================================================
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

  /// "061 512 3456" or "+252615123456" -> "615123456", or null if invalid.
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

    final ok = await _confirmOnce(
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

// Reusable Navigation Tile
class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showArrow;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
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

// Reusable Toggle Switch Tile
class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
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
          Switch.adaptive(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}
