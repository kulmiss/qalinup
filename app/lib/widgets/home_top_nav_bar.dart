import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:ilays_flutter/services/notification_service.dart';
import 'package:ilays_flutter/widgets/custom_app_bar.dart';
import 'package:ilays_flutter/widgets/plus_buttons.dart';
import 'package:ilays_flutter/widgets/premium_avatar_frame.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';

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

    // Premium: smaller photo so photo + gold ring stays ~50px.
    final double size = isPremium ? 40 : 50;
    final double iconSize = isPremium ? 24 : 30;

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
      customHeight: 70.0,
      // 1. SEARCH BUTTON ON THE ABSOLUTE FAR LEFT
      leading: Center(
        child: AppBarCircularButton(
          dim: 0.1,
          icon: Icons.search_rounded,
          iconSize: 30,
          size: 50,
          onPressed: onSearchTap ?? () {},
          tooltip: tr('Search'),
        ),
      ),

      // No title needed
      title: null,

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
                  smallSize: 12,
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
  Size get preferredSize => const Size.fromHeight(70.0 + 16.0);
}
