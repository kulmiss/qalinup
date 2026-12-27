import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';

// Re-exported so a call site that owns a controller doesn't also have to
// import the package -- the whole point of this file is to be the only thing
// that knows about `confetti`.
export 'package:confetti/confetti.dart'
    show ConfettiController, ConfettiControllerState;

/// Where the particles come from and how they fly.
///
/// One preset = one recipe of alignment + blast direction + force + gravity.
/// Adding a new effect means adding a case in [AppConfetti.emittersFor], not
/// touching any screen.
enum AppConfettiPreset {
  /// Falls from the top edge across the full width. The celebratory default.
  rain,

  /// Like [rain] but slow, light and round — good for a passive background.
  snow,

  /// Explodes outwards from the centre of the layer.
  burst,

  /// Fires up-right from the bottom-left corner.
  cannonLeft,

  /// Fires up-left from the bottom-right corner.
  cannonRight,

  /// Both cannons at once — the "you won something big" one.
  sideCannons,

  /// Sprays straight up from the bottom edge and falls back down.
  fountain,

  /// Two cannons in the TOP corners firing inward and down, so the burst
  /// crosses the middle of the screen instead of hugging the edges. The
  /// match-result celebration.
  topCorners,
}

/// A single ConfettiWidget's worth of settings. Presets are built out of one
/// or more of these, which is the only reason [AppConfettiPreset.sideCannons]
/// doesn't need its own widget.
class ConfettiEmitter {
  const ConfettiEmitter({
    required this.alignment,
    required this.blastDirection,
    this.explosive = false,
    this.minForce = 5,
    this.maxForce = 20,
    this.gravity = 0.25,
    this.frequency = 0.05,
    this.particles = 20,
    this.drag = 0.05,
    this.minSize = const Size(8, 8),
    this.maxSize = const Size(16, 16),
  });

  final Alignment alignment;

  /// Radians. 0 is right, pi/2 is down, -pi/2 is up, pi is left.
  final double blastDirection;

  /// Ignores [blastDirection] and throws particles in every direction.
  final bool explosive;

  final double minForce;
  final double maxForce;

  /// 0..1. Low values float, high values drop like stones.
  final double gravity;

  final double frequency;
  final int particles;
  final double drag;
  final Size minSize;
  final Size maxSize;

  /// The same recipe with bigger or smaller particles.
  ///
  /// Only the sizes move. Force, gravity and drag are what make a preset
  /// read as a cannon rather than a rain, and scaling those alongside the
  /// size would turn "bigger confetti" into "a different effect".
  ConfettiEmitter scaledBy(double factor) {
    if (factor == 1.0) return this;

    return ConfettiEmitter(
      alignment: alignment,
      blastDirection: blastDirection,
      explosive: explosive,
      minForce: minForce,
      maxForce: maxForce,
      gravity: gravity,
      frequency: frequency,
      particles: particles,
      drag: drag,
      minSize: minSize * factor,
      maxSize: maxSize * factor,
    );
  }
}

/// App-wide confetti.
///
/// Three ways to use it, in order of how much wiring they need:
///
/// 1. `AppConfetti.blast(context)` — fire and forget. Puts its own layer in
///    the root overlay, plays, cleans itself up. Nothing to own, nothing to
///    dispose. Use this from a dialog, a bottom sheet, anywhere.
///
/// 2. [AppConfettiLayer] with a [ConfettiController] you own — for a screen
///    that fires confetti repeatedly and wants the layer to sit at a known
///    depth in its Stack (below a bottom bar, above the content, etc).
///
/// 3. The named helpers ([rain], [burst], ...) — same as (2), shorter to
///    read at the call site.
///
/// Colours default to the theme so a call site never has to pass a palette,
/// and every preset accepts [createParticlePath] so the shape is independent
/// of the motion.
class AppConfetti {
  const AppConfetti._();

  // ──────────────────────────────────────────────────────────────────────
  // Controllers
  // ──────────────────────────────────────────────────────────────────────

  /// A controller for a layer you own. Dispose it with the screen.
  ///
  /// [duration] is the ceiling on how long a single `play()` emits; a preset
  /// usually stops earlier than this (see [emissionFor]), so keep it long
  /// enough for the longest preset the screen uses.
  static ConfettiController newController({
    Duration duration = const Duration(seconds: 3),
  }) => ConfettiController(duration: duration);

