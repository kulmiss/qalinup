import '../Utils/app_logger.dart';
import '../models/topic.dart';
import 'api_service.dart';
import 'config_service.dart';

/// Topic lists: popular (cached in memory) and search.
class TopicService {
  static const _tag = 'TopicService';

  static List<Topic>? _popular;
  static Future<List<Topic>>? _loading;

  /// Max topics per post, from configs (key: post_max_topics).
  static int get maxPerPost => _configInt('post_max_topics', 3);

  /// Max length of a topic name, from configs (key: topic_max_length).
  static int get maxLength => _configInt('topic_max_length', 30);

  static int _configInt(String key, int fallback) {
    final n = int.tryParse(ConfigService.all[key]?.toString() ?? '');
    return (n == null || n < 1) ? fallback : n;
  }

  /// Featured + most-used topics. Cached for the session (not when there
  /// was no internet: then it's asked again next time).
  static Future<List<Topic>> popular({bool refresh = false}) {
    if (!refresh && _popular != null) return Future.value(_popular!);
    return _loading ??= _fetch(null).then((list) {
      if (list.isNotEmpty) _popular = list;
      return list;
    }).whenComplete(() => _loading = null);
  }

  /// Topics whose name starts with / contains [query].
  static Future<List<Topic>> search(String query) => _fetch(query);

  static Future<List<Topic>> _fetch(String? query) async {
    final q = query?.trim() ?? '';
    try {
      final res = await ApiService().get(
        q.isEmpty ? 'topics' : 'topics?q=${Uri.encodeQueryComponent(q)}',
        requireAuth: true,
        forceRefresh: q.isNotEmpty, // searches always live
      );
      final list = (res as List)
          .map((e) => Topic.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      AppLogger.i('Topics "${q.isEmpty ? "popular" : q}": ${list.length}', _tag);
      return list;
    } catch (e) {
      AppLogger.e('Loading topics failed ("$q"): $e', tag: _tag);
      return q.isEmpty ? (_popular ?? []) : [];
    }
  }
}