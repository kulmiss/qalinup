import '../Utils/constants.dart';
import 'user_summary.dart';

class Post {
  final int id;
  final int userId;
  final String? body;
  final String? imagePath;
  final String visibleTo; // everyone | just_me | people_with_link
  final DateTime? createdAt;
  final UserSummary? user;

  Post({
    required this.id,
    required this.userId,
    this.body,
    this.imagePath,
    this.visibleTo = 'everyone',
    this.createdAt,
    this.user,
  });

  String? get imageUrl =>
      imagePath == null ? null : '${Constants.baseUrl}/storage/$imagePath';

  /// Kept so existing UI code (post.authorName) still works.
  String? get authorName => user?.name;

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
    );
  }
}

/// Shared labels/icons for visibility, used by the composer and the card.
class PostVisibility {
  static const options = ['everyone', 'people_with_link', 'just_me'];

  static String label(String v) => switch (v) {
    'just_me' => 'Only me',
    'people_with_link' => 'Anyone with link',
    _ => 'Public',
  };

  static String description(String v) => switch (v) {
    'just_me' => 'Only you can see this post',
    'people_with_link' => 'Hidden from feeds, visible with the link',
    _ => 'Everyone can see this post',
  };
}
