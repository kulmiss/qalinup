import '../l10n/l10n.dart';
/// One achievement with the current user's progress toward it.
class Achievement {
  final String key;
  final String title;
  final String description;
  final String icon; // emoji
  final String metric;
  final int goal;
  final int progress;
  final DateTime? unlockedAt;

  const Achievement({
    required this.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.metric,
    required this.goal,
    required this.progress,
    this.unlockedAt,
  });

  bool get unlocked => unlockedAt != null;

  /// 0.0 – 1.0 for the progress bar.
  double get fraction =>
      unlocked ? 1 : (goal <= 0 ? 0 : (progress / goal).clamp(0, 1).toDouble());

  /// "7 / 10 likes"
  String get progressLabel {
    final unit = switch (metric) {
      'sets_created' => tr('sets'),
      'cards_created' => tr('cards'),
      'posts_created' => tr('posts'),
      'photos_posted' => tr('photos'),
      'likes_received' => tr('likes'),
      'likes_given' => tr('likes given'),
      'topics_used' => tr('topics'),
      'study_sessions' => tr('sessions'),
      'cards_studied' => tr('cards studied'),
      'study_streak' => tr('day streak'),
      'study_days' => tr('days'),
      'sets_studied' => tr('sets'),
      'others_sets_studied' => tr('sets'),
      'my_sets_studied_by_others' => tr('learners'),
      'night_sessions' => tr('late sessions'),
      'early_sessions' => tr('early sessions'),
      'friday_sessions' => tr('Fridays'),
      'account_age_days' => tr('days'),
      'largest_set' => tr('cards in one set'),
      _ => '',
    };
    final shown = progress > goal ? goal : progress;
    return '$shown / $goal $unit'.trim();
  }

  factory Achievement.fromJson(Map<String, dynamic> json) => Achievement(
    key: json['key'] as String? ?? '',
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    icon: json['icon'] as String? ?? '🏆',
    metric: json['metric'] as String? ?? '',
    goal: (json['goal'] as num?)?.toInt() ?? 1,
    progress: (json['progress'] as num?)?.toInt() ?? 0,
    unlockedAt: DateTime.tryParse(json['unlocked_at'] ?? ''),
  );
}