import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/app_routes.dart';
import '../Utils/app_toast.dart';
import '../l10n/l10n.dart';
import '../models/study_set.dart';
import '../services/card_progress_service.dart';
import 'flip_card.dart';
import 'post_card.dart';
import 'topic_picker.dart';
import 'auto_text.dart';
import '../Utils/app_theme.dart';
import '../l10n/counts.dart';

// ===================== card_group =====================

/// Same colours as the flashcards screen.
const masteredGreen = Color(0xFF18AE79);
const learningOrange = Color(0xFFFF8A00);
const starGold = Color(0xFFFFB800);

/// Progress group of a card: Not studied · Still learning · Mastered.
enum CardGroup {
  notStudied('Not studied', Icons.radio_button_unchecked_rounded),
  learning('Still learning', Icons.timelapse_rounded),
  mastered('Mastered', Icons.check_circle_rounded);

  final String label;
  final IconData icon;

  const CardGroup(this.label, this.icon);

  Color color(Color subtext) => switch (this) {
    CardGroup.mastered => masteredGreen,
    CardGroup.learning => learningOrange,
    CardGroup.notStudied => subtext,
  };

  /// Group of [card] given cardId -> 'mastered' | 'learning'.
  static CardGroup of(Flashcard card, Map<int, String> status) =>
      switch (status[card.id]) {
        CardProgressService.mastered => CardGroup.mastered,
        CardProgressService.learning => CardGroup.learning,
        _ => CardGroup.notStudied,
      };

  static int count(
      List<Flashcard> cards,
      Map<int, String> status,
      CardGroup g,
      ) => cards.where((c) => of(c, status) == g).length;
}

/// Shared theme lookup used by the study-set widgets.
Color subtextOf(ThemeData theme) =>
    theme.textTheme.bodyMedium?.color ?? theme.colorScheme.onSurfaceVariant;

Color borderOf(ThemeData theme) =>
    theme.dividerTheme.color ?? theme.colorScheme.outlineVariant;

Color cardColorOf(ThemeData theme) =>
    theme.cardTheme.color ?? theme.colorScheme.surface;

// ===================== set_bits =====================

/// Tiny round separator: "Author · 12 terms · 🌐"
class MetaDot extends StatelessWidget {
  final Color color;

