import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilays_flutter/Utils/app_toast.dart';
import 'package:ilays_flutter/Utils/constants.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ilays_flutter/providers/user_provider.dart'; // Adjust path if needed
import 'package:ilays_flutter/Utils/app_routes.dart';
import 'package:ilays_flutter/services/config_service.dart';
import 'package:ilays_flutter/services/notification_service.dart';
import 'package:ilays_flutter/widgets/achievements_section.dart';
import 'package:ilays_flutter/widgets/custom_app_bar.dart';
import 'package:ilays_flutter/widgets/plus_buttons.dart';
import 'package:ilays_flutter/widgets/plus_tick.dart';
import 'package:ilays_flutter/widgets/avatar_picker_sheet.dart';
import 'package:ilays_flutter/widgets/premium_avatar_frame.dart';
import 'package:provider/provider.dart';
import '../../l10n/l10n.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  /// Opens the share sheet with the user's public profile link.
  Future<void> _shareProfile(BuildContext buttonContext) async {
    final user = buttonContext.read<UserProvider>();
    final link = user.id > 0
        ? '${Constants.baseUrl}/u/${user.id}'
        : Constants.baseUrl;
    final text = trf('Study with me on {0}! Check out my flashcard sets:\n{1}', [Constants.appNameStill, link]);

    // iPad needs to know where the share popover should point.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;

    try {
      await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: '${user.name.isEmpty ? 'Me' : user.name} on ${Constants.appNameStill}',
          sharePositionOrigin: origin,
        ),
      );
    } catch (_) {
      // Fallback: copy the link.
      await Clipboard.setData(ClipboardData(text: link));
      if (buttonContext.mounted) {
        AppToast.info(buttonContext, tr('Link copied'));
      }
    }
  }

  /// "Your sets & posts", or just one of them if the other is turned off.
  static String _contentLabel() {
    if (!ConfigService.postsEnabled) return tr('Your flashcard sets');
    if (!ConfigService.setsEnabled) return tr('Your posts');
    return tr('Your sets & posts');
  }

  Future<void> _openNotifications(BuildContext context) async {
    await AppRoutes.openNotifications(context);
    NotificationService.refreshUnread();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // Watch user data reactively from UserProvider
    final userProvider = context.watch<UserProvider>();
    final String photoUrl = userProvider.photo;
    final String name = userProvider.name;
    final bool isPremium = userProvider.isPremium;

    final avatar = Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // The gold frame replaces this border for premium users.
        border: isPremium
            ? null
            : Border.all(
                color: isDarkMode
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.1),
                width: 2.0,
              ),
        color: const Color(0xFF191C32),
      ),
      child: ClipOval(
        child: photoUrl.isNotEmpty
            ? CachedNetworkImage(
                imageUrl: photoUrl,
                fit: BoxFit.cover,
                width: 90,
                height: 90,
                placeholder: (context, url) => const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => const Icon(
                  Icons.person_rounded,
                  size: 50,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.person_rounded, size: 50, color: Colors.white),
      ),
    );

    return Scaffold(
      appBar: CustomAppBar(
        customHeight: 70.0,
        showBackButton: true,
        title: Text(tr('Profile')),
        trailing: [
          isPremium ? const PlusBadge() : const GetPlusButton(),
          const SizedBox(width: 6),
          // Share profile with friends
          Builder(
            builder: (btnCtx) => AppBarCircularButton(
              icon: Icons.ios_share_rounded,
              iconSize: 20,
              tooltip: tr('Share profile'),
              onPressed: () => _shareProfile(btnCtx),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false, // app bar already handles the top inset
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Center top profile info
              Center(
                child: Column(
                  children: [
                    const SizedBox(height: 10),

                    // 1. Profile picture (gold frame for premium)
                    // Tap to pick a new avatar.
                    Semantics(
                      button: true,
                      label: tr('Change image'),
                      child: GestureDetector(
                        onTap: () => AvatarPickerSheet.show(context),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            PremiumAvatarFrame(
                              isPremium: isPremium,
                              size: 90,
                              showBadge: false,
                              child: avatar,
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: theme.scaffoldBackgroundColor,
                                    width: 2.5,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.edit_rounded,
                                  size: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 2. Name (if available)
                    if (name.isNotEmpty) ...[
                      NameWithTick(
                        name,
                        isPremium: isPremium,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],

                    const SizedBox(height: 32),
                  ],
                ),
              ),

              // 4. Very Big Vertical Action Buttons
              _ProfileActionButton(
                icon: Icons.settings_outlined,
                label: tr('Your Settings'),
                onTap: () {
                  AppRoutes.openSettings(context);
                },
              ),
              const SizedBox(height: 16),

              // Notifications — shows the unread count
              ValueListenableBuilder<int>(
                valueListenable: NotificationService.unread,
                builder: (_, unread, _) => _ProfileActionButton(
                  icon: unread > 0
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_outlined,
                  label: tr('Notifications'),
                  badge: unread,
                  onTap: () => _openNotifications(context),
                ),
              ),

              // Your sets and posts: opens your full profile page.
              if (userProvider.id > 0 &&
                  (ConfigService.setsEnabled || ConfigService.postsEnabled)) ...[
                const SizedBox(height: 16),
                _ProfileActionButton(
                  icon: Icons.collections_bookmark_outlined,
                  label: _contentLabel(),
                  onTap: () => AppRoutes.openUserProfile(
                    context,
                    userId: userProvider.id,
                  ),
                ),
              ],

              if (ConfigService.setsEnabled) ...[
                const SizedBox(height: 16),
                _ProfileActionButton(
                  icon: Icons.school_outlined,
                  label: tr('Classes'),
                  onTap: () => AppRoutes.openClasses(context),
                ),
              ],

              const SizedBox(height: 40),

              // 5. Clean modular Achievements Section
              const AchievementsSection(),
            ],
          ),
        ),
      ),
    );
  }
}

// Very big, dimmer vertical button helper
class _ProfileActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Red count pill on the right; hidden when 0.
  final int badge;

  const _ProfileActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    final borderColor = isDarkMode
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.08);

    final foregroundColor = theme.colorScheme.onSurface.withValues(alpha: 0.8);
    final iconColor = theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return SizedBox(
      width: double.infinity,
      height: 56.0,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          foregroundColor: foregroundColor,
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: iconColor),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: foregroundColor,
                ),
              ),
            ),
            if (badge > 0)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF4D67),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badge > 99 ? '99+' : '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
