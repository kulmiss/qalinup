import 'package:flutter/material.dart';

import '../Utils/app_routes.dart';
import '../services/config_service.dart';
import 'one_time_hint.dart';
import '../l10n/l10n.dart';

/// Quizlet-style bottom navigation: flat, thin top border, icon + small
/// label, brand blue when selected (white in dark mode), grey otherwise.
class HomeBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;

  const HomeBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  static const _accent = Color(0xFF4255FF);

  // ---------------- "Create" sheet ----------------

  /// Public so other screens (e.g. the library's +) open the same sheet.
  static void showCreateSheet(BuildContext context) {
    // Only one thing can be made: open it straight away, no sheet.
    final posts = ConfigService.postsEnabled;
    final sets = ConfigService.setsEnabled;
    if (!posts && !sets) return;
    if (!posts) {
      AppRoutes.openCreateSet(context);
      return;
    }
    if (!sets) {
      AppRoutes.openCreatePost(context);
      return;
    }

    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      // above the Scaffold & this bar
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: theme.cardTheme.color ?? theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: SingleChildScrollView(child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CreateRow(
                icon: Icons.style_outlined,
                title: tr('Flashcard set'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  AppRoutes.openCreateSet(context);
                },
              ),
              _CreateRow(
                icon: Icons.edit_note_rounded,
                title: tr('Post'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  AppRoutes.openCreatePost(context);
                },
              ),
            ],
          )),
        ),
      ),
    );
  }

  // ---------------- Bar ----------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;

    final bg = theme.scaffoldBackgroundColor;
    final border = dark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);
    final selected = dark ? Colors.white : _accent;
    final idle = dark ? const Color(0xFF8A8FB0) : const Color(0xFF9CA3AF);

    Widget item(int index, IconData icon, String label) {
      final isSel = index == currentIndex && index != 1; // Create never "sticks"

      final cell = Tooltip(
        message: label,
        child: InkResponse(
          onTap: () => index == 1
              ? showCreateSheet(context)
              : onDestinationSelected(index),
          radius: 34,
          highlightColor: Colors.transparent,
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: isSel ? selected : idle),
                const SizedBox(height: 3),
                Flexible(
                  child: FittedBox(
                    child: Text(
                      label,
                      style: TextStyle(
                        color: isSel ? selected : idle,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      // First-time tips: Create first, Library on a later visit.
      return Expanded(
        child: switch (index) {
          1 => OneTimeHint(
            id: 'create',
            message: tr('Tap + to make your first flashcard set'),
            preferBelow: false,
            verticalOffset: 34,
            delay: const Duration(milliseconds: 1500),
            child: cell,
          ),
          2 => OneTimeHint(
            id: 'library',
            after: 'create',
            message: tr('Your sets, saved sets and posts live here'),
            preferBelow: false,
            verticalOffset: 34,
            delay: const Duration(milliseconds: 2500),
            child: cell,
          ),
          _ => cell,
        },
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(top: BorderSide(color: border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              item(0, Icons.home_outlined, tr('Home')),
              item(1, Icons.add, tr('Create')),
              item(2, Icons.folder_copy_outlined, tr('Library')),
            ],
          ),
        ),
      ),
    );
  }
}

/// One row in the Create sheet: icon, title — flat, like Quizlet's.
class _CreateRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _CreateRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Icon(icon, color: scheme.onSurface, size: 26),
      title: Text(
        title,
        style: TextStyle(
          color: scheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}