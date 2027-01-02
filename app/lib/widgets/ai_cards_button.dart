import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../Utils/app_logger.dart';
import '../Utils/app_routes.dart';
import '../Utils/app_toast.dart';
import '../l10n/l10n.dart';
import '../services/ai_cards_service.dart';
import '../Utils/app_theme.dart';

enum _Source { camera, gallery, pdf }

/// "Make cards from photo or PDF" on the create-set screen. Hidden until
/// the server says the feature is on (older servers never do).
class AiCardsButton extends StatefulWidget {
  /// The cards the user checked and kept.
  final void Function(List<AiCard> cards) onCards;

  const AiCardsButton({super.key, required this.onCards});

  @override
  State<AiCardsButton> createState() => _AiCardsButtonState();
}

class _AiCardsButtonState extends State<AiCardsButton> {
  /// A double tap must not open two pickers.
  bool _busy = false;

  Future<void> _tap(AiUsage usage) async {
    if (_busy) return;
    _busy = true;
    try {
      File? file;
      if (!usage.used) {
        final source = await _askSource();
        if (source == null || !mounted) return;
        file = await _pick(source);
        if (file == null || !mounted) return;
      }
      final cards = await AppRoutes.openAiCards(context, file);
      if (cards != null && cards.isNotEmpty && mounted) widget.onCards(cards);
    } finally {
      _busy = false;
    }
  }

  Future<File?> _pick(_Source source) async {
    try {
      return await switch (source) {
        _Source.camera => AiCardsService.pickPhoto(ImageSource.camera),
        _Source.gallery => AiCardsService.pickPhoto(ImageSource.gallery),
        _Source.pdf => AiCardsService.pickPdf(),
      };
    } catch (e) {
      AppLogger.w('Pick failed: $e', 'AiCards');
      if (mounted) AppToast.error(context, tr("Couldn't open the file"));
      return null;
    }
  }

  Future<_Source?> _askSource() => showModalBottomSheet<_Source>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(tr('Take a photo')),
              onTap: () => Navigator.pop(ctx, _Source.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(tr('Choose from gallery')),
              onTap: () => Navigator.pop(ctx, _Source.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: Text(tr('Choose a PDF')),
              subtitle: Text(tr('Up to 20 pages')),
              onTap: () => Navigator.pop(ctx, _Source.pdf),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<AiUsage?>(
    valueListenable: AiCardsService.usage,
    builder: (context, usage, _) {
      if (usage == null || !usage.enabled) return const SizedBox.shrink();
      final scheme = Theme.of(context).colorScheme;
      final radius = BorderRadius.circular(12);

      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Material(
          color: scheme.primary.withValues(alpha: 0.10),
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () => _tap(usage),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: AppTheme.accentText(context)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr('Make cards from photo or PDF'),
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          usage.label,
                          style: TextStyle(
                            color: scheme.onSurface.withValues(alpha: 0.65),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: scheme.onSurface.withValues(alpha: 0.5),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
