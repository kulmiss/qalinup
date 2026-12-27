import 'package:flutter/material.dart';

/// Draws a dashed rounded border on top of [child].
/// Used to point out the right answer after a wrong pick.
class DashedBorder extends StatelessWidget {
  final Widget child;
  final Color color;
  final double width;
  final double radius;
  final double dash;
  final double gap;

  /// false = just [child], no border.
  final bool enabled;

  const DashedBorder({
    super.key,
    required this.child,
    required this.color,
    this.width = 2,
    this.radius = 16,
    this.dash = 7,
    this.gap = 5,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return CustomPaint(
      foregroundPainter: _DashedRRectPainter(color, width, radius, dash, gap),
      child: child,
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double width;
  final double radius;
  final double dash;
  final double gap;

  _DashedRRectPainter(this.color, this.width, this.radius, this.dash, this.gap);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;

    // Inside the edge, like a normal border.
    final rect = (Offset.zero & size).deflate(width / 2);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius - width / 2)));

    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.width != width || old.radius != radius;
}
