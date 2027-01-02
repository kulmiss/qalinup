import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/constants.dart';
import '../../l10n/l10n.dart';
import '../../widgets/auto_text.dart';

const _navy = Color(0xFF0A092D);
const _indigo = Color(0xFF6B78F2);
const _yellow = Color(0xFFFFCD1F);

/// Shown when a free user taps a game they already played on this set:
/// "You've finished your free practice test." + upgrade to Ilays Plus.
/// Always dark, like a premium paywall. Returns true if they went to
/// the Premium screen.
class ModeLockedScreen extends StatelessWidget {
  final String modeTitle;
  final IconData modeIcon;

  const ModeLockedScreen({
    super.key,
    required this.modeTitle,
    required this.modeIcon,
  });

  bool get _isTest => modeTitle == 'Test' || modeTitle == tr('Test');

  /// "free practice test", "free Match game", …
  String get _title => _isTest
      ? tr("You've finished your free practice test.")
      : trf("You've finished your free {0} game.", [tr(modeTitle)]);

  String get _body => _isTest
      ? trf('Upgrade to {0} Plus and get unlimited practice tests with this set.', [Constants.appNameStill])
      : trf('Upgrade to {0} Plus and play {1} as much as you want with this set.', [Constants.appNameStill, tr(modeTitle)]);

  /// Premium on top; when it closes, this screen closes too, so
  /// "back" lands on the set (which re-checks the lock).
  Future<void> _upgrade(BuildContext context) async {
    AppLogger.i('Upgrade tapped from locked $modeTitle', 'ModeLocked');
    HapticFeedback.mediumImpact();
    await AppRoutes.openPremium(context);
    if (context.mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _navy,
        body: Stack(
          children: [
            // ---- Big glowing ribbon behind everything ----
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: size.height * 0.62,
              child: const _RibbonArt(),
            ),

            SafeArea(
              child: Column(
                children: [
                  // ---- Close ----
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                      child: IconButton(
                        tooltip: tr('Close'),
                        onPressed: () => Navigator.pop(context, false),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                  // Scrolls when the text is too long for the screen, so the
                  // buttons below always stay visible.
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, box) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: box.maxHeight),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                const Spacer(flex: 5),

                                // ---- Plus badge ----
                                const _PlusBadge(),
                                const SizedBox(height: 28),

                                // ---- Title + text ----
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 28),
                                  child: Text(
                                    _title,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w900,
                                      height: 1.2,
                                      letterSpacing: -0.4,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 36),
                                  child: Text(
                                    _body,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      fontSize: 16,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                                const Spacer(flex: 3),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // ---- Buttons ----
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: FilledButton(
                        onPressed: () => _upgrade(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: _yellow,
                          foregroundColor: _navy,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          elevation: 0,
                        ),
                        child: AutoText(
                          trf('Upgrade to {0} Plus', [Constants.appNameStill]),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      minimumSize: const Size(160, 48),
                    ),
                    child: Text(
                      tr('Not now'),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Ilays +" mark in the middle of the screen.
class _PlusBadge extends StatelessWidget {
  const _PlusBadge();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.auto_stories_rounded, color: _navy, size: 30),
        ),
        const SizedBox(width: 6),
        const Icon(Icons.add_rounded, color: Colors.white, size: 44),
      ],
    );
  }
}

/// Decorative zig-zag ribbon: wide rounded strokes that fade out
/// towards the bottom, drifting in slowly when the screen opens.
class _RibbonArt extends StatelessWidget {
  const _RibbonArt();

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, -30 * (1 - v)),
          child: CustomPaint(painter: _RibbonPainter(), size: Size.infinite),
        ),
      ),
    );
  }
}

class _RibbonPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final stroke = w * 0.34;

    // A ribbon that zig-zags down: right → left → right → left.
    final path = Path()
      ..moveTo(w * 0.78, -stroke * 0.2)
      ..lineTo(w * 0.36, h * 0.24)
      ..quadraticBezierTo(w * 0.22, h * 0.32, w * 0.42, h * 0.38)
      ..lineTo(w * 0.62, h * 0.44)
      ..quadraticBezierTo(w * 0.82, h * 0.52, w * 0.62, h * 0.62)
      ..lineTo(w * 0.34, h * 0.78)
      ..quadraticBezierTo(w * 0.2, h * 0.86, w * 0.36, h * 0.96);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          _indigo,
          _indigo.withValues(alpha: 0.55),
          _indigo.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
