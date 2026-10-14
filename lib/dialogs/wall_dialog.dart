import 'package:flutter/material.dart';

import '../Utils/nav.dart';

/// Shared look for the full-stop dialogs (maintenance, update required):
/// navy-to-indigo header with an animated picture, then title, message
/// and whatever the dialog adds below. Same colours as the Premium screen.
class WallColors {
  static const indigo = Color(0xFF4255FF);
  static const indigoDark = Color(0xFF2E3BC7);
  static const purple = Color(0xFF7B61FF);
  static const navy = Color(0xFF0A092D);
  static const yellow = Color(0xFFFFCD1F);
}

/// Opens [child] as a dialog that can't be closed, with a pop-in animation.
Future<void> showWallDialog(Widget child) async {
  final ctx = rootNavigatorKey.currentContext;
  if (ctx == null) return;

  await showGeneralDialog<void>(
    context: ctx,
    barrierDismissible: false,
    barrierColor: WallColors.navy.withValues(alpha: 0.7),
    transitionDuration: const Duration(milliseconds: 350),
    pageBuilder: (_, _, _) => child,
    transitionBuilder: (_, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(begin: 0.85, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class WallDialogShell extends StatelessWidget {
  final Widget art;
  final String title;
  final String message;
  final List<Widget> children;

  const WallDialogShell({
    super.key,
    required this.art,
    required this.title,
    required this.message,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final card = theme.cardTheme.color ?? theme.colorScheme.surface;
    final text = theme.colorScheme.onSurface;
    final sub = text.withValues(alpha: 0.65);

    return PopScope(
      canPop: false,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Material(
            color: card,
            borderRadius: BorderRadius.circular(32),
            clipBehavior: Clip.antiAlias,
            elevation: 16,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ---------- Header ----------
                  Container(
                    height: 156,
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [WallColors.navy, WallColors.indigo],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        const Positioned(
                          top: -36,
                          right: -24,
                          child: _Bubble(size: 120, color: WallColors.purple),
                        ),
                        const Positioned(
                          bottom: -46,
                          left: -20,
                          child: _Bubble(size: 130, color: WallColors.indigo),
                        ),
                        const Positioned(
                          top: 22,
                          left: 34,
                          child: _Spark(size: 10),
                        ),
                        const Positioned(
                          bottom: 30,
                          right: 40,
                          child: _Spark(size: 7),
                        ),
                        art,
                      ],
                    ),
                  ),

                  // ---------- Body ----------
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
                    child: Column(
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: text,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          message,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.45,
                            color: sub,
                          ),
                        ),
                        ...children,
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  final Color color;

  const _Bubble({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.35),
      ),
    );
  }
}

class _Spark extends StatelessWidget {
  final double size;

  const _Spark({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: WallColors.yellow,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// The app's indigo button with a pressed-in bottom lip.
class WallButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const WallButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  State<WallButton> createState() => _WallButtonState();
}

class _WallButtonState extends State<WallButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        height: 56,
        width: double.infinity,
        transform: Matrix4.translationValues(0, _down ? 3 : 0, 0),
        decoration: BoxDecoration(
          color: WallColors.indigo,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: WallColors.indigoDark,
              offset: Offset(0, _down ? 1 : 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(widget.icon, color: Colors.white, size: 22),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                widget.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
