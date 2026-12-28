import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:toastification/toastification.dart';
import 'constants.dart';
import '../l10n/l10n.dart';

/// App-wide toast helpers.
///
/// Wraps `toastification` but renders a fully custom card instead of the
/// packaged presets, so toasts look like the rest of the app: dark glass,
/// a glowing accent tile, and a hairline progress bar that drains as the
/// toast times out.
class AppToast {
  AppToast._();

  static const Duration _defaultDuration = Duration(seconds: 3);

  // Brand accents — keep in sync with the PVP gradient.
  static const Color _errorColor = Color(0xFFFF4D67);
  static const Color _successColor = Color(0xFF18AE79);
  static const Color _warningColor = Color(0xFFFFB300);
  static const Color _infoColor = Color(0xFF4255FF);

  /// Core entry point. The named helpers below are thin wrappers over this.
  static ToastificationItem? show(
    BuildContext context,
    String title, {
    String? description,
    Color accent = _infoColor,
    IconData icon = Icons.info_outline_rounded,
    Duration duration = _defaultDuration,
    Alignment alignment = Alignment.topCenter,
    VoidCallback? onTap,
  }) {
    if (!context.mounted) return null;

    final fromTop = alignment.y < 0;

    return toastification.showCustom(
      context: context,
      alignment: alignment,
      autoCloseDuration: duration,
      animationDuration: const Duration(milliseconds: 420),
      animationBuilder: (context, animation, alignment, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset(0, fromTop ? -0.55 : 0.55),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      builder: (context, item) => _ToastCard(
        item: item,
        title: title,
        description: description,
        accent: accent,
        icon: icon,
        duration: duration,
        onTap: onTap,
      ),
    );
  }

  static ToastificationItem? error(
    BuildContext context,
    String title, {
    String? description,
    Duration duration = _defaultDuration,
  }) {
    HapticFeedback.mediumImpact();
    return show(
      context,
      title,
      description: description,
      accent: _errorColor,
      icon: Icons.error_outline_rounded,
      duration: duration,
    );
  }

  static ToastificationItem? success(
    BuildContext context,
    String title, {
    String? description,
    Duration duration = _defaultDuration,
  }) {
    HapticFeedback.lightImpact();
    return show(
      context,
      title,
      description: description,
      accent: _successColor,
      icon: Icons.check_circle_outline_rounded,
      duration: duration,
    );
  }

  static ToastificationItem? warning(
    BuildContext context,
    String title, {
    String? description,
    Duration duration = _defaultDuration,
  }) {
    return show(
      context,
      title,
      description: description,
      accent: _warningColor,
      icon: Icons.warning_amber_rounded,
      duration: duration,
    );
  }

  static ToastificationItem? info(
    BuildContext context,
    String title, {
    String? description,
    Duration duration = _defaultDuration,
  }) {
    return show(
      context,
      title,
      description: description,
      accent: _infoColor,
      icon: Icons.info_outline_rounded,
      duration: duration,
    );
  }

  /// Gold "Ilays Plus" toast for premium users.
  static ToastificationItem? premium(
    BuildContext context, {
    DateTime? until,
    Duration duration = const Duration(seconds: 4),
  }) {
    if (!context.mounted) return null;
    HapticFeedback.mediumImpact();

    return toastification.showCustom(
      context: context,
      alignment: Alignment.topCenter,
      autoCloseDuration: duration,
      animationDuration: const Duration(milliseconds: 500),
      animationBuilder: (context, animation, alignment, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            ),
            child: child,
          ),
        );
      },
      builder: (context, item) => _PremiumToastCard(item: item, until: until),
    );
  }

  /// Clears every visible toast. Handy right before a screen transition so
  /// stale messages don't linger over the new route.
  static void dismissAll({bool delayForAnimation = true}) {
    toastification.dismissAll(delayForAnimation: delayForAnimation);
  }
}

/// The card itself: frosted surface, accent-tinted glow, icon tile, and a
/// countdown hairline along the bottom edge.
class _ToastCard extends StatelessWidget {
  final ToastificationItem item;
  final String title;
  final String? description;
  final Color accent;
  final IconData icon;
  final Duration duration;
  final VoidCallback? onTap;

