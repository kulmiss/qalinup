import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/today_info.dart';
import '../services/offline_queue.dart';
import 'auto_text.dart';
import '../Utils/app_theme.dart';

/// "Today" on home, under the greeting: cards waiting for a review, the
/// daily goal and the streak freezes. Takes no space when there is
/// nothing to show.
class TodayCard extends StatelessWidget {
  /// Cards due for review (GET /home "review.due").
  final int reviewDue;
  final VoidCallback onReview;

  /// Today's numbers. Null (older server) = no goal part.
  final TodayInfo? today;

  /// Cards a day, null = no goal picked.
  final int? goal;

  /// Days in a row; freezes only mean something with a streak.
  final int streak;
  final VoidCallback? onPickGoal;

  const TodayCard({
    super.key,
    required this.reviewDue,
    required this.onReview,
    this.today,
    this.goal,
    this.streak = 0,
    this.onPickGoal,
  });

  static const _accent = Color(0xFF4255FF);
  static const _green = Color(0xFF18AE79);

  @override
  Widget build(BuildContext context) {
    final info = today;
    if (reviewDue <= 0 && info == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Container(
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? scheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: border, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: _accent.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (reviewDue > 0) _reviewRow(theme),
            if (reviewDue > 0 && info != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: border),
              ),
            if (info != null) ...[
              goal == null ? _noGoal(theme) : _goalRow(theme, info.done, goal!),
              if (streak > 0) ...[
                const SizedBox(height: 8),
                Text(
                  _freezeText(info),
                  style: TextStyle(
                    color: theme.textTheme.bodyMedium?.color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  static String _freezeText(TodayInfo info) => switch (info.freezesLeft) {
    0 => tr('❄️ Streak freeze used this week'),
    1 => tr('❄️ 1 streak freeze left this week'),
    final n => trf('❄️ {0} streak freezes left this week', [n]),
  };

  Widget _noGoal(ThemeData theme) => TextButton.icon(
    onPressed: onPickGoal,
    style: TextButton.styleFrom(
      foregroundColor: AppTheme.readable(theme, _accent),
      backgroundColor: _accent.withValues(alpha: 0.08),
      minimumSize: const Size.fromHeight(44),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    icon: const Icon(Icons.flag_rounded, size: 20),
    label: AutoText(
      tr('Set a daily goal'),
      style: const TextStyle(fontWeight: FontWeight.w800),
    ),
  );

  Widget _goalRow(ThemeData theme, int done, int goal) {
    final reached = done >= goal;
    final color = reached ? _green : _accent;
    final text = theme.colorScheme.onSurface;

    return InkWell(
      onTap: onPickGoal,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.flag_rounded, size: 20, color: AppTheme.readable(theme, color)),
              const SizedBox(width: 8),
              Expanded(
                child: AutoText(
                  reached
                      ? tr('Daily goal reached! 🎉')
                      : trf('{0} / {1} cards today', [done, goal]),
                  style: TextStyle(
                    color: text,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (reached)
                Text(
                  '$done / $goal',
                  style: TextStyle(
                    color: AppTheme.readable(theme, color),
                    fontWeight: FontWeight.w800,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (done / goal).clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor: text.withValues(alpha: 0.08),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewRow(ThemeData theme) => LayoutBuilder(
    builder: (context, box) {
      final button = _reviewButton();
      // Small phone or big text: the button goes under the text.
      final narrow = box.maxWidth < MediaQuery.textScalerOf(context).scale(260);
      final row = _reviewText(theme, narrow ? null : button);
      if (!narrow) return row;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [row, const SizedBox(height: 12), button],
      );
    },
  );

  Widget _reviewText(ThemeData theme, Widget? button) {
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
              Text(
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
              Text(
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
        if (button != null) ...[const SizedBox(width: 10), button],
      ],
    );
  }

  Widget _reviewButton() => FilledButton(
    onPressed: onReview,
    style: FilledButton.styleFrom(
      backgroundColor: _accent,
      foregroundColor: Colors.white,
      elevation: 0,
      minimumSize: const Size(0, 42),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Text(
      tr('Review'),
      style: const TextStyle(fontWeight: FontWeight.w800),
    ),
  );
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
