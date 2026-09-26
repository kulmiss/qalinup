import 'package:flutter/material.dart';
import 'package:ilays_flutter/widgets/custom_app_bar.dart';
import 'package:ilays_flutter/widgets/free_trial_button.dart';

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
    return CustomAppBar(
      customHeight: 70.0,
      // 1. SEARCH BUTTON ON THE ABSOLUTE FAR LEFT
      leading: Center(
        child: AppBarCircularButton(
          dim: 0.1,
          icon: Icons.search_rounded,
          iconSize: 30,
          size: 50,
          onPressed:
              onSearchTap ??
              () {

              },
          tooltip: 'Search',
        ),
      ),

      // No title needed
      title: null,

      // 2. FREE TRIAL & PROFILE PICTURE ON THE FAR RIGHT
      trailing: [
        // Reusable Free Trial Button
        FreeTrialButton(onTap: onFreeTrialTap, height: 50.0, ),

        const SizedBox(width: 8),

        // Profile Picture (Far Right)
        Center(
          child: GestureDetector(
            onTap:
                onProfileTap ??
                () {

                },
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
              child: const CircleAvatar(
                radius: 17,
                backgroundColor: Colors.transparent,
                child: Icon(
                  Icons.person_rounded,
                  size: 35,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70.0 + 16.0); // matches height + vertical padding
}