  /// How long a preset should keep emitting before `stop()`.
  ///
  /// A burst that keeps exploding for three seconds reads as a bug, and a
  /// rain that stops after 400ms reads as a stutter — same controller, two
  /// different emission windows. Particles already in the air keep flying
  /// after `stop()`, so this only shortens the spout, never the animation.
  static Duration emissionFor(AppConfettiPreset preset) {
    switch (preset) {
      case AppConfettiPreset.rain:
        return const Duration(milliseconds: 1600);
      case AppConfettiPreset.snow:
        return const Duration(seconds: 3);
      case AppConfettiPreset.burst:
        return const Duration(milliseconds: 400);
      case AppConfettiPreset.cannonLeft:
      case AppConfettiPreset.cannonRight:
      case AppConfettiPreset.sideCannons:
        return const Duration(milliseconds: 500);
      case AppConfettiPreset.fountain:
        return const Duration(milliseconds: 900);
      case AppConfettiPreset.topCorners:
        return const Duration(milliseconds: 1200);
    }
  }

  // ──────────────────────────────────────────────────────────────────────
  // Fire and forget
  // ──────────────────────────────────────────────────────────────────────

  /// Plays [preset] over the whole screen, on top of everything, then removes
  /// itself.
  ///
  /// Awaits the fall as well as the emission before tearing down, otherwise
  /// the last particles vanish mid-air. Safe to call from a dialog: the entry
  /// goes in the ROOT overlay, so it draws above the barrier instead of being
  /// clipped by the dialog's own route.
  static Future<void> blast(
      BuildContext context, {
        AppConfettiPreset preset = AppConfettiPreset.burst,
        List<Color>? colors,
        Path Function(Size)? createParticlePath,
        double sizeScale = 1.0,
      }) async {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    final palette = colors ?? paletteOf(context);
    final emission = emissionFor(preset);

    // The controller's duration is the whole ANIMATION, not the spout: when it
    // completes, the widget stops driving the particle system and whatever is
    // still in the air freezes. So it has to outlast the fall, and the spout
    // is closed early with stop() instead.
    final controller = ConfettiController(duration: emission + _fallTime);

    final entry = OverlayEntry(
      builder: (_) => Positioned.fill(
        child: AppConfettiLayer(
          controller: controller,
          preset: preset,
          colors: palette,
          createParticlePath: createParticlePath,
          sizeScale: sizeScale,
        ),
      ),
    );

    overlay.insert(entry);
    controller.play();

    // Close the spout, then let the last particles fall out of frame before
    // the layer goes away.
    await Future<void>.delayed(emission);
    controller.stop();

    await Future<void>.delayed(_fallTime);

    entry.remove();
    controller.dispose();
  }

  /// How long the last particle needs to leave the screen after the spout
  /// closes. Generous on purpose -- ending early is visible, ending late
  /// costs an invisible, non-interactive overlay a couple of seconds.
  static const Duration _fallTime = Duration(seconds: 4);

  // ──────────────────────────────────────────────────────────────────────
  // Named layers (you own the controller)
  // ──────────────────────────────────────────────────────────────────────

  static Widget rain({
    required ConfettiController controller,
    List<Color>? colors,
    Path Function(Size)? createParticlePath,
    bool shouldLoop = false,
  }) => AppConfettiLayer(
    controller: controller,
    preset: AppConfettiPreset.rain,
    colors: colors,
    createParticlePath: createParticlePath,
    shouldLoop: shouldLoop,
  );

  static Widget snow({
    required ConfettiController controller,
    List<Color>? colors,
    Path Function(Size)? createParticlePath,
    bool shouldLoop = true,
  }) => AppConfettiLayer(
    controller: controller,
    preset: AppConfettiPreset.snow,
    colors: colors,
    createParticlePath: createParticlePath ?? drawCircle,
    shouldLoop: shouldLoop,
  );

  static Widget burst({
    required ConfettiController controller,
    List<Color>? colors,
    Path Function(Size)? createParticlePath,
  }) => AppConfettiLayer(
    controller: controller,
    preset: AppConfettiPreset.burst,
    colors: colors,
    createParticlePath: createParticlePath,
  );

  static Widget cannons({
    required ConfettiController controller,
    List<Color>? colors,
    Path Function(Size)? createParticlePath,
  }) => AppConfettiLayer(
    controller: controller,
    preset: AppConfettiPreset.sideCannons,
    colors: colors,
    createParticlePath: createParticlePath,
  );

