import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../Utils/app_routes.dart';
import '../services/api_service.dart';
import 'wall_dialog.dart';
import '../l10n/l10n.dart';

/// Shown when the server is in maintenance mode (HTTP 503).
/// No buttons: it checks the server by itself every 30 seconds (and when
/// the countdown ends) and reloads the app as soon as it's back.
class MaintenanceDialog extends StatefulWidget {
  final String title;
  final String message;
  final String? until;

  const MaintenanceDialog({
    super.key,
    required this.title,
    required this.message,
    this.until,
  });

  static bool _showing = false;

  /// Safe to call many times; only one dialog is ever on screen.
  static Future<void> show({
    required String title,
    required String message,
    String? until,
  }) async {
    if (_showing) return;
    _showing = true;
    await showWallDialog(
      MaintenanceDialog(title: title, message: message, until: until),
    );
    _showing = false;
  }

  @override
  State<MaintenanceDialog> createState() => _MaintenanceDialogState();
}

class _MaintenanceDialogState extends State<MaintenanceDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  )..repeat();

  /// End time from the server ("until"), in the phone's time zone.
  late final DateTime? _end =
      DateTime.tryParse(widget.until?.trim() ?? '')?.toLocal();
  Duration _left = Duration.zero;

  Timer? _clock;
  Timer? _poll;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    if (_end != null) {
      _tick();
      _clock = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    }
    _poll = Timer.periodic(const Duration(seconds: 30), (_) => _check());
  }

  @override
  void dispose() {
    _spin.dispose();
    _clock?.cancel();
    _poll?.cancel();
    super.dispose();
  }

  void _tick() {
    final left = _end!.difference(DateTime.now());
    if (!left.isNegative) {
      if (mounted) setState(() => _left = left);
      return;
    }
    _clock?.cancel();
    if (!mounted) return;
    setState(() => _left = Duration.zero);
    _check(); // time's up: see if we're back
  }

  /// Quietly asks the server; reloads the app once maintenance is over.
  Future<void> _check() async {
    if (_checking) return;
    _checking = true;
    try {
      await ApiService().get('user/me', useSaved: false, requireAuth: true);
    } catch (e) {
      // No answer at all (no internet) says nothing either.
      final stillDown = e is! ApiException || (e.statusCode ?? 500) >= 500;
      _checking = false;
      if (stillDown) return;
    }

    if (!mounted) return;
    AppRoutes.restart();
  }

  @override
  Widget build(BuildContext context) {
    return WallDialogShell(
      title: widget.title,
      message: widget.message,
      // Two gears turning in opposite directions
      art: AnimatedBuilder(
        animation: _spin,
        builder: (_, _) {
          final a = _spin.value * 2 * math.pi;
          return SizedBox(
            width: 120,
            height: 100,
            child: Stack(
              children: [
                Positioned(
                  left: 10,
                  top: 14,
                  child: Transform.rotate(
                    angle: a,
                    child: const Icon(
                      Icons.settings_rounded,
                      size: 70,
                      color: Colors.white,
                    ),
                  ),
                ),
                Positioned(
                  right: 6,
                  top: 4,
                  child: Transform.rotate(
                    angle: -a * 1.6,
                    child: const Icon(
                      Icons.settings_rounded,
                      size: 42,
                      color: WallColors.yellow,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      children: [
        if (_end != null) ...[
          const SizedBox(height: 22),
          _Countdown(left: _left),
        ],
        const SizedBox(height: 22),
        _Pulse(
          label: _end != null && _left == Duration.zero
              ? tr('Almost done, reconnecting…')
              : tr("We'll reconnect you automatically"),
        ),
      ],
    );
  }
}

/// Big HH : MM : SS boxes (days added when over 24h).
class _Countdown extends StatelessWidget {
  final Duration left;

  const _Countdown({required this.left});

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final days = left.inDays;
    final parts = [
      if (days > 0) (days.toString(), tr('DAYS')),
      (two(left.inHours % 24), tr('HRS')),
      (two(left.inMinutes % 60), tr('MIN')),
      (two(left.inSeconds % 60), tr('SEC')),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < parts.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          _TimeBox(value: parts[i].$1, label: parts[i].$2),
        ],
      ],
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String value;
  final String label;

  const _TimeBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [WallColors.indigo, WallColors.purple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: WallColors.indigo.withValues(alpha: 0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, -0.3),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
          // Shrinks long labels ("ILBIRIQSI") to fit the 56px box.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small pulsing yellow dot + text: shows the app is still trying.
class _Pulse extends StatefulWidget {
  final String label;

  const _Pulse({required this.label});

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sub = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FadeTransition(
          opacity: Tween(begin: 0.3, end: 1.0).animate(_c),
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: WallColors.yellow,
              shape: BoxShape.circle,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            widget.label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: sub,
            ),
          ),
        ),
      ],
    );
  }
}
