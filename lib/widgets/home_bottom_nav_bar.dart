import 'package:flutter/material.dart';

import '../Utils/app_routes.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  void _showAddBottomSheet(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      // Forces it above Scaffold & BottomNavigationBar
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 20.0,
              horizontal: 16.0,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),

                // Flashcard Set Button
                _buildActionButton(
                  context: context,
                  isDarkMode: isDarkMode,
                  icon: Icons.style_rounded,
                  title: 'Flashcard Set',
                  onTap: () {
                    Navigator.pop(
                      context,
                    ); // Close the bottom sheet or drawer first
                    Navigator.pushNamed(context, AppRoutes.createSet);
                  },
                ),

                const SizedBox(height: 12),

                // Post Button
                _buildActionButton(
                  context: context,
                  isDarkMode: isDarkMode,
                  icon: Icons.post_add_rounded,
                  title: 'Post',
                  onTap: () {
                    Navigator.pop(
                      context,
                    ); // Close the bottom sheet or drawer first
                    Navigator.pushNamed(context, AppRoutes.createPost);

                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper widget to create a consistent, styled clickable button card without borders
  Widget _buildActionButton({
    required BuildContext context,
    required bool isDarkMode,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: isDarkMode
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.grey.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            // Border removed here
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.amber, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      top: false,
      bottom: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(
            height: 1,
            thickness: 1,
            color: isDarkMode
                ? Colors.white.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.1),
          ),
          NavigationBarTheme(
            data: NavigationBarThemeData(
              indicatorColor: Colors.transparent,
              iconTheme: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const IconThemeData(color: Colors.amber, size: 34);
                }
                return const IconThemeData(color: Colors.grey, size: 30);
              }),
              labelTextStyle: WidgetStateProperty.all(
                const TextStyle(fontSize: 0, color: Colors.transparent),
              ),
            ),
            child: NavigationBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedIndex: currentIndex,
              onDestinationSelected: (index) {
                if (index == 1) {
                  _showAddBottomSheet(context);
                } else {
                  onDestinationSelected(index);
                }
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_rounded),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: '',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline_rounded),
                  selectedIcon: Icon(Icons.add_circle_outline_rounded),
                  label: '',
                ),
                NavigationDestination(
                  icon: Icon(Icons.folder_rounded),
                  selectedIcon: Icon(Icons.folder_rounded),
                  label: '',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
