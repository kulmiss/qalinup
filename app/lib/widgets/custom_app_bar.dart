import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import 'auto_text.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget? leading;
  final Widget? title;
  final List<Widget>? trailing;
  final Color? backgroundColor;
  final double horizontalPadding;
  final double verticalPadding;
  final double trailingSpacing;
  final bool showBackButton;
  final VoidCallback? onBackPressed;
  final double customHeight; // <-- Added adjustable height parameter

  const CustomAppBar({
    super.key,
    this.leading,
    this.title,
    this.trailing,
    this.backgroundColor,
    this.horizontalPadding = 16.0,
    this.verticalPadding = 4.0,
    this.trailingSpacing = 4.0,
    this.showBackButton = false,
    this.onBackPressed,
    this.customHeight =
        kToolbarHeight, // Default to standard toolbar height (~56.0)
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDarkMode = theme.brightness == Brightness.dark;

    final Color onContentColor = theme.colorScheme.onSurface;

    return Container(
      color: backgroundColor ?? Colors.transparent,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDarkMode
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: verticalPadding,
            ),
            child: SizedBox(
              height: customHeight, // <-- Applied custom height here
              child: IconTheme(
                data: IconThemeData(color: onContentColor),
                child: DefaultTextStyle(
                  style: theme.textTheme.titleMedium!.copyWith(
                    color: onContentColor,
                  ),
                  child: Row(
                    children: [
                      if (showBackButton)
                        AppBarCircularButton(
                          icon: Icons.arrow_back_ios_new_rounded,
                          iconSize: 20,
                          onPressed:
                              onBackPressed ??
                              () => Navigator.of(context).pop(),
                          tooltip: tr("Back"),
                        ),
                      ?leading,
                      // <-- Fixed syntax error here
                      if (title != null)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12.0,
                            ),
                            child: DefaultTextStyle(
                              style:
                                  theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: theme.colorScheme.onSurface,
                                  ) ??
                                  const TextStyle(),
                              // A plain Text title becomes AutoText: shrinks or
                              // scrolls instead of "…" when it's long (Somali).
                              child: _autoTitle(title!),
                            ),
                          ),
                        )
                      // A leading that fills the row needs no empty space.
                      else if (leading is! Expanded)
                        const Spacer(),
                      if (trailing != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: _buildTightTrailing(trailing!),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static Widget _autoTitle(Widget title) {
    if (title is Text && title.data != null) {
      return AutoText(title.data!, style: title.style);
    }
    return title;
  }

  List<Widget> _buildTightTrailing(List<Widget> widgets) {
    final List<Widget> result = [];
    for (int i = 0; i < widgets.length; i++) {
      result.add(widgets[i]);
      if (i != widgets.length - 1) {
        result.add(SizedBox(width: trailingSpacing));
      }
    }
    return result;
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(customHeight + (verticalPadding * 2));
}

class AppBarCircularButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? color;
  final double size;
  final double iconSize;
  final double dim;
  final EdgeInsetsGeometry? margin;

  const AppBarCircularButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.color,
    this.size = 40.0,
    this.iconSize = 20.0,
    this.dim = 0,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = color ?? theme.colorScheme.onSurface;

    Widget result = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: dim),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(icon, size: iconSize, color: iconColor),
      ),
    );

    if (onPressed != null) {
      result = InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: result,
      );
    }

    if (margin != null) {
      result = Padding(padding: margin!, child: result);
    }

    if (tooltip != null) {
      result = Tooltip(message: tooltip!, child: result);
    }

    return result;
  }
}
