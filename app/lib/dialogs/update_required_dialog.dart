import 'package:flutter/material.dart';

import '../services/app_review_service.dart';
import 'wall_dialog.dart';
import '../l10n/l10n.dart';

/// Shown when the server says this app version is too old (HTTP 426).
/// Can't be dismissed: the only way forward is updating.
class UpdateRequiredDialog extends StatefulWidget {
  final String title;
  final String message;

  const UpdateRequiredDialog({
    super.key,
    required this.title,
    required this.message,
  });

  static bool _showing = false;

  /// Safe to call many times; only one dialog is ever on screen.
  static Future<void> show({
    required String title,
    required String message,
  }) async {
    if (_showing) return;
    _showing = true;
    await showWallDialog(UpdateRequiredDialog(title: title, message: message));
    _showing = false;
  }

  @override
  State<UpdateRequiredDialog> createState() => _UpdateRequiredDialogState();
}

class _UpdateRequiredDialogState extends State<UpdateRequiredDialog>
    with SingleTickerProviderStateMixin {
  // Arrow bobbing down into the phone, over and over.
  late final AnimationController _bob = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _bob.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WallDialogShell(
      title: widget.title,
      message: widget.message,
      art: SizedBox(
        width: 90,
        height: 110,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Phone
            Container(
              width: 62,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 10,
              child: Container(
                width: 18,
                height: 4,
                decoration: BoxDecoration(
                  color: WallColors.navy.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            // Bobbing arrow
            AnimatedBuilder(
              animation: _bob,
              builder: (_, child) => Transform.translate(
                offset: Offset(
                  0,
                  -6 + 10 * Curves.easeInOut.transform(_bob.value),
                ),
                child: child,
              ),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [WallColors.indigo, WallColors.purple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_downward_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            // "New" badge
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: WallColors.yellow,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tr('NEW'),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    color: WallColors.navy,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      children: [
        SizedBox(height: 24),
        WallButton(
          label: tr('Update now'),
          icon: Icons.download_rounded,
          onTap: AppReviewService.openStore,
        ),
      ],
    );
  }
}