  static Widget fountain({
    required ConfettiController controller,
    List<Color>? colors,
    Path Function(Size)? createParticlePath,
  }) => AppConfettiLayer(
    controller: controller,
    preset: AppConfettiPreset.fountain,
    colors: colors,
    createParticlePath: createParticlePath,
  );

  // ──────────────────────────────────────────────────────────────────────
  // Recipes
  // ──────────────────────────────────────────────────────────────────────

  /// The emitters that make up a preset. One for most, two for
  /// [AppConfettiPreset.sideCannons].
  static List<ConfettiEmitter> emittersFor(AppConfettiPreset preset) {
    switch (preset) {
      case AppConfettiPreset.rain:
        return const [
          ConfettiEmitter(
            alignment: Alignment.topCenter,
            blastDirection: math.pi / 2, // straight down
            minForce: 2,
            maxForce: 6,
            gravity: 0.30,
            frequency: 0.04,
            particles: 14,
          ),
        ];

      case AppConfettiPreset.snow:
        return const [
          ConfettiEmitter(
            alignment: Alignment.topCenter,
            blastDirection: math.pi / 2,
            minForce: 1,
            maxForce: 3,
            gravity: 0.08,
            frequency: 0.02,
            particles: 6,
            drag: 0.12,
            minSize: Size(5, 5),
            maxSize: Size(10, 10),
          ),
        ];

      case AppConfettiPreset.burst:
        return const [
          ConfettiEmitter(
            alignment: Alignment.center,
            blastDirection: 0,
            explosive: true,
            minForce: 8,
            maxForce: 22,
            gravity: 0.35,
            frequency: 0.03,
            particles: 22,
          ),
        ];

      case AppConfettiPreset.cannonLeft:
        return const [_leftCannon];

      case AppConfettiPreset.cannonRight:
        return const [_rightCannon];

      case AppConfettiPreset.sideCannons:
        return const [_leftCannon, _rightCannon];

      case AppConfettiPreset.fountain:
        return const [
          ConfettiEmitter(
            alignment: Alignment.bottomCenter,
            blastDirection: -math.pi / 2, // straight up
            minForce: 14,
            maxForce: 30,
            gravity: 0.30,
            frequency: 0.05,
            particles: 18,
          ),
        ];

      case AppConfettiPreset.topCorners:
        return const [
          ConfettiEmitter(
            alignment: Alignment.topLeft,
            blastDirection: 1.0, // down-right, roughly 57 degrees
            minForce: 8,
            maxForce: 18,
            gravity: 0.25,
            frequency: 0.04,
            particles: 6,
            minSize: Size(6, 6),
            maxSize: Size(11, 11),
          ),
          ConfettiEmitter(
            alignment: Alignment.topRight,
            blastDirection: 2.14, // down-left, mirrored
            minForce: 8,
            maxForce: 18,
            gravity: 0.25,
            frequency: 0.04,
            particles: 6,
            minSize: Size(6, 6),
            maxSize: Size(11, 11),
          ),
        ];
    }
  }

  static const ConfettiEmitter _leftCannon = ConfettiEmitter(
    alignment: Alignment.bottomLeft,
    blastDirection: -math.pi / 4, // up and to the right
    minForce: 14,
    maxForce: 32,
    gravity: 0.28,
    frequency: 0.04,
    particles: 16,
  );

  static const ConfettiEmitter _rightCannon = ConfettiEmitter(
    alignment: Alignment.bottomRight,
    blastDirection: -3 * math.pi / 4, // up and to the left
    minForce: 14,
    maxForce: 32,
    gravity: 0.28,
    frequency: 0.04,
    particles: 16,
  );

  // ──────────────────────────────────────────────────────────────────────
  // Palette
  // ──────────────────────────────────────────────────────────────────────

  /// The default colours: the app's own primary first so the effect still
  /// reads as this app, then a warm spread so the primary doesn't dominate.
  static List<Color> paletteOf(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return [
      scheme.primary,
      scheme.secondary,
      Colors.lightBlue,
      Colors.amber,
      Colors.orange,
      Colors.purple,
    ];
  }

  /// Gold-only, for a grand prize.
  static const List<Color> goldPalette = [
    Color(0xFFFFD54F),
    Color(0xFFFFC107),
    Color(0xFFFFA000),
    Color(0xFFFFF8E1),
  ];

