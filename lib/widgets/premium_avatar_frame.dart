import 'package:flutter/material.dart';

/// Gold frame around a premium user's profile picture: a slowly
/// shimmering ring plus a small crown badge.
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
class PremiumAvatarFrame extends StatefulWidget {
  /// The avatar itself, sized [size] x [size].
  final Widget child;

  /// Diameter of the avatar (the frame adds a ring around it).
  final double size;

  final bool isPremium;

  /// Show the crown badge (hide it on very small avatars).
  final bool showBadge;

  /// Rotate the ring's shine slowly.
  final bool animate;

  const PremiumAvatarFrame({
    super.key,
    required this.child,
    required this.size,
    this.isPremium = true,
    this.showBadge = true,
    this.animate = true,
  });

  @override
  State<PremiumAvatarFrame> createState() => _PremiumAvatarFrameState();
}

class _PremiumAvatarFrameState extends State<PremiumAvatarFrame>
    with SingleTickerProviderStateMixin {
  static const _gold = Color(0xFFFFB300);
  static const _goldLight = Color(0xFFFFE082);
  static const _goldDeep = Color(0xFFE08E00);

  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void initState() {
    super.initState();
    _syncSpin();
  }

  @override
  void didUpdateWidget(PremiumAvatarFrame old) {
    super.didUpdateWidget(old);
    _syncSpin();
  }

  void _syncSpin() {
    final run = widget.isPremium && widget.animate;
    if (run && !_spin.isAnimating) _spin.repeat();
    if (!run && _spin.isAnimating) _spin.stop();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isPremium) return widget.child;

    final s = widget.size;
    final ring = (s * 0.07).clamp(2.0, 5.0); // gold ring thickness
    final gap = (s * 0.04).clamp(1.5, 3.0); // space between ring and photo
    final outer = s + (ring + gap) * 2;
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final badge = (s * 0.36).clamp(16.0, 30.0);

    return SizedBox(
      width: outer,
      height: outer,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          // Gold ring with a rotating shine.
          RotationTransition(
            turns: _spin,
            child: Container(
              width: outer,
              height: outer,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    _goldDeep,
                    _gold,
                    _goldLight,
                    _gold,
                    _goldDeep,
                    _gold,
                    _goldLight,
                    _gold,
                    _goldDeep,
                  ],
                ),
              ),
            ),
          ),

          // Gap that separates the ring from the photo.
          Container(
            width: s + gap * 2,
            height: s + gap * 2,
            decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
          ),

          // The avatar.
          SizedBox(width: s, height: s, child: ClipOval(child: widget.child)),

          // Crown badge, bottom-right.
          if (widget.showBadge)
            Positioned(
              right: -badge * 0.12,
              bottom: -badge * 0.12,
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
                  size: badge * 0.62,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
    );
  }
}