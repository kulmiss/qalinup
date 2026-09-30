import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:ilays_flutter/Providers/user_provider.dart'; // Adjust path if needed
import 'package:ilays_flutter/services/notification_service.dart';
import 'package:ilays_flutter/widgets/custom_app_bar.dart';
import 'package:ilays_flutter/widgets/free_trial_button.dart';
import 'package:provider/provider.dart';

class HomeTopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback? onSearchTap;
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
    // Read the user photo reactively from UserProvider
    final String photoUrl = context.watch<UserProvider>().photo;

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

      // 2. FREE TRIAL & PROFILE PICTURE ON THE FAR RIGHT
      trailing: [
        // Reusable Free Trial Button
        FreeTrialButton(onTap: onFreeTrialTap, height: 50.0),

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
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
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
                          width: 50,
                          height: 50,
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
                          errorWidget: (context, url, error) => const Icon(
                            Icons.person_rounded,
                            size: 30,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(
                          Icons.person_rounded,
                          size: 30,
                          color: Colors.white,
                        ),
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
