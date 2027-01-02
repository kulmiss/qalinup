import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A small tip bubble that points at [child] and shows only once per
/// install (first time the user sees that part of the app).
///
/// - Waits [delay] after the screen opens, and only shows while its page
///   is the one on top (never behind a dialog or another screen).
/// - [after]: id of a hint that must have been seen first, so new users
///   get one tip at a time (this one then waits for a later visit).
/// - Tap anywhere to close it. It is remembered right away.
class OneTimeHint extends StatefulWidget {
  final String id;
  final String message;
  final Widget child;
  final Duration delay;
  final String? after;
  final bool preferBelow;
  final double verticalOffset;

  const OneTimeHint({
    super.key,
    required this.id,
    required this.message,
    required this.child,
    this.delay = const Duration(milliseconds: 1200),
    this.after,
    this.preferBelow = true,
    this.verticalOffset = 28,
  });

  static String _key(String id) => 'hint_seen_$id';

  /// For testing: show every hint again.
  static Future<void> resetAll() async {
    final prefs = await SharedPreferences.getInstance();
    for (final k in prefs.getKeys().where((k) => k.startsWith('hint_seen_'))) {
      await prefs.remove(k);
    }
  }

  @override
  State<OneTimeHint> createState() => _OneTimeHintState();
}

class _OneTimeHintState extends State<OneTimeHint> {
  final _tooltip = GlobalKey<TooltipState>();

  @override
  void initState() {
    super.initState();
    _maybeShow();
  }

  Future<void> _maybeShow() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(OneTimeHint._key(widget.id)) == true) return;
      final after = widget.after;
      if (after != null && prefs.getBool(OneTimeHint._key(after)) != true) {
        return;
      }

      await Future.delayed(widget.delay);

      // Wait (up to ~30 s) until this screen is the one on top.
      for (var i = 0; i < 30; i++) {
        if (!mounted) return;
        final route = ModalRoute.of(context);
        if (route == null || route.isCurrent) break;
        await Future.delayed(const Duration(seconds: 1));
      }
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (route != null && !route.isCurrent) return;

      final shown = _tooltip.currentState?.ensureTooltipVisible() ?? false;
      if (shown) await prefs.setBool(OneTimeHint._key(widget.id), true);
    } catch (_) {
      // A tip is never worth a crash.
    }
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF4255FF);

    return Tooltip(
      key: _tooltip,
      message: widget.message,
      triggerMode: TooltipTriggerMode.manual,
      showDuration: const Duration(seconds: 6),
      preferBelow: widget.preferBelow,
      verticalOffset: widget.verticalOffset,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      textStyle: const TextStyle(
        fontFamily: 'Hurme',
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      child: widget.child,
    );
  }
}
