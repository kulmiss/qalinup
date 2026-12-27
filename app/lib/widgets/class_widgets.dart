import 'package:flutter/material.dart';

import '../Utils/app_errors.dart';
import '../Utils/app_logger.dart';
import '../l10n/l10n.dart';

/// Small parts shared by the class screens.
class ClassCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  const ClassCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(14),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    return Material(
      color: theme.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: (dark ? Colors.white : Colors.black).withValues(
            alpha: dark ? 0.1 : 0.08,
          ),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// The square icon in front of a class or a set.
class ClassIcon extends StatelessWidget {
  final IconData icon;

  const ClassIcon(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 24),
    );
  }
}

/// Icon, title, text and maybe a button in the middle of the screen.
class ClassMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? text;
  final String? button;
  final VoidCallback? onPressed;

  const ClassMessage({
    super.key,
    required this.icon,
    required this.title,
    this.text,
    this.button,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: scheme.primary),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (text != null) ...[
            const SizedBox(height: 6),
            Text(text!, textAlign: TextAlign.center, style: classSubtext(context)),
          ],
          if (button != null) ...[
            const SizedBox(height: 18),
            FilledButton(onPressed: onPressed, child: Text(button!)),
          ],
        ],
      ),
    );
  }
}

TextStyle classSubtext(BuildContext context) => TextStyle(
  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
  fontSize: 14,
  height: 1.35,
);

TextStyle classTitle(BuildContext context) => TextStyle(
  color: Theme.of(context).colorScheme.onSurface,
  fontSize: 16,
  fontWeight: FontWeight.w700,
);

String studentsText(int n) => n == 1 ? tr('1 student') : trf('{0} students', [n]);

String setsText(int n) => n == 1 ? tr('1 set') : trf('{0} sets', [n]);

String cardsText(int n) => n == 1 ? tr('1 card') : trf('{0} cards', [n]);

/// "Are you sure?" with a red button. True when they are.
Future<bool> confirmClassAction(
  BuildContext context, {
  required String title,
  required String text,
  required String button,
}) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(tr('Cancel')),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
          child: Text(button),
        ),
      ],
    ),
  );
  return yes == true;
}

/// Bottom sheet with one text field (class name or class code). It stays
/// open, with the reason, when [onSubmit] fails; returns its result.
class ClassTextSheet<T> extends StatefulWidget {
  final String title;
  final String label;
  final String button;
  final String? note;
  final String initial;
  final int maxLength;
  final bool isCode;
  final Future<T> Function(String text) onSubmit;

  const ClassTextSheet({
    super.key,
    required this.title,
    required this.label,
    required this.button,
    required this.maxLength,
    required this.onSubmit,
    this.note,
    this.initial = '',
    this.isCode = false,
  });

  Future<T?> show(BuildContext context) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => this,
  );

  @override
  State<ClassTextSheet<T>> createState() => _ClassTextSheetState<T>();
}

class _ClassTextSheetState<T> extends State<ClassTextSheet<T>> {
  late final _text = TextEditingController(text: widget.initial);
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final value = _text.text.trim();
    if (_busy || value.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await widget.onSubmit(value);
      if (mounted) Navigator.pop(context, result);
    } catch (e) {
      AppLogger.w('"${widget.title}" failed: $e', 'Classes');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = AppErrors.friendly(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _text,
            autofocus: true,
            enabled: !_busy,
            maxLength: widget.maxLength,
            autocorrect: !widget.isCode,
            enableSuggestions: !widget.isCode,
            textCapitalization: widget.isCode
                ? TextCapitalization.characters
                : TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: widget.label,
              errorText: _error,
              errorMaxLines: 3,
              counterText: widget.isCode ? '' : null,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          if (widget.note != null) ...[
            const SizedBox(height: 8),
            Text(widget.note!, style: classSubtext(context)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy || _text.text.trim().isEmpty ? null : _submit,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(widget.button),
          ),
        ],
      ),
    );
  }
}
