import '../Utils/constants.dart';
import 'topic.dart';
import 'user_summary.dart';

class StudySet {
  final int id;
  final int userId;
  final String title;
  final String? description;
  final String visibleTo;
  final String editableBy;
  final int flashcardsCount;
  final DateTime? createdAt;
  final UserSummary? user;

  /// Random code used in share links (/s/{code}). Null from older servers.
  final String? shareCode;

  /// Cards YOU have studied / mastered in this set (list endpoints only).
  final int studiedCount;
  final int masteredCount;

  /// Topic tags (#Biology, #ExamTips, …).
  final List<Topic> topics;

  /// Only filled by the detail endpoint (GET study-sets/{id}); empty in lists.
  final List<Flashcard> flashcards;

  StudySet({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    required this.visibleTo,
    required this.editableBy,
    required this.flashcardsCount,
    this.createdAt,
    this.user,
    this.shareCode,
    this.studiedCount = 0,
    this.masteredCount = 0,
    this.topics = const [],
    this.flashcards = const [],
  });

  /// Kept so existing UI code (set.authorName) still works.
  String? get authorName => user?.name;

  /// What goes after /s/ in a share link: the share code. "Anyone with the
  /// link" sets only open with the code; the id still works for public ones.
  String get shareKey => (shareCode?.isNotEmpty ?? false) ? shareCode! : '$id';

  /// Public link to this set (web page with a preview for social apps).
  String get shareUrl => '${Constants.baseUrl}/s/$shareKey';

  /// Started but not all cards mastered.
  bool get inProgress => studiedCount > 0 && masteredCount < flashcardsCount;

  factory StudySet.fromJson(Map<String, dynamic> json) {
    final cards = (json['flashcards'] as List? ?? [])
        .map((e) => Flashcard.fromJson(e as Map<String, dynamic>))
        .toList();
    final u = json['user'];

    return StudySet(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      title: json['title'] ?? '',
      description: json['description'],
      visibleTo: json['visible_to'] ?? 'just_me',
      editableBy: json['editable_by'] ?? 'just_me',
      // Falls back to the loaded cards when the count isn't sent.
      flashcardsCount: json['flashcards_count'] ?? cards.length,
      createdAt: DateTime.tryParse(json['created_at'] ?? ''),
      user: u is Map<String, dynamic> ? UserSummary.fromJson(u) : null,
      shareCode: json['share_code'] as String?,
      studiedCount: json['studied_count'] ?? 0,
      masteredCount: json['mastered_count'] ?? 0,
      topics: (json['topics'] as List? ?? [])
          .map((e) => Topic.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      flashcards: cards,
    );
  }
}

class Flashcard {
  final int id;
  final String term;
  final String definition;
  final int position;

  /// Optional image path on the server, e.g. "flashcards/8/abc.jpg".
  final String? imagePath;

  Flashcard({
    required this.id,
    required this.term,
    required this.definition,
    required this.position,
    this.imagePath,
  });

  /// Built like post images, so it always uses the app's own server address
  /// (the server's image_url can point at 127.0.0.1).
  String? get imageUrl => (imagePath ?? '').isEmpty
      ? null
      : '${Constants.baseUrl}/storage/$imagePath';

  bool get hasImage => imageUrl != null;

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as int,
      term: json['term'] ?? '',
      definition: json['definition'] ?? '',
      position: json['position'] ?? 0,
      imagePath: json['image_path'] as String?,
    );
  }
}