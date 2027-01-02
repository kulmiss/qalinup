import 'post.dart';
import 'study_set.dart';

/// One entry in the Discover feed: either a post or a flashcard set.
class FeedItem {
  final String type; // 'post' | 'set'
  final Post? post;
  final StudySet? set;

  /// How much the server thinks you'll like it (your topics, authors you
  /// like, likes, freshness). Higher = better; 0 from older servers.
  final double score;

  const FeedItem._(this.type, {this.post, this.set, this.score = 0});

  /// Stable key across both kinds (a post and a set can share an id).
  String get key => type == 'post' ? 'post-${post!.id}' : 'set-${set!.id}';

  /// Who made it.
  int get authorId => post?.userId ?? set!.userId;

  /// Returns null for unknown types, so a future server type can't crash
  /// an older app.
  static FeedItem? fromJson(Map<String, dynamic> json) {
    final score = double.tryParse('${json['score'] ?? 0}') ?? 0;
    switch (json['type']) {
      case 'post':
        return FeedItem._(
          'post',
          post: Post.fromJson(Map<String, dynamic>.from(json['post'])),
          score: score,
        );
      case 'set':
        return FeedItem._(
          'set',
          set: StudySet.fromJson(Map<String, dynamic>.from(json['set'])),
          score: score,
        );
      default:
        return null;
    }
  }
}

/// A page of the feed plus the cursor for the next one.
class FeedPage {
  final List<FeedItem> items;
  final String? nextBefore;

  const FeedPage(this.items, this.nextBefore);

  factory FeedPage.fromJson(Map<String, dynamic> json) {
    final items = <FeedItem>[];
    for (final raw in json['items'] as List? ?? []) {
      final item = FeedItem.fromJson(Map<String, dynamic>.from(raw));
      if (item != null) items.add(item);
    }
    return FeedPage(items, json['next_before'] as String?);
  }
}