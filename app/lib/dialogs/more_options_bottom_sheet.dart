import 'package:flutter/material.dart';
import 'appearance_bottom_sheet.dart';
import '../l10n/l10n.dart';
import '../Utils/app_theme.dart';

class MoreOptionsBottomSheet extends StatelessWidget {
  final ThemeMode currentThemeMode;
  final ValueChanged<ThemeMode> onThemeModeSelected;

  const MoreOptionsBottomSheet({
    super.key,
    required this.currentThemeMode,
    required this.onThemeModeSelected,
  });

  /// Helper to show the sheet
  static Future<void> show(
      BuildContext context, {
        required ThemeMode currentThemeMode,
        required ValueChanged<ThemeMode> onThemeModeSelected,
      }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => MoreOptionsBottomSheet(
        currentThemeMode: currentThemeMode,
        onThemeModeSelected: onThemeModeSelected,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 16),

              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.palette_outlined,
                    color: AppTheme.accentText(context),
                  ),
                ),
                title: Text(
                  tr('Appearance'),
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(tr('Light, Dark or System')),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.pop(context);
                  AppearanceBottomSheet.show(
                    context,
                    currentMode: currentThemeMode,
                    onModeSelected: onThemeModeSelected,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
