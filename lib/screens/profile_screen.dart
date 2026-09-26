import 'package:flutter/material.dart';

import '../Utils/app_routes.dart';
import '../widgets/achievements_section.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/free_trial_button.dart';

class ProfileScreen extends StatelessWidget {
  // If you manage theme state higher up, you can accept them as parameters here.
  // For now, we will handle passing arguments to the settings route.
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CustomAppBar(
        customHeight: 70.0,
        showBackButton: true,
        title: const Text('Profile'),
        trailing: [
          FreeTrialButton(
            onTap: () {
              // Handle free trial tap
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Center top profile info
            Center(
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  // 1. Profile Picture Avatar
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isDarkMode
                            ? Colors.white.withValues(alpha: 0.2)
                            : Colors.black.withValues(alpha: 0.1),
                        width: 2.0,
                      ),
                      color: const Color(0xFF191C32),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.person_rounded,
                        size: 50,
                        color: Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // 2. Email Address
                  Text(
                    'user@example.com',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),

            // 3. Very Big Vertical Action Buttons
            _ProfileActionButton(
              icon: Icons.settings_outlined,
              label: 'Your Settings',
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.settings);
              },
            ),
            const SizedBox(height: 16),
            _ProfileActionButton(
              icon: Icons.notifications_outlined,
              label: 'Activity',
              onTap: () {},
            ),

            const SizedBox(height: 40),

            // 4. Clean modular Achievements Section
            const AchievementsSection(),
          ],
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

  const _ProfileActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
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
      height: 75.0,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: BorderSide(color: borderColor, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          foregroundColor: foregroundColor,
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: iconColor),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 18,
                color: foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
