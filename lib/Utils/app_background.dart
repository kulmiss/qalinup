import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../Utils/constants.dart';

// ═══════════════════════════════════════════════════════════════════════
//  TWEAK ZONE
// ═══════════════════════════════════════════════════════════════════════

/// Overall tint strength — the main "how visible is it" dial.
/// Different per mode on purpose: a tint over white needs more alpha to
/// register, while the same alpha over near-black shouts.
const double kBgIntensityLight = 0.156;
const double kBgIntensityDark = 0.156;

/// Slam the opacity up x4 to check the layer is actually painting.
const bool kBgDebug = false;

/// Edge softness, 0..1. 0 = hard circle, 1 = pure fog. ~0.6 keeps a core.
const double kBgSoftness = 0.6;

/// Second colour to blend toward. Null = use the accent alone.
const Color kBgSecondaryColor = Color(0xFF8E2DE2);

/// HARD CEILING on a blob's rasterised texture, in LOGICAL pixels. A blob
/// bigger than this is drawn small and scaled up — fog has no detail to
/// lose, and this is what stops a tablet allocating huge textures.
const double kBgMaxTexture = 320;

/// Blobs are drawn in order; [BgQuality.low] keeps only the first two.
///  • at      : position in Alignment coords, -1..1. (0,0) = centre
///  • size    : diameter as a fraction of the screen's shortest side
///  • opacity : multiplier on the intensity above
///  • tint    : 0 = accent colour, 1 = secondary colour
const List<BgBlob> kBgBlobs = [
  BgBlob(at: Alignment(-0.7, -0.85), size: 1.0, tint: 0.0),
  BgBlob(at: Alignment(0.85, 0.8), size: 1.15, opacity: 0.9, tint: 1.0),
  BgBlob(at: Alignment(0.9, -0.2), size: 0.55, opacity: 1.2, tint: 0.5),
  BgBlob(at: Alignment(-0.85, 0.5), size: 0.75, opacity: 0.8, tint: 0.25),
];

// ═══════════════════════════════════════════════════════════════════════

/// Visual budget. Set it once at startup (see [AppBackground.quality]).
enum BgQuality {
  /// Nothing drawn, no texture allocated. Flat scaffold colour.
  off,

  /// Two blobs.
  low,

  /// All blobs.
  high,
}

class BgBlob {
  final Alignment at;
  final double size;
  final double opacity;
  final double tint;

  const BgBlob({
    required this.at,
    required this.size,
    this.opacity = 1.0,
    this.tint = 0.0,
  });
}

/// Ambient aurora backdrop. Fully static.
///
/// Each blob is a gradient rasterised **once** into a size-capped layer
/// behind a `RepaintBoundary`, so after the first frame it costs nothing but
/// composite time. No timers, no listeners, no per-frame work — which means
/// it behaves identically on a flagship and on a 2GB Android One phone.
class AppBackground extends StatelessWidget {
  final Widget child;

  /// Kept for source compatibility — false is the same as [BgQuality.off].
  final bool showBubbles;

  /// Per-screen intensity override. Null = the global constants above.
  final double? intensity;

  const AppBackground({
    super.key,
    required this.child,
    this.showBubbles = true,
    this.intensity,
  });

  /// Global quality budget. Set it from your remote `configs` table or a
  /// device check at startup, e.g.:
  ///
  /// ```dart
  /// AppBackground.quality.value =
  ///     isLowEndDevice ? BgQuality.low : BgQuality.high;
  /// ```
  static final ValueNotifier<BgQuality> quality = ValueNotifier(BgQuality.high);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final resolved =
        intensity ?? (isDark ? kBgIntensityDark : kBgIntensityLight);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          ValueListenableBuilder<BgQuality>(
            valueListenable: quality,
            builder: (context, q, _) {
              if (!showBubbles || q == BgQuality.off) {
                return const SizedBox.shrink();
              }
              final blobs = q == BgQuality.high
                  ? kBgBlobs
                  : kBgBlobs.take(2).toList();

              return Positioned.fill(
                // The backdrop never repaints with the content above it.
                child: RepaintBoundary(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = constraints.biggest;
                      if (size.isEmpty) return const SizedBox.shrink();

                      return Stack(
                        children: [
                          for (final blob in blobs)
                            _Blob(
                              // Keyed so a constraint change (keyboard
                              // opening) reuses layers where it can.
                              key: ValueKey(blob),
                              blob: blob,
                              screen: size,
                              color: Color.lerp(
                                Constants.appAccent,
                                kBgSecondaryColor,
                                blob.tint,
                              )!,
                              alpha:
                              (resolved *
                                  blob.opacity *
                                  (kBgDebug ? 4 : 1))
                                  .clamp(0.0, 1.0),
                            ),
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
          child,
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  final BgBlob blob;
  final Size screen;
  final Color color;
  final double alpha;

  const _Blob({
    super.key,
    required this.blob,
    required this.screen,
    required this.color,
    required this.alpha,
  });

  @override
  Widget build(BuildContext context) {
    final radius = screen.shortestSide * blob.size / 2;
    final center = blob.at.alongSize(screen);

    // Rasterise at most kBgMaxTexture across, then scale up. A blur has no
    // detail to lose, and this caps texture memory on tablets and 3x phones.
    final drawDiameter = math.min(radius * 2, kBgMaxTexture);
    final scale = (radius * 2) / drawDiameter;

    // Solid core, long tail — a two-stop gradient fades too fast and reads
    // as invisible at low opacity.
    return Positioned(
      left: center.dx - radius,
      top: center.dy - radius,
      width: radius * 2,
      height: radius * 2,
      child: RepaintBoundary(
        child: Transform.scale(
          scale: scale,
          child: Container(
            width: drawDiameter,
            height: drawDiameter,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  color.withValues(alpha: alpha),
                  color.withValues(alpha: alpha * 0.45),
                  color.withValues(alpha: 0),
                ],
                stops: const [0.0, 1.0 - kBgSoftness, 1.0],
              ),
            ),
          ),
        ),
      ),
    );
  }
}