import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/study_set.dart';
import '../screens/posts_feed_screen.dart';
import '../screens/study_set_detail_screen.dart';
import 'post_card.dart';
import 'topic_picker.dart';

/// A flashcard set as it appears in the Discover feed and on profiles.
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final card = dark ? const Color(0xFF2E3856) : Colors.white;
    final border = dark ? const Color(0xFF2E3856) : const Color(0xFFE3E6F0);
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);
    const accent = Color(0xFF4255FF);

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
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: accent.withValues(alpha: 0.12),
                    ),
                    child: const Icon(
                      Icons.style_outlined,
                      color: accent,
                      size: 24,
                    ),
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
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Flashcard set · $terms',
                            style: const TextStyle(
                              color: accent,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: subtext),
                ],
              ),
              if ((set.description ?? '').isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  set.description!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: subtext, fontSize: 14),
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
                      UserAvatar(user: set.user, radius: 11),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          set.authorName ?? 'Unknown',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: text,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        PostCard.ago(set.createdAt),
                        style: TextStyle(
                          color: subtext,
                          fontSize: 12,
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