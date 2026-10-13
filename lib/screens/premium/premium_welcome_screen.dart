import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../Utils/app_confetti.dart';
import '../../Utils/constants.dart';
import '../../providers/user_provider.dart';

/// Shown right after a successful Plus payment: confetti, a big thank-you,
/// what's now unlocked and until when. "Start learning" goes back to the app.
class PremiumWelcomeScreen extends StatefulWidget {
  final String? planName;

  const PremiumWelcomeScreen({super.key, this.planName});

  static Route<void> route({String? planName}) => PageRouteBuilder<void>(
    transitionDuration: const Duration(milliseconds: 450),
    pageBuilder: (_, _, _) => PremiumWelcomeScreen(planName: planName),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );

  @override
  State<PremiumWelcomeScreen> createState() => _PremiumWelcomeScreenState();
}

class _PremiumWelcomeScreenState extends State<PremiumWelcomeScreen>
    with SingleTickerProviderStateMixin {
  static const _navy = Color(0xFF0A092D);
  static const _indigo = Color(0xFF4255FF);
  static const _purple = Color(0xFF7B61FF);
  static const _gold = Color(0xFFFFCD1F);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();

  static const _perks = [
    (Icons.block_rounded, 'No more ads', 'Study with zero interruptions.'),
    (Icons.sports_esports_rounded, 'Every game, unlimited', 'Match, Speed Round, tests and more, on every set.'),
    (Icons.image_rounded, 'Images on flashcards', 'Add pictures to remember faster.'),
    (Icons.workspace_premium_rounded, 'Plus badge', 'Your profile now shows you\'re Plus.'),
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
    final user = context.watch<UserProvider>();
    final app = Constants.appNameStill;
    final name = user.firstName.isNotEmpty ? user.firstName : 'friend';
    final until = user.premiumUntil;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_navy, Color(0xFF1C1A5E), _indigo],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 16),
                  child: Column(
                    children: [
                      // Crown pops in.
                      ScaleTransition(
                        scale: CurvedAnimation(
                          parent: _intro,
                          curve: const Interval(0, 0.45, curve: Curves.elasticOut),
                        ),
                        child: Container(
                          width: 112,
                          height: 112,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [_gold, Color(0xFFFF9F1C)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: _gold.withValues(alpha: 0.45),
                                blurRadius: 40,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.workspace_premium_rounded,
                            color: Colors.white,
                            size: 60,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),

                      _reveal(
                        0.2,
                        Text(
                          'Welcome to $app Plus!',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      _reveal(
                        0.3,
                        Text(
                          'Thank you, $name! 💙\n'
                          'Your support helps us keep making $app better for every student.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.82),
                            fontSize: 15.5,
                            height: 1.45,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Plan + date chip.
                      if (until != null)
                        _reveal(
                          0.38,
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: _gold.withValues(alpha: 0.6)),
                            ),
                            child: Text(
                              '${widget.planName != null ? '${widget.planName} · ' : ''}Active until ${_date(until)}',
                              style: const TextStyle(
                                color: _gold,
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 30),

                      // What's unlocked.
                      for (var i = 0; i < _perks.length; i++)
                        _reveal(
                          0.45 + i * 0.1,
                          _PerkRow(
                            icon: _perks[i].$1,
                            title: _perks[i].$2,
                            body: _perks[i].$3,
                            color: i.isEven ? _gold : _purple,
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              // Start learning.
              _reveal(
                0.6,
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: _navy,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.of(context).pop();
                      },
                      child: const Text('Start learning'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PerkRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final Color color;

  const _PerkRow({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 13,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle_rounded, color: Color(0xFF18AE79), size: 22),
        ],
      ),
    );
  }
}
