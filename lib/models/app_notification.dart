import '../Utils/constants.dart';
import 'user_summary.dart';

/// One item in the notifications list ("Hodan liked your post").
class AppNotification {
  final int id;
  final String type; // post_like, achievement, …
  final UserSummary? actor;
  final int? postId;
  final String? postExcerpt;
  final String? postImagePath;

  /// For "achievement" notifications.
  final String? achievementKey;
  final String? achievementTitle;
  final String? achievementIcon;
  final String? achievementDescription;

  final bool read;
  final DateTime? createdAt;

  const AppNotification({
    required this.id,
    required this.type,
    this.actor,
    this.postId,
    this.postExcerpt,
    this.postImagePath,
    this.achievementKey,
    this.achievementTitle,
    this.achievementIcon,
    this.achievementDescription,
    this.read = false,
    this.createdAt,
  });

  String? get postImageUrl => postImagePath == null
      ? null
      : '${Constants.baseUrl}/storage/$postImagePath';

  bool get isAchievement => type == 'achievement';

  /// The sentence shown in the list (without the name, which is bold).
  String get action => switch (type) {
    'post_like' => 'liked your post',
    'achievement' => 'You unlocked ${achievementTitle ?? 'an achievement'}!',
    _ => 'interacted with you',
  };

  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    type: type,
    actor: actor,
    postId: postId,
    postExcerpt: postExcerpt,
    postImagePath: postImagePath,
    achievementKey: achievementKey,
    achievementTitle: achievementTitle,
    achievementIcon: achievementIcon,
    achievementDescription: achievementDescription,
    read: read ?? this.read,
    createdAt: createdAt,
  );

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final a = json['actor'];
    final post = json['post'];
    final ach = json['achievement'];
    return AppNotification(
      id: json['id'] as int,
      type: json['type'] as String? ?? '',
      actor: a is Map<String, dynamic> ? UserSummary.fromJson(a) : null,
      postId: json['post_id'] as int?,
      postExcerpt: post is Map ? post['body'] as String? : null,
      postImagePath: post is Map ? post['image_path'] as String? : null,
      achievementKey: ach is Map ? ach['key'] as String? : null,
      achievementTitle: ach is Map ? ach['title'] as String? : null,
      achievementIcon: ach is Map ? ach['icon'] as String? : null,
      achievementDescription: ach is Map ? ach['description'] as String? : null,
      read: json['read_at'] != null,
      // Latest activity (a repeat like bumps it); the list is sorted by it.
      createdAt: DateTime.tryParse(
        json['updated_at'] ?? json['created_at'] ?? '',
      ),
    );
  }
}
