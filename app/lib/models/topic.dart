/// A topic tag on a post (#Biology, #ExamTips, #Motivation, …).
/// [id] is null for a brand-new topic the user just typed.
class Topic {
  final int? id;
  final String name;
  final String slug;
  final int postsCount;
  final int setsCount;

  const Topic({
    this.id,
    required this.name,
    required this.slug,
    this.postsCount = 0,
    this.setsCount = 0,
  });

  /// Posts + sets using this topic (public ones).
  int get usage => postsCount + setsCount;

  /// A topic the user typed that doesn't exist yet (the server creates it).
  factory Topic.draft(String name) {
    final clean = name.trim().replaceAll(RegExp(r'\s+'), ' ');
    return Topic(name: clean, slug: slugify(clean));
  }

  /// "#ExamTips" — shown on chips.
  String get hashtag => '#${name.replaceAll(' ', '')}';

  bool get isNew => id == null;

  /// Same idea as Laravel's Str::slug, good enough to match on the client.
  /// Letters of every alphabet: two Amharic topics are not the same topic.
  static String slugify(String s) => s
      .toLowerCase()
      .trim()
      .replaceAll(RegExp(r'[^\p{L}\p{N}\p{M}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  factory Topic.fromJson(Map<String, dynamic> json) => Topic(
    id: json['id'] as int?,
    name: json['name'] as String? ?? '',
    slug: json['slug'] as String? ?? '',
    postsCount: (json['posts_count'] as num?)?.toInt() ?? 0,
    setsCount: (json['sets_count'] as num?)?.toInt() ?? 0,
  );

  // Two topics are the same if their slugs match (covers new ones too).
  @override
  bool operator ==(Object other) => other is Topic && other.slug == slug;

  @override
  int get hashCode => slug.hashCode;
}