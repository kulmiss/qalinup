import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../Utils/app_theme.dart';

// =====================================================================
// Flip card: term on the front, definition on the back
// =====================================================================
class FlipCard extends StatefulWidget {
  final String front;
  final String back;
  final double fontSize;

  /// Corner roundness of the card.
  final double radius;

  /// Optional image, shown on the definition side above the text.
  final String? backImageUrl;

  /// Small 🖼 icon on the term side when the back has an image. Turn off
  /// when the screen shows its own image button there.
  final bool showImageHint;

  const FlipCard({
    super.key,
    required this.front,
    required this.back,
    this.fontSize = 18,
    this.radius = 12,
    this.backImageUrl,
    this.showImageHint = true,
  });

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
  );

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  void _toggle() {
    HapticFeedback.selectionClick();
    _flip.isCompleted || _flip.velocity > 0 ? _flip.reverse() : _flip.forward();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    final image = (widget.backImageUrl ?? '').isEmpty
        ? null
        : widget.backImageUrl;

    Widget face(String label, String text, {required bool isBack}) {
      final content = Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: scheme.onSurface,
          fontSize: isBack ? widget.fontSize - 3 : widget.fontSize,
          fontWeight: isBack ? FontWeight.w600 : FontWeight.w800,
          height: 1.35,
        ),
      );
      final textView = SingleChildScrollView(child: content);

      return Container(
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(widget.radius),
          border: Border.all(color: border, width: 1.5),
        ),
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 22),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isBack ? AppTheme.accentText(context) : subtext,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Hint on the term side that the back has a picture.
                if (!isBack && image != null && widget.showImageHint)
                  Icon(Icons.image_outlined, size: 16, color: subtext),
              ],
            ),
            Expanded(
              child: isBack && image != null
              // Image on top, definition under it. They scroll together
              // when the definition is long; centred when it's short.
                  ? LayoutBuilder(
                builder: (_, box) => SingleChildScrollView(
                  child: Container(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(height: 10),
                        ConstrainedBox(
                          // Never taller than ~60% of the card, so
                          // some definition always shows under it.
                          constraints: BoxConstraints(
                            maxWidth: box.maxWidth,
                            maxHeight: box.maxHeight * 0.6,
                          ),
                          child: _CardImage(url: image),
                        ),
                        const SizedBox(height: 12),
                        content,
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ),
              )
                  : Center(child: textView),
            ),
          ],
        ),
      );
    }

    return GestureDetector(
      onTap: _toggle,
      child: AnimatedBuilder(
        animation: _flip,
        builder: (_, _) {
          final angle = Curves.easeInOut.transform(_flip.value) * math.pi;
          final showBack = angle > math.pi / 2;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0012) // a little perspective
              ..rotateY(angle),
            child: showBack
            // Un-mirror the back face.
                ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(math.pi),
              child: face(tr('DEFINITION'), widget.back, isBack: true),
            )
                : face(tr('TERM'), widget.front, isBack: false),
          );
        },
      ),
    );
  }
}

/// Card image, scaled to fit, with its own rounded corners (whatever its
/// shape), plus loading and error states.
class _CardImage extends StatelessWidget {
  final String url;

  const _CardImage({required this.url});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final soft = scheme.onSurface.withValues(alpha: 0.05);

    Widget box(Widget child) => Container(
      width: 120,
      height: 90,
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: child,
    );

    // Center gives the image loose constraints, so it takes its own
    // (scaled-down) size and the clip hugs the picture, not the space.
    return Center(
      // Only as tall as the picture (no empty band above/below it).
      heightFactor: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.contain,
          fadeInDuration: const Duration(milliseconds: 200),
          placeholder: (_, _) => box(
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          errorWidget: (_, _, _) => box(
            Icon(
              Icons.broken_image_outlined,
              color: scheme.onSurface.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }
}
