import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../models/post.dart';
import '../../models/study_set.dart';
import '../../models/topic.dart';
import '../../models/user_summary.dart';
import '../../services/api_service.dart';
import '../../services/block_service.dart';
import '../../services/config_service.dart';
import '../../services/topic_service.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/home_feed_set_card.dart';
import '../../widgets/live_course_banner.dart';
import '../../widgets/post_card.dart';
import '../../widgets/topic_picker.dart';
import '../../l10n/l10n.dart';
import '../../widgets/auto_text.dart';
import '../../Utils/app_theme.dart';
import '../../l10n/counts.dart';
import '../../widgets/scroll_when_small.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _tag = 'SearchScreen';

  /// How many of each kind the "All" view shows before "See all".
  static const _previewLimit = 5;

  /// Topic chips shown in the "All" view.
  static const _topicPreview = 8;

  static Map<String, String> get _types => {
    'all': 'All',
    'topics': 'Topics',
    if (ConfigService.setsEnabled) 'sets': 'Flashcard sets',
    if (ConfigService.postsEnabled) 'posts': 'Posts',
    'users': 'People',
  };

  late final TextEditingController _searchController;
  late final FocusNode _searchFocusNode;
  Timer? _debounce;

  String _type = 'all';
  String _lastQuery = '';
  int _requestId = 0; // ignores responses that arrive out of order

  bool _loading = false;
  String? _error;
  List<StudySet> _sets = [];
  List<Post> _posts = [];
  List<UserSummary> _users = [];
  List<Topic> _topics = [];

  /// Popular topics for the empty state ("Explore topics").
  List<Topic> _popular = [];

  bool get _hasQuery => _searchController.text.trim().isNotEmpty;

  bool get _hasResults =>
      _sets.isNotEmpty ||
      _posts.isNotEmpty ||
      _users.isNotEmpty ||
      _topics.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    // Request focus and show keyboard after the screen has finished building & pushing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });

    BlockService.changed.addListener(_onBlockChange);

    // Rebuild for the clear button, and search as the user types.
    _searchController.addListener(_onTextChanged);

    TopicService.popular().then((list) {
      if (mounted) setState(() => _popular = _topUsed(list));
    });
    AppLogger.i('Search opened', _tag);
  }

  /// Only topics that have public posts or sets, most used first.
  static List<Topic> _topUsed(List<Topic> list) =>
      list.where((t) => t.usage > 0).toList()
        ..sort((a, b) => b.usage.compareTo(a.usage));

  @override
  void dispose() {
    BlockService.changed.removeListener(_onBlockChange);
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  /// Someone was blocked: they and their things leave the results.
  void _onBlockChange() {
    final change = BlockService.changed.value;
    if (!mounted || change == null || !change.blocked) return;
    setState(() {
      _sets = [..._sets.where((s) => s.userId != change.userId)];
      _posts = [..._posts.where((p) => p.userId != change.userId)];
      _users = [..._users.where((u) => u.id != change.userId)];
    });
    if (_loading) _search(); // asked for before the block: ask again
  }

  /// "#biology" searches the same as "biology".
  String get _query =>
      _searchController.text.trim().replaceFirst(RegExp(r'^#+'), '');

  void _onTextChanged() {
    setState(() {});
    final q = _query;
    if (q == _lastQuery) return;

    _debounce?.cancel();
    if (q.isEmpty) {
      _clearResults();
      return;
    }
    // Wait until typing pauses so we don't hit the API on every letter.
    _debounce = Timer(const Duration(milliseconds: 350), _search);
  }

  void _clearResults() {
    _requestId++; // drop anything still in flight
    setState(() {
      _lastQuery = '';
      _loading = false;
      _error = null;
      _sets = [];
      _posts = [];
      _users = [];
      _topics = [];
    });
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final q = _query;
    if (q.isEmpty) return _clearResults();

    final id = ++_requestId;
    _lastQuery = q;
    setState(() {
      _loading = true;
      _error = null;
    });

    final wantTopics = _type == 'all' || _type == 'topics';
    final wantContent = _type != 'topics';
    final limit = _type == 'all' ? _previewLimit : 30;
    AppLogger.i('Searching "$q" (type: $_type)', _tag);

    try {
      // Topics come from /topics?q=; everything else from /search.
      final results = await Future.wait([
        wantContent
            ? ApiService().get(
                'search?q=${Uri.encodeQueryComponent(q)}&type=$_type&limit=$limit',
                requireAuth: true,
                forceRefresh: true,
              )
            : Future.value(<String, dynamic>{}),
        wantTopics ? TopicService.search(q) : Future.value(<Topic>[]),
      ]);
      if (!mounted || id != _requestId) return; // a newer search won

      final data = Map<String, dynamic>.from(results[0] as Map);
      List<T> parse<T>(String key, T Function(Map<String, dynamic>) f) =>
          (data[key] as List? ?? [])
              .map((e) => f(Map<String, dynamic>.from(e)))
              .toList();

      final sets = parse('sets', StudySet.fromJson);
      final posts = parse('posts', Post.fromJson);
      final users = parse('users', UserSummary.fromJson);
      final topics = results[1] as List<Topic>;

      AppLogger.i(
        'Results for "$q": ${topics.length} topics, ${sets.length} sets, '
        '${posts.length} posts, ${users.length} people',
        _tag,
      );

      setState(() {
        _sets = sets;
        _posts = posts;
        _users = users;
        _topics = _topUsed(topics);
      });
    } catch (e) {
      AppLogger.e('Search "$q" failed: $e', tag: _tag);
      if (!mounted || id != _requestId) return;
      setState(() => _error = AppErrors.friendly(e));
    } finally {
      if (mounted && id == _requestId) setState(() => _loading = false);
    }
  }

  void _setType(String type) {
    if (type == _type) return;
    AppLogger.i('Search filter: $type', _tag);
    setState(() => _type = type);
    if (_hasQuery) _search();
  }

  void _openProfile(UserSummary? user, int userId) {
    AppLogger.i('Opening profile $userId from search', _tag);
    AppRoutes.openUserProfile(context, userId: userId, initialUser: user);
  }

  void _openTopic(Topic t) {
    AppLogger.i('Opening topic ${t.slug} from search', _tag);
    FocusScope.of(context).unfocus();
    AppRoutes.openPostsFeed(context, topic: t);
  }

  static String _usage(Topic t) {
    final parts = [
      if (t.postsCount > 0 && ConfigService.postsEnabled)
        postsText(t.postsCount),
      if (t.setsCount > 0 && ConfigService.setsEnabled)
        setsText(t.setsCount),
    ];
    return parts.isEmpty ? tr('Nothing yet') : parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // Banner (free users only).
      bottomNavigationBar: const BannerAdBox(),
      body: SafeArea(
        child: Column(
          children: [
            // Increased top margin and overall padding for the AppBar section
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 24, 16, 12),
              child: Row(
                children: [
                  // Back button
                  IconButton(
  tooltip: tr('Back'),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  // Brighter search bar container with added padding inside
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? Colors.white.withValues(alpha: 0.15)
                            : Colors.grey.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 16),
                          const Icon(Icons.search_rounded, color: Colors.grey),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: _searchFocusNode,
                              decoration: InputDecoration(
                                hintText: tr('Search flashcards, posts, people, #topics...'),
                                filled: false,
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),
                              textInputAction: TextInputAction.search,
                              // The server takes at most 100 letters.
                              inputFormatters: [LengthLimitingTextInputFormatter(100)],
                              // Enter searches right away, no debounce wait.
                              onSubmitted: (_) => _search(),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            IconButton(
  tooltip: tr('Clear search'),
                              icon: const Icon(Icons.clear_rounded, size: 20),
                              onPressed: () {
                                _searchController.clear();
                                _searchFocusNode.requestFocus();
                              },
                            ),
                          const SizedBox(width: 8),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            if (_hasQuery) _buildTypeChips(isDarkMode),

            // Thin progress bar while a search runs over existing results.
            SizedBox(
              height: 2,
              child: _loading && _hasResults
                  ? const LinearProgressIndicator(
                      color: Color(0xFF4255FF),
                      backgroundColor: Colors.transparent,
                    )
                  : null,
            ),

            Expanded(child: _hasQuery ? _buildResults() : _buildEmptyHint()),
          ],
        ),
      ),
    );
  }

  // ---------------- Before typing ----------------
  Widget _buildEmptyHint() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = dark ? Colors.white : const Color(0xFF282E3E);

    // Little room (open keyboard, small phone): only the topics.
    return LayoutBuilder(builder: (_, box) => Column(
      children: [
        Expanded(
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            children: [
              // Explore topics
              if (_popular.isNotEmpty) ...[
                Text(
                  tr('Explore topics'),
                  style: TextStyle(
                    color: text,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in _popular.take(16))
                      TopicChip(topic: t, onTap: () => _openTopic(t)),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Live Course Banner with an increased bottom margin (e.g., 32.0)
        if (box.maxHeight > 240)
          Padding(
            padding: const EdgeInsets.only(bottom: 32.0),
            child: LiveCourseBanner(onTap: () {}),
          ),
      ],
    ));
  }

  // ---------------- Filter chips ----------------
  Widget _buildTypeChips(bool dark) {
    const accent = Color(0xFF4255FF);
    final track = dark ? const Color(0xFF2E3856) : const Color(0xFFE3E6F0);
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);
    final selectedBorder = dark ? Colors.white : accent;

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final e in _types.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => _setType(e.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: e.key == _type ? Colors.transparent : track,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: e.key == _type
                          ? selectedBorder
                          : Colors.transparent,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    tr(e.value),
                    style: TextStyle(
                      color: e.key == _type ? text : subtext,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- Results ----------------
  Widget _buildResults() {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);
    final card = dark ? const Color(0xFF2E3856) : Colors.white;
    final border = dark ? const Color(0xFF2E3856) : const Color(0xFFE3E6F0);
    const accent = Color(0xFF4255FF);

    // First search, nothing to show yet.
    if (_loading && !_hasResults) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          PostCardSkeleton(withImage: false),
          SizedBox(height: 14),
          PostCardSkeleton(withImage: false),
        ],
      );
    }

    if (_error != null && !_hasResults) {
      return _message(
        Icons.wifi_off_rounded,
        tr("Couldn't search"),
        _error!,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: accent),
          onPressed: _search,
          child: Text(tr('Try again')),
        ),
      );
    }

    if (!_loading && !_hasResults && _lastQuery.isNotEmpty) {
      return _message(
        Icons.search_off_rounded,
        trf('No results for "{0}"', [_lastQuery]),
        tr('Try different or fewer words.'),
      );
    }

    Widget header(String title, String type, int count, {int? preview}) =>
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: text,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              // A full preview means there may be more.
              if (_type == 'all' && count >= (preview ?? _previewLimit))
                TextButton(
                  onPressed: () => _setType(type),
                  child: AutoText(
                    tr('See all'),
                    style: TextStyle(
                      color: AppTheme.accentText(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        );

    final showAll = _type == 'all';

    // Pull down to search again (fresh results).
    return RefreshIndicator(
      onRefresh: _search,
      child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        // Topics
        if (_topics.isNotEmpty) ...[
          if (showAll) ...[
            header(tr('Topics'), 'topics', _topics.length, preview: _topicPreview),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final t in _topics.take(_topicPreview))
                  TopicChip(topic: t, onTap: () => _openTopic(t)),
              ],
            ),
          ] else ...[
            const SizedBox(height: 12),
            for (final t in _topics)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Material(
                  color: card,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _openTopic(t),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.tag_rounded, color: AppTheme.accentText(context)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t.hashtag,
                                  style: TextStyle(
                                    color: text,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _usage(t),
                                  style: TextStyle(
                                    color: subtext,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded, color: subtext),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],

        // People
        if (_users.isNotEmpty) ...[
          if (showAll) header(tr('People'), 'users', _users.length),
          if (!showAll) const SizedBox(height: 12),
          for (final u in _users)
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => _openProfile(u, u.id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 4,
                  ),
                  child: Row(
                    children: [
                      UserAvatar(user: u, radius: 20),
                      const SizedBox(width: 12),
                      Expanded(
                        child: NameWithTick(
                          u.name,
                          isPremium: u.isPremium,
                          style: TextStyle(
                            color: text,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: subtext),
                    ],
                  ),
                ),
              ),
            ),
        ],

        // Flashcard sets
        if (_sets.isNotEmpty && ConfigService.setsEnabled) ...[
          if (showAll) header(tr('Flashcard sets'), 'sets', _sets.length),
          if (!showAll) const SizedBox(height: 12),
          for (final s in _sets)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FeedSetCard(
                set: s,
                onAuthorTap: () => _openProfile(s.user, s.userId),
              ),
            ),
        ],

        // Posts
        if (_posts.isNotEmpty && ConfigService.postsEnabled) ...[
          if (showAll) header(tr('Posts'), 'posts', _posts.length),
          if (!showAll) const SizedBox(height: 12),
          for (final p in _posts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PostCard(
                // The like belongs to this post, not to this place in the list.
                key: ValueKey(p.id),
                post: p,
                onAuthorTap: () => _openProfile(p.user, p.userId),
              ),
            ),
        ],
      ],
      ),
    );
  }

  Widget _message(
    IconData icon,
    String title,
    String subtitle, {
    Widget? action,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);

    return ScrollWhenSmall(child: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppTheme.accentText(context)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: text,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(color: subtext),
            ),
            if (action != null) ...[const SizedBox(height: 16), action],
          ],
        ),
      ),
    ));
  }
}
