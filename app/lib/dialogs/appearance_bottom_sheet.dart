import 'package:flutter/material.dart';

import '../Utils/constants.dart';
import '../l10n/l10n.dart';
import '../Utils/app_theme.dart';

class AppearanceBottomSheet extends StatefulWidget {
  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onModeSelected;

  const AppearanceBottomSheet({
    super.key,
    required this.currentMode,
    required this.onModeSelected,
  });

  /// Helper to show the sheet
  static Future<void> show(
    BuildContext context, {
    required ThemeMode currentMode,
    required ValueChanged<ThemeMode> onModeSelected,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => AppearanceBottomSheet(
        currentMode: currentMode,
        onModeSelected: onModeSelected,
      ),
    );
  }

  @override
  State<AppearanceBottomSheet> createState() => _AppearanceBottomSheetState();
}

class _AppearanceBottomSheetState extends State<AppearanceBottomSheet> {
  late ThemeMode _selectedMode;

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.currentMode;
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
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SingleChildScrollView(child: Column(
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
            const SizedBox(height: 20),

            // Title
            Row(
              children: [
                Icon(Icons.palette_outlined, color: AppTheme.accentText(context)),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    tr('Appearance'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                trf('Choose how {0} looks on your device', [Constants.appNameStill]),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
            const SizedBox(height: 24),

            _ThemeOption(
              icon: Icons.light_mode_rounded,
              label: tr('Light'),
              subtitle: tr('Always use light theme'),
              selected: _selectedMode == ThemeMode.light,
              onTap: () => _select(ThemeMode.light),
            ),
            const SizedBox(height: 10),
            _ThemeOption(
              icon: Icons.dark_mode_rounded,
              label: tr('Dark'),
              subtitle: tr('Always use dark theme'),
              selected: _selectedMode == ThemeMode.dark,
              onTap: () => _select(ThemeMode.dark),
            ),
            const SizedBox(height: 10),
            _ThemeOption(
              icon: Icons.brightness_auto_rounded,
              label: tr('System'),
              subtitle: tr('Match device settings'),
              selected: _selectedMode == ThemeMode.system,
              onTap: () => _select(ThemeMode.system),
            ),
          ],
        )),
      ),
    );
  }

  void _select(ThemeMode mode) {
    setState(() => _selectedMode = mode);
    widget.onModeSelected(mode);
  }
}

class _ThemeOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: selected
          ? theme.colorScheme.primary.withValues(alpha: 0.12)
          : theme.colorScheme.onSurface.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primary.withValues(alpha: 0.15)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: selected
                      ? AppTheme.accentText(context)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: selected
                            ? AppTheme.accentText(context)
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.55,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: AppTheme.accentText(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
