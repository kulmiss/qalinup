import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/study_set.dart';
import '../screens/social/posts_feed_screen.dart';
import '../screens/study/study_set_detail_screen.dart';
import 'post_card.dart';
import 'topic_picker.dart';

/// A flashcard set as it appears in the Discover feed and on profiles.
/// Every colour comes from AppTheme, so it matches the other cards.
class FeedSetCard extends StatelessWidget {
  final StudySet set;

  /// Tapping the author row (hidden when [showAuthor] is false).
  final VoidCallback? onAuthorTap;
  final bool showAuthor;

  const FeedSetCard({
    super.key,
    required this.set,
    this.onAuthorTap,
    this.showAuthor = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final text = scheme.onSurface;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final accent = scheme.primary; // Constants.appAccent
    final light = theme.brightness == Brightness.light;

    /// "Flashcard set · N terms": accent in light mode, quiet grey in dark.
    final meta = light ? accent : subtext;

    final terms =
        '${set.flashcardsCount} ${set.flashcardsCount == 1 ? 'term' : 'terms'}';

    return Material(
      color: card,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          AppLogger.i('Opening set ${set.id} from feed', 'FeedSetCard');
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => StudySetDetailScreen(set: set)),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: accent.withValues(alpha: 0.12),
                    ),
                    child: Icon(Icons.style_outlined, color: accent, size: 26),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          set.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: text,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            height: 1.25,
                          ),
                        ),
                        const SizedBox(height: 5),
                        // Meta line: coloured in light mode, quiet in dark.
                        Text(
                          'Flashcard set · $terms',
                          style: TextStyle(
                            color: meta,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: subtext, size: 26),
                ],
              ),
              if ((set.description ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  set.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: subtext, fontSize: 15.5, height: 1.4),
                ),
              ],
              if (set.topics.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final t in set.topics)
                      TopicChip(
                        topic: t,
                        compact: true,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PostsFeedScreen(initialTopic: t),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              if (showAuthor) ...[
                const SizedBox(height: 12),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAuthorTap,
                  child: Row(
                    children: [
                      UserAvatar(user: set.user, radius: 13),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          set.authorName ?? 'Unknown',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: text,
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        PostCard.ago(set.createdAt),
                        style: TextStyle(
                          color: subtext,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
