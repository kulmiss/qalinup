import 'package:flutter/material.dart';

import '../Utils/app_confetti.dart';

/// Plays a short confetti burst once when this widget first shows up.
/// Wrap a game's result view with it:
///
///   _done ? CelebrateOnShow(child: _result()) : _board()
///
/// Playing again and finishing again shows it again (new widget state).
class CelebrateOnShow extends StatefulWidget {
  final Widget child;

  /// false = no confetti (e.g. a low score).
  final bool enabled;

  const CelebrateOnShow({super.key, required this.child, this.enabled = true});

  @override
  State<CelebrateOnShow> createState() => _CelebrateOnShowState();
}

class _CelebrateOnShowState extends State<CelebrateOnShow> {
  @override
  void initState() {
    super.initState();
    if (!widget.enabled) return;

    // After the result page is on screen, so it lands on top of it.
    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      AppConfetti.blast(context, preset: AppConfettiPreset.topCorners);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
