import 'dart:async';

import 'package:flutter/material.dart';

/// One-line text for titles and labels that may get longer when
/// translated (Somali is often longer than English):
///
/// 1. Fits?            → shown as is.
/// 2. A bit too long?  → shrinks slightly (down to [minScale]).
/// 3. Still too long?  → gently scrolls left and back, with faded edges,
///                       so the whole text can be read. Never "…".
///
/// Drop-in for `Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)`.
/// With "remove animations" on in the phone settings it only shrinks.
class AutoText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;

  /// Smallest size it may shrink to before scrolling (0.8 = 80%).
  final double minScale;

  const AutoText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.minScale = 0.82,
  });

  Alignment get _alignment => switch (textAlign) {
        TextAlign.center => Alignment.center,
        TextAlign.right || TextAlign.end => Alignment.centerRight,
        _ => Alignment.centerLeft,
      };

  @override
  Widget build(BuildContext context) {
    final resolved = DefaultTextStyle.of(context).style.merge(style);
    Text plain() => Text(
          text,
          style: style,
          maxLines: 1,
          softWrap: false,
          textAlign: textAlign,
        );

    return LayoutBuilder(
      builder: (context, box) {
        // No width limit (e.g. inside a Row without Expanded): nothing to fit.
        if (!box.maxWidth.isFinite) return plain();

        final painter = TextPainter(
          text: TextSpan(text: text, style: resolved),
          maxLines: 1,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout();
        final width = painter.width;
        painter.dispose();

        if (width <= box.maxWidth) {
          return Align(alignment: _alignment, widthFactor: 1, child: plain());
        }

        final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
        if (width * minScale <= box.maxWidth || reduceMotion) {
          return FittedBox(
            fit: BoxFit.scaleDown,
            alignment: _alignment,
            child: plain(),
          );
        }

        return _Marquee(text: text, style: style);
      },
    );
  }
}

/// Text on more than one line that never breaks inside a word: when the
/// longest word is wider than the space ("Mitochondria" on a small tile), or
/// there are too many lines for the height, the text gets smaller instead.
class FitWords extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final int? maxLines;

  /// Smallest size for one long word (a web address must not become a dot).
  static const _minScale = 0.6;

  const FitWords(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.start,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final longestWord = painter.minIntrinsicWidth.ceilToDouble();
      painter.dispose();

      return FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: longestWord.clamp(box.maxWidth, box.maxWidth / _minScale),
          child: Text(
            text,
            style: style,
            textAlign: textAlign,
            maxLines: maxLines,
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
          ),
        ),
      );
    },
  );
}

/// Scrolls the text to its end and back, pausing at each side.
class _Marquee extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const _Marquee({required this.text, this.style});

  @override
  State<_Marquee> createState() => _MarqueeState();
}

class _MarqueeState extends State<_Marquee> {
  final _controller = ScrollController();
  bool _running = false;

  static const _pause = Duration(milliseconds: 1600);

  /// Speed: milliseconds per pixel (lower = faster).
  static const _msPerPixel = 28;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loop());
  }

  @override
  void didUpdateWidget(_Marquee old) {
    super.didUpdateWidget(old);
    // New text: start again from the beginning.
    if (old.text != widget.text && _controller.hasClients) {
      _controller.jumpTo(0);
    }
  }

  Future<void> _loop() async {
    if (_running) return;
    _running = true;
    while (mounted) {
      await Future.delayed(_pause);
      if (!mounted || !_controller.hasClients) break;
      final end = _controller.position.maxScrollExtent;
      if (end <= 0) break;

      final duration = Duration(milliseconds: (end * _msPerPixel).round().clamp(600, 8000));
      await _controller.animateTo(end, duration: duration, curve: Curves.easeInOut);
      await Future.delayed(_pause);
      if (!mounted || !_controller.hasClients) break;
      await _controller.animateTo(0, duration: duration, curve: Curves.easeInOut);
    }
    _running = false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Soft fade on both edges so the cut-off text looks intentional.
    return ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
        stops: [0, 0.05, 0.95, 1],
      ).createShader(rect),
      blendMode: BlendMode.dstIn,
      child: SingleChildScrollView(
        controller: _controller,
        scrollDirection: Axis.horizontal,
        // Users can still drag it themselves.
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Text(widget.text, style: widget.style, maxLines: 1, softWrap: false),
      ),
    );
  }
}
