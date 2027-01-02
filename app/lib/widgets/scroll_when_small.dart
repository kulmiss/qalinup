import 'package:flutter/material.dart';

/// Centers [child]. When it doesn't fit (small phone, big letters, open
/// keyboard) it scrolls, instead of being cut off at the bottom.
class ScrollWhenSmall extends StatelessWidget {
  final Widget child;

  const ScrollWhenSmall({super.key, required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    // Inside a list there is no height to fill, and the list scrolls.
    builder: (_, box) => !box.hasBoundedHeight
        ? child
        : SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
              child: child,
            ),
          ),
  );
}
