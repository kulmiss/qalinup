import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ilays_flutter/providers/user_provider.dart';
import 'package:provider/provider.dart';

import '../Utils/app_routes.dart';
import '../Utils/constants.dart';
import '../l10n/l10n.dart';
import 'auto_text.dart';
import '../Utils/app_theme.dart';

const _gold = Color(0xFFFFCD1F);
const _goldDeep = Color(0xFFB7791F); // readable gold on light backgrounds
const _navy = Color(0xFF0A092D);

/// "Get Plus" pill for free users. Opens the Premium screen.
class GetPlusButton extends StatelessWidget {
  /// Defaults to opening the Premium screen.
  final VoidCallback? onTap;
  final double height;
  final double fontSize;

  /// Null = "Get Plus" in the user's language.
  final String? text;

  const GetPlusButton({
    super.key,
    this.onTap,
    this.height = 40.0,
    this.fontSize = 15.0,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height / 2);

    return Center(
      child: Material(
        color: _gold,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            HapticFeedback.selectionClick();
            (onTap ?? () => AppRoutes.openPremium(context))();
          },
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      size: fontSize + 2,
                      color: _navy,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      text ?? tr('Get Plus'),
                      style: TextStyle(
                        color: _navy,
                        fontWeight: FontWeight.w800,
                        fontSize: fontSize,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Quiet "Plus" pill for premium users. Opens the membership sheet.
class PlusBadge extends StatelessWidget {
  final double height;

  const PlusBadge({super.key, this.height = 40.0});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final fg = dark ? _gold : _goldDeep;
    final radius = BorderRadius.circular(height / 2);

    return Center(
      child: Material(
        color: _gold.withValues(alpha: dark ? 0.12 : 0.16),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: fg.withValues(alpha: 0.45)),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: () => PlusMembershipSheet.show(context),
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.workspace_premium_rounded, size: 18, color: fg),
                    const SizedBox(width: 6),
                    Text(
                      tr('Plus'),
                      style: TextStyle(
                        color: fg,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet showing the member's Ilays Plus status.
class PlusMembershipSheet extends StatelessWidget {
  const PlusMembershipSheet({super.key});

  static Future<void> show(BuildContext context) async {
    HapticFeedback.selectionClick();
    final choice = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      // Lets the sheet grow past half the screen (Somali text is longer).
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const PlusMembershipSheet(),
    );
    if (!context.mounted) return;
    if (choice == 'extend') AppRoutes.openPremium(context);
    if (choice == 'manage') AppRoutes.openSubscription(context);
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String _date(DateTime d) => AppLang.isSomali
      ? '${d.day}/${d.month}/${d.year}'
      : '${d.day} ${_months[d.month - 1]} ${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final fg = dark ? _gold : _goldDeep;
    final subtext = scheme.onSurface.withValues(alpha: 0.6);

    final until = context.watch<UserProvider>().premiumUntil?.toLocal();
    final daysLeft = until == null
        ? 0
        : (until.difference(DateTime.now()).inHours / 24).ceil().clamp(0, 9999);

    // Scrolls on small phones instead of overflowing.
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ---- Header ----
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: _gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(Icons.workspace_premium_rounded, color: fg, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trf('{0} Plus', [Constants.appNameStill]),
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2EBD6B),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            tr('Active membership'),
                            style: TextStyle(color: subtext, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ---- Status ----
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: scheme.onSurface.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: tr('Active until'),
                    value: until == null ? '—' : _date(until),
                  ),
                ),
                Container(
                  width: 1,
                  height: 36,
                  color: scheme.onSurface.withValues(alpha: 0.1),
                ),
                Expanded(
                  child: _Stat(
                    label: tr('Days left'),
                    value: '$daysLeft',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // ---- Perks ----
          _Perk(Icons.block_rounded, tr('No ads, anywhere in the app')),
          _Perk(Icons.sports_esports_rounded, tr('Unlimited plays of every study game')),
          _Perk(Icons.military_tech_rounded, tr('Plus-only badges on your profile')),
          const SizedBox(height: 20),

          // ---- Actions ----
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: () => Navigator.pop(context, 'extend'),
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: AutoText(
                tr('Extend membership'),
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            tr('Extra time is added on top of your remaining days.'),
            textAlign: TextAlign.center,
            style: TextStyle(color: subtext, fontSize: 12.5),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => Navigator.pop(context, 'manage'),
            icon: const Icon(Icons.receipt_long_rounded, size: 20),
            label: Text(tr('Payments and receipts')),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            color: scheme.onSurface.withValues(alpha: 0.6),
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}

class _Perk extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Perk(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 20, color: AppTheme.accentText(context)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Icon(icon, size: 18, color: scheme.onSurface.withValues(alpha: 0.35)),
        ],
      ),
    );
  }
}
