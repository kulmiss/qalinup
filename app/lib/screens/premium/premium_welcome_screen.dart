import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../Utils/app_confetti.dart';
import '../../Utils/constants.dart';
import '../../l10n/l10n.dart';
import '../../providers/user_provider.dart';
import '../../Utils/app_theme.dart';

// Same colors as the Plus paywall.
const _navy = Color(0xFF0A092D);
const _indigo = Color(0xFF4255FF);
const _indigoDark = Color(0xFF2E3BC7);
const _purple = Color(0xFF7B61FF);
const _green = Color(0xFF18AE79);
const _yellow = Color(0xFFFFCD1F);

/// Shown right after a successful Plus payment
/// (open with AppRoutes.replaceWithPremiumWelcome).
/// Looks like the Plus paywall: navy header with the flashcard stack,
/// then the app's light/dark cards and the indigo "Start learning" button.
class PremiumWelcomeScreen extends StatefulWidget {
  final String? planName;

  const PremiumWelcomeScreen({super.key, this.planName});

  @override
  State<PremiumWelcomeScreen> createState() => _PremiumWelcomeScreenState();
}

class _PremiumWelcomeScreenState extends State<PremiumWelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  static const _perks = [
    (
      Icons.block_rounded,
      Color(0xFFFF4D67),
      'No more ads',
      'Study with zero interruptions.',
    ),
    (
      Icons.sports_esports_rounded,
      Color(0xFF4255FF),
      'Every game, unlimited',
      'Match, Speed Round, tests and more, on every set.',
    ),
    (
      Icons.image_rounded,
      Color(0xFF00A6A6),
      'Images on flashcards',
      'Add pictures to remember faster.',
    ),
    (
      Icons.workspace_premium_rounded,
      Color(0xFFF5A623),
      'Plus badge',
      'Your profile now shows you\'re Plus.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    HapticFeedback.heavyImpact();

    // Confetti from both sides, then a gold rain.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      AppConfetti.blast(
        context,
        preset: AppConfettiPreset.sideCannons,
        colors: AppConfetti.goldPalette,
        sizeScale: 1.4,
      );
      await Future.delayed(const Duration(milliseconds: 700));
      if (!mounted) return;
      AppConfetti.blast(context, preset: AppConfettiPreset.rain, sizeScale: 1.2);
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  /// "12 Nov 2026"
  String _date(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  /// Fades and slides a part in, one after another.
  Widget _reveal(double start, Widget child) {
    final anim = CurvedAnimation(
      parent: _intro,
      curve: Interval(start, start + 0.4 > 1 ? 1.0 : start + 0.4, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.15), end: Offset.zero).animate(anim),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = context.watch<UserProvider>();
    final app = Constants.appNameStill;
    final name = user.firstName.isNotEmpty ? user.firstName : tr('friend');
    final until = user.premiumUntil;

    final cardColor = theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLowest;
    final border = theme.dividerTheme.color ?? theme.colorScheme.outlineVariant;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light, // white icons on the navy header
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // ---------- Navy header ----------
                    Container(
                      width: double.infinity,
                      color: _navy,
                      child: SafeArea(
                        bottom: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 30),
                          child: Column(
                            children: [
                              // Card stack pops in.
                              ScaleTransition(
                                scale: CurvedAnimation(
                                  parent: _intro,
                                  curve: const Interval(0, 0.45, curve: Curves.elasticOut),
                                ),
                                child: const _CardStack(),
                              ),
                              const SizedBox(height: 22),

                              _reveal(
                                0.2,
                                Text(
                                  trf('Welcome to {0} Plus!', [app]),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    height: 1.15,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),

                              _reveal(
                                0.28,
                                Text(
                                  trf('Thank you, {0}! 💙\nYour support helps us keep making {1} better for every student.', [name, app]),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.75),
                                    fontSize: 15,
                                    height: 1.4,
                                  ),
                                ),
                              ),

                              // Plan + date, in the paywall's yellow tag.
                              if (until != null) ...[
                                const SizedBox(height: 18),
                                _reveal(
                                  0.35,
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: _yellow,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      trf('{0}Active until {1}', [
                                        widget.planName != null ? '${widget.planName} · ' : '',
                                        _date(until),
                                      ]),
                                      style: const TextStyle(
                                        color: _navy,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),

                    // ---------- What's unlocked ----------
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _reveal(
                            0.42,
                            Text(
                              tr('Everything in Plus'),
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: border),
                            ),
                            child: Column(
                              children: [
                                for (var i = 0; i < _perks.length; i++) ...[
                                  if (i > 0) Divider(height: 1, indent: 74, color: border),
                                  _reveal(
                                    0.48 + i * 0.08,
                                    _PerkRow(
                                      icon: _perks[i].$1,
                                      color: _perks[i].$2,
                                      title: _perks[i].$3,
                                      body: _perks[i].$4,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ---------- Start learning ----------
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: _reveal(
                  0.6,
                  _LipButton(
                    label: tr('Start learning'),
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Three tilted flashcards, like the paywall header.
class _CardStack extends StatelessWidget {
  const _CardStack();

  @override
  Widget build(BuildContext context) {
    Widget card(Color c, double angle, Offset o, {String? label}) =>
        Transform.translate(
          offset: o,
          child: Transform.rotate(
            angle: angle,
            child: Container(
              width: 80,
              height: 104,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: c,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Color.lerp(c, Colors.black, 0.3)!,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: label == null
                  ? null
                  : Text(label, style: const TextStyle(fontSize: 38)),
            ),
          ),
        );

    return SizedBox(
      width: 140,
      height: 124,
      child: Stack(
        alignment: Alignment.center,
        children: [
          card(_purple, -0.22, const Offset(-22, 6)),
          card(_green, 0.18, const Offset(22, 4)),
          card(_indigo, 0, Offset.zero, label: '🎉'),
        ],
      ),
    );
  }
}

class _PerkRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;

  const _PerkRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sub = theme.textTheme.bodyMedium?.color ?? theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: theme.brightness == Brightness.dark
                  ? AppTheme.readable(theme, color)
                  : color,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr(title),
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  tr(body),
                  style: TextStyle(color: sub, fontSize: 13, height: 1.3),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.check_circle_rounded, color: _green, size: 22),
        ],
      ),
    );
  }
}

/// Big indigo button with a solid bottom lip that presses down
/// (same as the paywall's pay button).
class _LipButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _LipButton({required this.label, required this.onTap});

  @override
  State<_LipButton> createState() => _LipButtonState();
}

class _LipButtonState extends State<_LipButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        height: 56,
        width: double.infinity,
        alignment: Alignment.center,
        transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
        decoration: BoxDecoration(
          color: _indigo,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: _indigoDark, offset: Offset(0, _down ? 1 : 4)),
          ],
        ),
        child: Text(
          widget.label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
