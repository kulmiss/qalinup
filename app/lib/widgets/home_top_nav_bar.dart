import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/services/notification_service.dart';
import 'package:ilays_flutter/widgets/custom_app_bar.dart';
import 'package:ilays_flutter/widgets/plus_buttons.dart';
import 'package:ilays_flutter/widgets/premium_avatar_frame.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import 'auto_text.dart';

class HomeTopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSearchTap;

  /// Defaults to opening the Premium screen.
  final VoidCallback? onGetPlusTap;
  final VoidCallback? onProfileTap;

  const HomeTopNavBar({
    super.key,
    this.onSearchTap,
    this.onGetPlusTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    // Read the user reactively from UserProvider
    final user = context.watch<UserProvider>();
    final String photoUrl = user.photo;
    final bool isPremium = user.isPremium;

    // Premium: smaller photo so photo + gold ring stays ~40px.
    final double size = isPremium ? 32 : 40;
    final double iconSize = isPremium ? 20 : 24;

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: isPremium
            ? null
            : Border.all(
          color: Colors.white.withValues(alpha: 0.2),
          width: 1.5,
        ),
        color: const Color(0xFF191C32),
      ),
      child: ClipOval(
        child: photoUrl.isNotEmpty
            ? CachedNetworkImage(
          imageUrl: photoUrl,
          fit: BoxFit.cover,
          width: size,
          height: size,
          placeholder: (context, url) => const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
          ),
          errorWidget: (context, url, error) => Icon(
            Icons.person_rounded,
            size: iconSize,
            color: Colors.white,
          ),
        )
            : Icon(Icons.person_rounded, size: iconSize, color: Colors.white),
      ),
    );

    return CustomAppBar(
      customHeight: 56.0,
      // 1. SEARCH BOX: TAKES THE FREE SPACE ON THE LEFT
      leading: Expanded(child: _SearchBox(onTap: onSearchTap ?? () {})),

      // 2. GET PLUS / PLUS BADGE & PROFILE PICTURE ON THE FAR RIGHT
      trailing: [
        isPremium
            ? const PlusBadge()
            : GetPlusButton(onTap: onGetPlusTap),

        const SizedBox(width: 8),

        // Profile Picture (Far Right) — red dot when there are unread
        // notifications (they live on the Profile page).
        Center(
          child: Semantics(
            button: true,
            label: tr('Profile'),
            child: GestureDetector(
              onTap: onProfileTap ?? () {},
              child: ValueListenableBuilder<int>(
                valueListenable: NotificationService.unread,
                builder: (_, unread, child) => Badge(
                  isLabelVisible: unread > 0,
                  smallSize: 10,
                  backgroundColor: const Color(0xFFFF4D67),
                  offset: const Offset(-2, 2),
                  child: child,
                ),
                // Gold ring for premium; crown hidden (too small here,
                // and the corner is used by the notification dot).
                child: PremiumAvatarFrame(
                  isPremium: isPremium,
                  size: size,
                  showBadge: false,
                  child: avatar,
                ),
              ),
              ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(56.0 + 8.0);
}

/// Looks like a search field; a tap opens the search screen.
class _SearchBox extends StatelessWidget {
  final VoidCallback onTap;

  const _SearchBox({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.textTheme.bodyMedium?.color ?? theme.colorScheme.onSurface;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Semantics(
        button: true,
        child: Material(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 40,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, size: 20, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: AutoText(
                        tr('Search'),
                        style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
