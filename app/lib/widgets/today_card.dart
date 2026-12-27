import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/offline_queue.dart';
import 'auto_text.dart';

/// "Today" on home, under the greeting: cards waiting for a review.
/// Takes no space when there is nothing to show.
class TodayCard extends StatelessWidget {
  /// Cards due for review (GET /home "review.due").
  final int reviewDue;
  final VoidCallback onReview;

  const TodayCard({super.key, required this.reviewDue, required this.onReview});

  static const _accent = Color(0xFF4255FF);

  @override
  Widget build(BuildContext context) {
    if (reviewDue <= 0) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? scheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: theme.dividerTheme.color ?? scheme.outlineVariant,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: _accent.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: _reviewRow(theme),
      ),
    );
  }

  Widget _reviewRow(ThemeData theme) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: _accent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.style_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AutoText(
                reviewDue == 1
                    ? tr('1 card to review')
                    : trf('{0} cards to review', [reviewDue]),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              AutoText(
                tr('Before you forget them'),
                style: TextStyle(
                  color: theme.textTheme.bodyMedium?.color,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: onReview,
          style: FilledButton.styleFrom(
            backgroundColor: _accent,
            foregroundColor: Colors.white,
            elevation: 0,
            minimumSize: const Size(0, 42),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: Text(
            tr('Review'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}

/// Small line on home while study results wait for internet.
class UnsentStudyHint extends StatelessWidget {
  const UnsentStudyHint({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).textTheme.bodyMedium?.color;
    return ValueListenableBuilder<int>(
      valueListenable: OfflineQueue.pending,
      builder: (_, n, _) => n == 0
          ? const SizedBox.shrink()
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Row(
                children: [
                  Icon(Icons.cloud_upload_outlined, size: 16, color: color),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      n == 1
                          ? tr("1 study result will be saved when you're online")
                          : trf(
                              "{0} study results will be saved when you're online",
                              [n],
                            ),
                      style: TextStyle(
                        color: color,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
