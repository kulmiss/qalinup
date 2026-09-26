import 'package:flutter/material.dart';

class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Divider line at the top of the nav bar
        Divider(
          height: 1,
          thickness: 1,
          color: isDarkMode
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.1),
        ),
        NavigationBarTheme(
          data: NavigationBarThemeData(
            // Removed the yellow background indicator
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
            onDestinationSelected: onDestinationSelected,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_rounded),
                selectedIcon: Icon(Icons.home_rounded),
                label: '',
              ),
              NavigationDestination(
                icon: Icon(Icons.add_circle_rounded),
                selectedIcon: Icon(Icons.add_circle_rounded),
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
    );
  }
}