import '../Utils/constants.dart';
import 'user_summary.dart';
import '../l10n/l10n.dart';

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

  /// For notifications with their own text ("reminder"): emoji, headline,
  /// message, and a set to open when tapped.
  final String? icon;
  final String? title;
  final String? body;
  final int? setId;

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
    this.icon,
    this.title,
    this.body,
    this.setId,
    this.read = false,
    this.createdAt,
  });

  String? get postImageUrl => postImagePath == null
      ? null
      : '${Constants.baseUrl}/storage/$postImagePath';

  bool get isAchievement => type == 'achievement';

  /// Daily study reminder.
  bool get isReminder => type == 'reminder';

  /// Shown with an emoji bubble instead of a person's avatar.
  bool get isSystem => isAchievement || isReminder;

  /// Bubble emoji for system notifications.
  String get bubble =>
      (isAchievement ? achievementIcon : icon) ?? (isReminder ? '🔔' : '🏆');

  /// Headline for system notifications (without the leading emoji,
  /// which sits in the bubble).
  String get headline {
    if (!isReminder) return action;
    var t = (title ?? '').trim();
    final i = icon;
    if (i != null && t.startsWith(i)) t = t.substring(i.length).trim();
    return t.isEmpty ? tr('Time to study!') : t;
  }

  /// Second line for system notifications.
  String get subtitle =>
      ((isAchievement ? achievementDescription : body) ?? '').trim();

  /// The sentence shown in the list (without the name, which is bold).
  String get action => switch (type) {
    'post_like' => tr('liked your post'),
    'achievement' => trf('You unlocked {0}!', [achievementTitle ?? tr('an achievement')]),
    _ => tr('interacted with you'),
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
    icon: icon,
    title: title,
    body: body,
    setId: setId,
    read: read ?? this.read,
    createdAt: createdAt,
  );

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final a = json['actor'];
    final post = json['post'];
    final ach = json['achievement'];
    final data = json['data'] is Map ? json['data'] as Map : const {};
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
      icon: data['icon'] as String?,
      title: json['title'] as String?,
      body: json['body'] as String?,
      setId: int.tryParse('${data['set_id'] ?? ''}'),
      read: json['read_at'] != null,
      // Latest activity (a repeat like bumps it); the list is sorted by it.
      createdAt: DateTime.tryParse(
        json['updated_at'] ?? json['created_at'] ?? '',
      ),
    );
  }
}