  const _ToastCard({
    required this.item,
    required this.title,
    this.description,
    required this.accent,
    required this.icon,
    required this.duration,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF16162B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF13132A);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.horizontal,
      onDismissed: (_) =>
          toastification.dismissById(item.id, showRemoveAnimation: false),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                onTap?.call();
                toastification.dismissById(item.id);
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: Container(
                    decoration: BoxDecoration(
                      color: surface.withValues(alpha: isDark ? 0.86 : 0.92),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: accent.withValues(alpha: 0.28),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accent.withValues(alpha: 0.22),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(14, 14, 8, 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _iconTile(),
                              const SizedBox(width: 13),
                              Expanded(child: _text(textColor)),
                              const SizedBox(width: 6),
                              _closeButton(textColor),
                            ],
                          ),
                        ),
                        _progressBar(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _iconTile() {
    return Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            accent.withValues(alpha: 0.9),
            accent.withValues(alpha: 0.55),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.35),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: 21, color: Colors.white),
    );
  }

  Widget _text(Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.25,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.1,
            color: textColor,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 3),
          Text(
            description!,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: textColor.withValues(alpha: 0.62),
            ),
          ),
        ],
      ],
    );
  }

  Widget _closeButton(Color textColor) {
    return GestureDetector(
      onTap: () => toastification.dismissById(item.id),
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          Icons.close_rounded,
          size: 17,
          color: textColor.withValues(alpha: 0.35),
        ),
      ),
    );
  }

  Widget _progressBar() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: duration,
      curve: Curves.linear,
      builder: (context, value, _) => Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: value.clamp(0.0, 1.0),
          child: Container(
            height: 2.5,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [accent.withValues(alpha: 0.35), accent],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Premium toast: navy card, gold gradient border, crown, days-left pill
/// and a moving shine.
class _PremiumToastCard extends StatefulWidget {
  final ToastificationItem item;
  final DateTime? until;

  const _PremiumToastCard({required this.item, this.until});

  @override
  State<_PremiumToastCard> createState() => _PremiumToastCardState();
}

class _PremiumToastCardState extends State<_PremiumToastCard>
    with SingleTickerProviderStateMixin {
  static const _navy = Color(0xFF0A092D);
  static const _gold = [
    Color(0xFFFFE082),
    Color(0xFFFFB300),
    Color(0xFFFF8F00),
  ];

  late final AnimationController _shine = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat();

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  static String _date(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final until = widget.until;
    final daysLeft = until == null
        ? null
        : (until.difference(DateTime.now()).inHours / 24).ceil();

    return Dismissible(
      key: ValueKey(widget.item.id),
      direction: DismissDirection.horizontal,
      onDismissed: (_) => toastification.dismissById(
        widget.item.id,
        showRemoveAnimation: false,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: GestureDetector(
            onTap: () => toastification.dismissById(widget.item.id),
            child: Container(
              // Gold gradient border
              padding: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(colors: _gold),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFFB300).withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18.5),
                child: Stack(
                  children: [
                    Container(
                      color: _navy,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          // Crown
                          Container(
                            width: 44,
                            height: 44,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: _gold,
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: const Icon(
                              Icons.workspace_premium_rounded,
                              color: _navy,
                              size: 26,
                            ),
                          ),
                          const SizedBox(width: 13),

                          // Gold title + date
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ShaderMask(
                                  shaderCallback: (r) =>
                                      const LinearGradient(colors: _gold)
                                          .createShader(r),
                                  child: Text(
                                    trf('{0} Plus', [Constants.appNameStill]),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  until == null
                                      ? tr('Premium is active')
                                      : trf('Active until {0}', [_date(until)]),
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.7),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Days left
                          if (daysLeft != null && daysLeft > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFB300)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFFFFB300)
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                              child: Text(
                                daysLeft == 1 ? tr('1 day left') : trf('{0} days left', [daysLeft]),
                                style: const TextStyle(
                                  color: Color(0xFFFFCA28),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    // Moving shine
                    Positioned.fill(
                      child: IgnorePointer(
                        child: AnimatedBuilder(
                          animation: _shine,
                          builder: (_, _) => Align(
                            alignment: Alignment(-2 + 4 * _shine.value, 0),
                            child: FractionallySizedBox(
                              widthFactor: 0.3,
                              heightFactor: 1,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withValues(alpha: 0),
                                      Colors.white.withValues(alpha: 0.12),
                                      Colors.white.withValues(alpha: 0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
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
