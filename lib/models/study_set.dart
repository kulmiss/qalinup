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
    this.topics = const [],
    this.flashcards = const [],
  });

  /// Kept so existing UI code (set.authorName) still works.
  String? get authorName => user?.name;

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

  Flashcard({
    required this.id,
    required this.term,
    required this.definition,
    required this.position,
  });

  factory Flashcard.fromJson(Map<String, dynamic> json) {
    return Flashcard(
      id: json['id'] as int,
      term: json['term'] ?? '',
      definition: json['definition'] ?? '',
      position: json['position'] ?? 0,
    );
  }
}