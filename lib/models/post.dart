import '../Utils/constants.dart';
import '../l10n/l10n.dart';
import 'topic.dart';
import 'user_summary.dart';

class Post {
  final int id;
  final int userId;
  final String? body;
  final String? imagePath; // legacy single image (= first photo)
  final String visibleTo; // everyone | just_me | people_with_link
  final DateTime? createdAt;
  final UserSummary? user;
  final int likesCount;
  final bool likedByMe;

  /// Random code used in share links (/p/{code}). Null from older servers.
  final String? shareCode;

  /// All photos, in order. Empty for text-only posts.
  final List<PostImage> images;

  /// Topic tags (#ExamTips, #Biology, …).
  final List<Topic> topics;

  Post({
    required this.id,
    required this.userId,
    this.body,
    this.imagePath,
    this.visibleTo = 'everyone',
    this.createdAt,
    this.user,
    this.likesCount = 0,
    this.likedByMe = false,
    this.shareCode,
    this.images = const [],
    this.topics = const [],
  });

  /// Every photo URL, in order. Falls back to the single legacy image_path.
  List<String> get imageUrls {
    if (images.isNotEmpty) return [for (final i in images) i.url];
    return imagePath == null
        ? []
        : ['${Constants.baseUrl}/storage/$imagePath'];
  }

  /// First photo (kept for older code that expects one image).
  String? get imageUrl => imageUrls.isEmpty ? null : imageUrls.first;

  /// Kept so existing UI code (post.authorName) still works.
  String? get authorName => user?.name;

  /// Public link to this post. "Anyone with the link" posts only open with
  /// the share code; the id still works for public ones.
  String get shareUrl =>
      '${Constants.baseUrl}/p/${(shareCode?.isNotEmpty ?? false) ? shareCode : id}';

  factory Post.fromJson(Map<String, dynamic> json) {
    final u = json['user'];
    return Post(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      body: json['body'] as String?,
      imagePath: json['image_path'] as String?,
      visibleTo: (json['visible_to'] as String?) ?? 'everyone',
      createdAt: DateTime.tryParse(json['created_at'] ?? ''),
      user: u is Map<String, dynamic> ? UserSummary.fromJson(u) : null,
      likesCount: (json['likes_count'] as num?)?.toInt() ?? 0,
      // withExists() sends true/false, some drivers 1/0.
      likedByMe: json['liked_by_me'] == true || json['liked_by_me'] == 1,
      shareCode: json['share_code'] as String?,
      images: (json['images'] as List? ?? [])
          .map((e) => PostImage.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      topics: (json['topics'] as List? ?? [])
          .map((e) => Topic.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

/// One photo of a post.
class PostImage {
  final int id;
  final String path;

  const PostImage({required this.id, required this.path});

  String get url => '${Constants.baseUrl}/storage/$path';

  factory PostImage.fromJson(Map<String, dynamic> json) => PostImage(
    id: json['id'] as int,
    path: json['path'] as String,
  );
}

/// Shared labels/icons for visibility, used by the composer and the card.
class PostVisibility {
  static const options = ['everyone', 'people_with_link', 'just_me'];

  static String label(String v) => switch (v) {
    'just_me' => tr('Only me'),
    'people_with_link' => tr('Anyone with link'),
    _ => tr('Public'),
  };

  static String description(String v) => switch (v) {
    'just_me' => tr('Only you can see this post'),
    'people_with_link' => tr('Hidden from feeds, visible with the link'),
    _ => tr('Everyone can see this post'),
  };
}