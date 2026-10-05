import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ilays_flutter/Providers/user_provider.dart';
import 'package:ilays_flutter/Utils/app_toast.dart';
import 'package:ilays_flutter/services/notification_service.dart';
import 'package:ilays_flutter/widgets/custom_app_bar.dart';
import 'package:ilays_flutter/widgets/free_trial_button.dart';
import 'package:ilays_flutter/widgets/premium_avatar_frame.dart';
import 'package:provider/provider.dart';

class HomeTopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSearchTap;

  /// Defaults to opening the Premium screen.
  final VoidCallback? onFreeTrialTap;
  final VoidCallback? onProfileTap;

  const HomeTopNavBar({
    super.key,
    this.onSearchTap,
    this.onFreeTrialTap,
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
          tooltip: 'Search',
        ),
      ),

      // No title needed
      title: null,

      // 2. FREE TRIAL / PRO BADGE & PROFILE PICTURE ON THE FAR RIGHT
      trailing: [
        isPremium
            ? _ProBadge(
          onTap: () => AppToast.premium(context, until: user.premiumUntil),
        )
            : FreeTrialButton(onTap: onFreeTrialTap, height: 50.0),

        const SizedBox(width: 8),

        // Profile Picture (Far Right) — red dot when there are unread
        // notifications (they live on the Profile page).
        Center(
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
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70.0 + 16.0);
}

/// Gold gradient "PRO" pill shown instead of the Free trial button.
class _ProBadge extends StatelessWidget {
  final VoidCallback onTap;

  const _ProBadge({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(38);

    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            colors: [Color(0xFFFFE082), Color(0xFFFFB300), Color(0xFFFF8F00)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFFB300).withValues(alpha: 0.35),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.workspace_premium_rounded,
                    size: 20,
                    color: Color(0xFF191C32),
                  ),
                  SizedBox(width: 4),
                  Text(
                    'PRO',
                    style: TextStyle(
                      color: Color(0xFF191C32),
                      fontWeight: FontWeight.w900,
                      fontSize: 15,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}