  const MetaDot({super.key, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Container(
      width: 3,
      height: 3,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

/// Carousel position: dots, or "3 / 24" when there are many cards.
class PageDots extends StatelessWidget {
  final int count;
  final int index;
  final Color color;

  const PageDots({
    super.key,
    required this.count,
    required this.index,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (count > 12) {
      return Center(
        child: Text(
          '${index + 1} / $count',
          style: TextStyle(color: color, fontWeight: FontWeight.w800),
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 18 : 6,
            height: 6,
            decoration: BoxDecoration(
              color: i == index ? color : color.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

// ===================== card_image =====================

/// A card's image with rounded corners, a soft placeholder while loading
/// and a quiet icon if it can't load. Use for thumbnails and previews.
class CardImage extends StatelessWidget {
  final String url;
  final double? width;
  final double? height;
  final double radius;
  final BoxFit fit;

  const CardImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.radius = 12,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final soft = scheme.onSurface.withValues(alpha: 0.06);

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CachedNetworkImage(
        imageUrl: url,
        width: width,
        height: height,
        fit: fit,
        fadeInDuration: const Duration(milliseconds: 200),
        placeholder: (_, _) =>
            Container(width: width, height: height, color: soft),
        errorWidget: (_, _, _) => Container(
          width: width,
          height: height,
          color: soft,
          alignment: Alignment.center,
          child: Icon(
            Icons.broken_image_outlined,
            size: 20,
            color: scheme.onSurface.withValues(alpha: 0.4),
          ),
        ),
      ),
    );
  }
}

// ===================== mode_group =====================

class StudyMode {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  /// You've played this mode on this set (shows a green ✓).
  final bool done;

  /// Played once and you're not on Ilays Plus: shows a 🔒 and
  /// [onTap] should open the Premium screen.
  final bool locked;

  /// Gold "🏆 …" chip next to the title (games with a leaderboard).
  final String? badge;

  const StudyMode({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.done = false,
    this.locked = false,
    this.badge,
  });
}

/// Study modes as one grouped card with rows, like Quizlet's list.
class ModeGroup extends StatelessWidget {
  final List<StudyMode> modes;
  final bool enabled;

  const ModeGroup({super.key, required this.modes, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final border = borderOf(theme);
    final subtext = subtextOf(theme);
    final done = modes.where((m) => m.done).length;
    final all = done == modes.length && modes.isNotEmpty;

    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- "Study modes · 3 of 6 played" + progress ----
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
            child: Row(
              children: [
                Expanded(
                  child: FitWords(
                    tr('Study modes'),
                    style: TextStyle(
                      color: scheme.onSurface,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (done > 0)
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      all ? tr('All played 🎉') : trf('{0} of {1} played', [done, modes.length]),
                      key: ValueKey(done),
                      style: TextStyle(
                        color: AppTheme.readable(theme, masteredGreen),
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (done > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: done / modes.length),
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  builder: (_, v, _) => LinearProgressIndicator(
                    value: v,
                    minHeight: 6,
                    color: masteredGreen,
                    backgroundColor: scheme.onSurface.withValues(alpha: 0.08),
                  ),
                ),
              ),
            ),

          // ---- Mode rows ----
          Container(
            decoration: BoxDecoration(
              color: cardColorOf(theme),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < modes.length; i++) ...[
                  if (i > 0) Divider(height: 1, indent: 70, color: border),
                  _ModeRow(
                    mode: modes[i],
                    enabled: enabled,
                    subtext: subtext,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One study mode row. Played: green icon tile with a ✓ badge,
/// a "Played" chip and a "Play again" hint. Locked: 🔒 badge,
/// a gold "PLUS" chip and an unlock hint.
class _ModeRow extends StatelessWidget {
  final StudyMode mode;
  final bool enabled;
  final Color subtext;

  const _ModeRow({
    required this.mode,
    required this.enabled,
    required this.subtext,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = mode.done;
    final locked = mode.locked;
    final accent = locked
        ? subtext
        : done
        ? masteredGreen
        : scheme.primary;

    return Material(
      color: locked
          ? scheme.onSurface.withValues(alpha: 0.03)
          : done
          ? masteredGreen.withValues(alpha: 0.04)
          : Colors.transparent,
      child: InkWell(
        onTap: enabled ? mode.onTap : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 12, 14),
          child: Row(
            children: [
              // Icon tile, with a ✓ badge once played
              SizedBox(
                width: 44,
                height: 44,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        mode.icon,
                        color: AppTheme.readable(Theme.of(context), accent),
                        size: 22,
                      ),
                    ),
                    if (done || locked)
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 400),
                          curve: Curves.elasticOut,
                          builder: (_, v, child) =>
                              Transform.scale(scale: v, child: child),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: locked ? starGold : masteredGreen,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Theme.of(context).cardColor,
                                width: 2,
                              ),
                            ),
                            child: Icon(
                              locked ? Icons.lock_rounded : Icons.check_rounded,
                              color: Colors.white,
                              size: 12,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: AutoText(
                            mode.title,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (mode.badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: starGold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              mode.badge!,
                              style: const TextStyle(
                                color: Color(0xFFB07800),
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                        if (done || locked) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: (locked ? starGold : masteredGreen)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              locked ? tr('PLUS') : tr('PLAYED'),
                              style: TextStyle(
                                color: locked ? starGold : masteredGreen,
                                fontSize: 9,
                                letterSpacing: 0.6,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      locked
                          ? tr('Played · Unlock unlimited plays with Plus')
                          : mode.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: subtext, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              locked
                  ? const Icon(Icons.lock_rounded, color: starGold, size: 20)
                  : done
                  ? Icon(Icons.replay_rounded, color: subtext, size: 20)
                  : Icon(Icons.chevron_right_rounded, color: subtext),
            ],
          ),
        ),
      ),
    );
  }
}

// ===================== term_tile =====================

/// One card in a list: term on top, definition below (with the card's
/// image as a rounded thumbnail on the right, if it has one).
/// Tap to preview; long-press to copy; ☆ to star.
class TermTile extends StatelessWidget {
  final Flashcard card;
  final CardGroup group;
  final bool starred;
  final VoidCallback onStar;
  final VoidCallback onTap;

  /// Background; defaults to the theme's card colour.
  final Color? color;

  const TermTile({
    super.key,
    required this.card,
    required this.group,
    required this.starred,
    required this.onStar,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);

    return Material(
      color: color ?? cardColorOf(theme),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        onLongPress: () {
          Clipboard.setData(
            ClipboardData(text: '${card.term} — ${card.definition}'),
          );
          AppToast.success(context, tr('Card copied'));
        },
        child: Container(
          width: double.infinity,
          // Less space above and right: the star brings its own (tap area).
          padding: const EdgeInsets.fromLTRB(18, 8, 8, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderOf(theme)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, box) {
                  // Small phone or big text: the tag goes under the term.
                  final narrow =
                      box.maxWidth < MediaQuery.textScalerOf(context).scale(240);
                  final row = Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            card.term,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                      if (!narrow) ...[
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: StatusTag(group: group),
                        ),
                      ],
                      _StarButton(starred: starred, onTap: onStar, idle: subtext),
                    ],
                  );
                  if (!narrow) return row;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [row, StatusTag(group: group)],
                  );
                },
              ),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      card.definition,
                      style: TextStyle(
                        fontSize: 14,
                        color: subtext,
                        height: 1.4,
                      ),
                    ),
                  ),
                  if (card.hasImage) ...[
                    const SizedBox(width: 12),
                    CardImage(
                      url: card.imageUrl!,
                      width: 60,
                      height: 60,
                      radius: 12,
                    ),
                  ],
                  const SizedBox(width: 10),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarButton extends StatelessWidget {
  final bool starred;
  final VoidCallback onTap;
  final Color idle;

  const _StarButton({
    required this.starred,
    required this.onTap,
    required this.idle,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: starred,
    label: tr('Starred'),
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (c, a) => ScaleTransition(
            scale: Tween(
              begin: 0.6,
              end: 1.0,
            ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
            child: c,
          ),
          child: Icon(
            starred ? Icons.star_rounded : Icons.star_border_rounded,
            key: ValueKey(starred),
            size: 24,
            color: starred ? starGold : idle,
          ),
        ),
      ),
      ),
  );
}

/// Small "Mastered / Still learning / Not studied" tag on each card.
class StatusTag extends StatelessWidget {
  final CardGroup group;

  const StatusTag({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = group.color(subtextOf(theme));
    final textColor = AppTheme.readable(theme, color);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(
          alpha: group == CardGroup.notStudied ? 0.08 : 0.14,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(group.icon, size: 12, color: textColor),
            const SizedBox(width: 4),
            Text(
              tr(group.label),
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ===================== progress_card =====================

/// "Your progress": % ring + one tappable row per group.
class ProgressCard extends StatelessWidget {
  final int total;
  final int notStudied;
  final int learning;
  final int mastered;
  final ValueChanged<CardGroup> onSelect;

  /// Study just the cards in a group (shown on rows that have cards).
  final ValueChanged<CardGroup>? onStudy;
  final VoidCallback? onReset;

  const ProgressCard({
    super.key,
    required this.total,
    required this.notStudied,
    required this.learning,
    required this.mastered,
    required this.onSelect,
    this.onStudy,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);
    final pct = total == 0 ? 0.0 : mastered / total;
    final counts = {
      CardGroup.mastered: mastered,
      CardGroup.learning: learning,
      CardGroup.notStudied: notStudied,
    };

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
      decoration: BoxDecoration(
        color: cardColorOf(theme),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderOf(theme)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: pct),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, _) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 7,
                          strokeCap: StrokeCap.round,
                          color: masteredGreen,
                          backgroundColor: scheme.onSurface.withValues(
                            alpha: 0.08,
                          ),
                        ),
                      ),
                    ),
                    Text(
                      '${(pct * 100).round()}%',
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Your progress'),
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      mastered == total
                          ? tr('You’ve mastered every card 🎉')
                          : trf('{0} of {1} cards mastered', [mastered, total]),
                      style: TextStyle(color: subtext, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (final g in counts.keys)
            ProgressRow(
              group: g,
              count: counts[g]!,
              total: total,
              onTap: () => onSelect(g),
              onStudy: onStudy == null || counts[g] == 0
                  ? null
                  : () => onStudy!(g),
            ),
          if (onReset != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReset,
                style: TextButton.styleFrom(foregroundColor: subtext),
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: Text(tr('Reset progress')),
              ),
            ),
        ],
      ),
    );
  }
}

/// Coloured icon · label · bar · count · chevron. Tap to see those cards.
class ProgressRow extends StatelessWidget {
  final CardGroup group;
  final int count;
  final int total;
  final VoidCallback onTap;
  final VoidCallback? onStudy;

  const ProgressRow({
    super.key,
    required this.group,
    required this.count,
    required this.total,
    required this.onTap,
    this.onStudy,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext = subtextOf(theme);
    final color = group.color(subtext);
    final fraction = total == 0 ? 0.0 : count / total;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(group.icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          tr(group.label),
                          style: TextStyle(
                            color: scheme.onSurface,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Text(
                        '$count',
                        style: TextStyle(
                          color: AppTheme.readable(theme, color),
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: fraction),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.easeOutCubic,
                      builder: (_, v, _) => LinearProgressIndicator(
                        value: v,
                        minHeight: 6,
                        color: color,
                        backgroundColor: scheme.onSurface.withValues(
                          alpha: 0.07,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (onStudy != null)
              SizedBox(
                height: 40,
                child: FilledButton.tonal(
                  onPressed: onStudy,
                  style: FilledButton.styleFrom(
                    backgroundColor: color.withValues(alpha: 0.14),
                    foregroundColor: AppTheme.readable(theme, color),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    textStyle: const TextStyle(
                      fontFamily: 'Hurme',
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  child: AutoText(tr('Study')),
                ),
              )
            else
              Icon(Icons.chevron_right_rounded, color: subtext),
          ],
        ),
      ),
    );
  }
}

// ===================== card_preview =====================

/// Tap a card in a list: see it big and flip it (image on the back).
void showCardPreview(BuildContext context, Flashcard card) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 80),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lower on a small phone, so the close button stays on the screen.
          Flexible(
            child: SizedBox(
              // Taller when there's an image to show.
              height: card.hasImage ? 440 : 340,
              child: FlipCard(
                front: card.term,
                back: card.definition,
                backImageUrl: card.imageUrl,
                fontSize: 21,
              ),
            ),
          ),
          const SizedBox(height: 14),
          IconButton.filledTonal(
  tooltip: tr('Close'),
            onPressed: () => Navigator.pop(ctx),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    ),
  );
}

// ===================== sticky_study_button =====================

/// Floating "Study N cards" button over a fading backdrop.
class StickyStudyButton extends StatelessWidget {
  final bool visible;
  final int count;
  final VoidCallback onPressed;

  const StickyStudyButton({
    super.key,
    required this.visible,
    required this.count,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    const dur = Duration(milliseconds: 420);

    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOutCubic,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [bg.withValues(alpha: 0), bg.withValues(alpha: 0.85), bg],
              stops: const [0, 0.45, 1],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 36, 16, 0),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AnimatedSlide(
                offset: visible ? Offset.zero : const Offset(0, 0.6),
                duration: dur,
                curve: Curves.easeOutCubic,
                child: AnimatedScale(
                  scale: visible ? 1 : 0.94,
                  duration: dur,
                  curve: Curves.easeOutCubic,
                  child: SizedBox(
                    height: 48,
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onPressed,
                      icon: const Icon(Icons.style_rounded),
                      label: AutoText(
                        trf('Study {0}', [cardsText(count)]),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ===================== set_header =====================

/// Title, author · terms · visibility, topics and description.
class SetHeader extends StatelessWidget {
  final StudySet set;
  final int count;
  final VoidCallback? onAuthorTap;

  const SetHeader({
    super.key,
    required this.set,
    required this.count,
    this.onAuthorTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.colorScheme.onSurface;
    final subtext = subtextOf(theme);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            set.title,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: text,
              height: 1.2,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: set.user == null ? null : onAuthorTap,
            child: Row(
              children: [
                UserAvatar(user: set.user, radius: 14),
                const SizedBox(width: 8),
                Flexible(
                  child: NameWithTick(
                    set.authorName ?? tr('You'),
                    isPremium: set.user?.isPremium ?? false,
                    style: TextStyle(color: text, fontWeight: FontWeight.w800),
                  ),
                ),
                MetaDot(color: subtext),
                Text(
                  termsText(count),
                  style: TextStyle(color: subtext, fontWeight: FontWeight.w700),
                ),
                MetaDot(color: subtext),
                Icon(
                  PostCard.visibilityIcon(set.visibleTo),
                  size: 15,
                  color: subtext,
                ),
              ],
            ),
          ),
          if (set.topics.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in set.topics)
                  TopicChip(
                    topic: t,
                    compact: true,
                    onTap: () => AppRoutes.openPostsFeed(context, topic: t),
                  ),
              ],
            ),
          ],
          if ((set.description ?? '').isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              set.description!,
              style: TextStyle(color: subtext, fontSize: 14, height: 1.45),
            ),
          ],
        ],
      ),
    );
  }
}