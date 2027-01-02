import '../models/study_set.dart';
import '../models/user_summary.dart';
import 'api_service.dart';

int _int(Object? v) => int.tryParse('$v') ?? 0;

/// A class: one teacher, students who joined with the code, and sets.
class StudyClass {
  final int id;
  final String name;

  /// I made this class (I'm the teacher).
  final bool isOwner;
  final UserSummary? owner;
  final int membersCount;
  final int setsCount;

  /// Only for the teacher; null for students.
  final String? joinCode;
  final String? joinUrl;

  /// Only from [ClassService.open]; empty in the list.
  final List<ClassSet> sets;

  const StudyClass({
    required this.id,
    required this.name,
    required this.isOwner,
    this.owner,
    this.membersCount = 0,
    this.setsCount = 0,
    this.joinCode,
    this.joinUrl,
    this.sets = const [],
  });

  factory StudyClass.fromJson(Map<String, dynamic> json) {
    final owner = json['owner'];
    return StudyClass(
      id: _int(json['id']),
      name: '${json['name'] ?? ''}',
      isOwner: json['role'] == 'owner',
      owner: owner is Map
          ? UserSummary.fromJson(Map<String, dynamic>.from(owner))
          : null,
      membersCount: _int(json['members_count']),
      setsCount: _int(json['sets_count']),
      joinCode: json['join_code'] as String?,
      joinUrl: json['join_url'] as String?,
      sets: [
        for (final s in json['sets'] as List? ?? const [])
          (
            set: StudySet.fromJson(Map<String, dynamic>.from(s as Map)),
            isMine: s['is_mine'] == true,
          ),
      ],
    );
  }
}

typedef ClassSet = ({StudySet set, bool isMine});

/// What one student did in one set.
class StudentSetProgress {
  final int setId;
  final int sessions;
  final int cardsStudied;
  final int mastered;
  final int learning;
  final DateTime? lastStudiedAt;

  const StudentSetProgress({
    required this.setId,
    this.sessions = 0,
    this.cardsStudied = 0,
    this.mastered = 0,
    this.learning = 0,
    this.lastStudiedAt,
  });

  factory StudentSetProgress.fromJson(Map<String, dynamic> json) =>
      StudentSetProgress(
        setId: _int(json['study_set_id']),
        sessions: _int(json['sessions']),
        cardsStudied: _int(json['cards_studied']),
        mastered: _int(json['mastered']),
        learning: _int(json['learning']),
        lastStudiedAt: DateTime.tryParse('${json['last_studied_at'] ?? ''}'),
      );
}

class ClassStudent {
  final UserSummary user;

  /// Only the sets this student has studied, by set id.
  final Map<int, StudentSetProgress> sets;

  const ClassStudent({required this.user, this.sets = const {}});

  factory ClassStudent.fromJson(Map<String, dynamic> json) => ClassStudent(
    user: UserSummary.fromJson(json),
    sets: {
      for (final s in json['sets'] as List? ?? const [])
        _int((s as Map)['study_set_id']): StudentSetProgress.fromJson(
          Map<String, dynamic>.from(s),
        ),
    },
  );

  int get mastered => sets.values.fold(0, (sum, s) => sum + s.mastered);

  DateTime? get lastStudiedAt => sets.values
      .map((s) => s.lastStudiedAt)
      .nonNulls
      .fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
}

/// Part of [total] that is [mastered], 0 to 100. Only 100 when it's all.
int masteredPercent(int mastered, int total) =>
    total <= 0 ? 0 : (mastered * 100 ~/ total).clamp(0, 100);

/// Classes for teachers and students. Every call throws on an error, with a
/// message for the user (see AppErrors.friendly).
class ClassService {
  ClassService._();

  static const int maxName = 60;

  static StudyClass _class(Object? data) =>
      StudyClass.fromJson(Map<String, dynamic>.from(data as Map));

  static Future<dynamic> _get(String path) =>
      ApiService().get(path, requireAuth: true, forceRefresh: true);

  static Future<StudyClass> _post(String path, [Map<String, dynamic> body = const {}]) async =>
      _class(await ApiService().post(path, body, requireAuth: true));

  static Future<List<StudyClass>> all() async => [
    for (final c in await _get('classes') as List) _class(c),
  ];

  static Future<StudyClass> open(int id) async => _class(await _get('classes/$id'));

  static Future<StudyClass> create(String name) => _post('classes', {'name': name});

  static Future<StudyClass> join(String code) => _post('classes/join', {'code': code});

  static Future<StudyClass> rename(int id, String name) async => _class(
    await ApiService().put('classes/$id', {'name': name}, requireAuth: true),
  );

  static Future<StudyClass> newCode(int id) => _post('classes/$id/code/reset');

  static Future<void> delete(int id) =>
      ApiService().deleteForGood('classes/$id');

  static Future<void> leave(int id) =>
      ApiService.orGone(ApiService().post('classes/$id/leave', const {}, requireAuth: true));

  static Future<void> addSet(int id, int setId) =>
      _post('classes/$id/sets', {'study_set_id': setId});

  static Future<void> removeSet(int id, int setId) =>
      ApiService().delete('classes/$id/sets/$setId', requireAuth: true);

  static Future<void> removeStudent(int id, int userId) =>
      ApiService().delete('classes/$id/members/$userId', requireAuth: true);

  /// Teacher only: every student, by name, with what they studied.
  static Future<List<ClassStudent>> students(int id) async {
    final data = await _get('classes/$id/progress') as Map;
    return [
      for (final m in data['members'] as List? ?? const [])
        ClassStudent.fromJson(Map<String, dynamic>.from(m as Map)),
    ];
  }

  /// My own sets, to pick from.
  static Future<List<StudySet>> mySets() async => [
    for (final s in await ApiService().getAll('study-sets'))
      StudySet.fromJson(Map<String, dynamic>.from(s as Map)),
  ];
}
