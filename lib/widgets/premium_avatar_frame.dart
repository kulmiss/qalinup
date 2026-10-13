import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Thin gold ring around a premium user's profile picture, with an
/// optional small crown badge.
///
/// Wrap any avatar with it. When [isPremium] is false it returns the
/// avatar unchanged, so you can use it everywhere.
///
/// ```dart
/// PremiumAvatarFrame(
///   isPremium: user.isPremium,
///   size: 50,
///   child: myAvatar, // already 50x50
/// )
/// ```
class PremiumAvatarFrame extends StatelessWidget {
  /// The avatar itself, sized [size] x [size].
  final Widget child;

  /// Diameter of the avatar (the frame adds a ring around it).
  final double size;

  final bool isPremium;

  /// Show the crown badge (hide it on very small avatars).
  final bool showBadge;

  /// Kept for older call sites; the ring no longer spins.
  final bool animate;

  const PremiumAvatarFrame({
    super.key,
    required this.child,
    required this.size,
    this.isPremium = true,
    this.showBadge = true,
    this.animate = false,
  });

  static const _gold = Color(0xFFFFCD1F);
  static const _goldDeep = Color(0xFFD99A1E);
  static const _navy = Color(0xFF0A092D);

  @override
  Widget build(BuildContext context) {
    if (!isPremium) return child;

    final s = size;
    final ring = (s * 0.045).clamp(1.5, 3.5); // ring thickness
    final gap = (s * 0.035).clamp(1.5, 3.0); // clear space before the photo
    final outer = s + (ring + gap) * 2;
    final badge = (s * 0.3).clamp(16.0, 26.0);
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return SizedBox(
      width: outer,
      height: outer,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Ring is painted as a stroke, so the gap stays see-through
          // on any background.
          CustomPaint(
            size: Size.square(outer),
            painter: _RingPainter(width: ring),
          ),

          SizedBox(width: s, height: s, child: ClipOval(child: child)),

          if (showBadge)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: badge,
                height: badge,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _gold,
                  border: Border.all(color: bg, width: 2),
                ),
                child: Icon(
                  Icons.workspace_premium_rounded,
                  size: badge * 0.6,
                  color: _navy,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double width;

  _RingPainter({required this.width});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..shader = const SweepGradient(
        startAngle: 0,
        endAngle: math.pi * 2,
        transform: GradientRotation(-math.pi / 4),
        colors: [
          PremiumAvatarFrame._gold,
          PremiumAvatarFrame._goldDeep,
          PremiumAvatarFrame._gold,
        ],
      ).createShader(rect);

    canvas.drawCircle(
      rect.center,
      (size.shortestSide - width) / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.width != width;
}