  // ──────────────────────────────────────────────────────────────────────
  // Particle shapes
  // ──────────────────────────────────────────────────────────────────────

  /// Five-pointed star.
  static Path drawStar(Size size) {
    double degToRad(double deg) => deg * (math.pi / 180.0);

    const int points = 5;
    final double halfWidth = size.width / 2;
    final double external = halfWidth;
    final double internal = halfWidth / 2.5;
    final double step = degToRad(360 / points);
    final double halfStep = step / 2;
    final double full = degToRad(360);

    final path = Path()..moveTo(size.width, halfWidth);

    for (double angle = 0; angle < full; angle += step) {
      path.lineTo(
        halfWidth + external * math.cos(angle),
        halfWidth + external * math.sin(angle),
      );
      path.lineTo(
        halfWidth + internal * math.cos(angle + halfStep),
        halfWidth + internal * math.sin(angle + halfStep),
      );
    }

    return path..close();
  }

  static Path drawCircle(Size size) => Path()..addOval(
    Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2,
    ),
  );

  /// A thin rounded bar — the classic paper streamer.
  static Path drawRibbon(Size size) => Path()..addRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(0, size.height * 0.3, size.width, size.height * 0.4),
      const Radius.circular(2),
    ),
  );

  static Path drawTriangle(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..lineTo(size.width, size.height)
    ..lineTo(0, size.height)
    ..close();

  static Path drawHeart(Size size) {
    final double w = size.width;
    final double h = size.height;

    return Path()
      ..moveTo(w * 0.5, h * 0.95)
      ..cubicTo(-w * 0.2, h * 0.55, w * 0.15, -h * 0.15, w * 0.5, h * 0.28)
      ..cubicTo(w * 0.85, -h * 0.15, w * 1.2, h * 0.55, w * 0.5, h * 0.95)
      ..close();
  }
}

/// The widget that actually draws a preset.
///
/// Expands to fill whatever it's given, so in a Stack it should be the last
/// child (or wrapped in Positioned.fill) and the particles then use the whole
/// screen. Always non-interactive: it sits on top of the UI, so without
/// IgnorePointer it would eat taps for the length of the animation.
class AppConfettiLayer extends StatelessWidget {
  const AppConfettiLayer({
    super.key,
    required this.controller,
    this.preset = AppConfettiPreset.rain,
    this.colors,
    this.createParticlePath,
    this.shouldLoop = false,
    this.sizeScale = 1.0,
  });

  final ConfettiController controller;
  final AppConfettiPreset preset;

  /// Falls back to [AppConfetti.paletteOf] when null.
  final List<Color>? colors;

  /// Falls back to [AppConfetti.drawStar] when null.
  final Path Function(Size)? createParticlePath;

  final bool shouldLoop;

  /// Multiplies every particle dimension. 1.0 is the preset's own size; 1.6
  /// is noticeably chunkier; above ~2.5 the shapes stop reading as confetti
  /// and start reading as falling objects.
  ///
  /// Per call site rather than per preset, because the right size depends on
  /// how much screen the effect has to cover -- the same burst that looks
  /// right over a dialog looks thin over a full result page.
  final double sizeScale;

  @override
  Widget build(BuildContext context) {
    final palette = colors ?? AppConfetti.paletteOf(context);
    final shape = createParticlePath ?? AppConfetti.drawStar;

    return IgnorePointer(
      child: SizedBox.expand(
        child: Stack(
          children: [
            for (final emitter in AppConfetti.emittersFor(
              preset,
            ).map((e) => e.scaledBy(sizeScale)))
              Align(
                alignment: emitter.alignment,
                child: ConfettiWidget(
                  confettiController: controller,
                  blastDirection: emitter.blastDirection,
                  blastDirectionality: emitter.explosive
                      ? BlastDirectionality.explosive
                      : BlastDirectionality.directional,
                  emissionFrequency: emitter.frequency,
                  numberOfParticles: emitter.particles,
                  minBlastForce: emitter.minForce,
                  maxBlastForce: emitter.maxForce,
                  gravity: emitter.gravity,
                  particleDrag: emitter.drag,
                  minimumSize: emitter.minSize,
                  maximumSize: emitter.maxSize,
                  shouldLoop: shouldLoop,
                  colors: palette,
                  createParticlePath: shape,
                ),
              ),
          ],
        ),
      ),
    );
  }
}