import 'package:flutter/material.dart';

import '../Utils/constants.dart';
import '../l10n/l10n.dart';

/// Gold "verified" tick shown next to Ilays Plus members' names.
class PlusTick extends StatelessWidget {
  final double size;

  const PlusTick({super.key, this.size = 16});

  static const color = Color(0xFFF5B400);

  @override
  Widget build(BuildContext context) => Tooltip(
    message: trf('{0} Plus member', [Constants.appNameStill]),
    child: Icon(Icons.verified_rounded, size: size, color: color),
  );
}

/// A user's name with the Plus tick after it (when [isPremium]).
/// Long names ellipsize; the tick always stays visible.
class NameWithTick extends StatelessWidget {
  final String name;
  final bool isPremium;
  final TextStyle? style;
  final int maxLines;

  const NameWithTick(
    this.name, {
    super.key,
    required this.isPremium,
    this.style,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final fontSize =
        style?.fontSize ?? DefaultTextStyle.of(context).style.fontSize ?? 14;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
        if (isPremium) ...[
          SizedBox(width: fontSize * 0.25),
          PlusTick(size: fontSize * 1.05),
        ],
      ],
    );
  }
}
