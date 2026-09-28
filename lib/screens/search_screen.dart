import 'dart:async';

import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/post.dart';
import '../models/study_set.dart';
import '../models/user_summary.dart';
import '../services/api_service.dart';
import '../widgets/feed_set_card.dart';
import '../widgets/live_course_banner.dart';
import '../widgets/post_card.dart';
import 'user_profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const _tag = 'SearchScreen';

  /// How many of each kind the "All" view shows before "See all".
  static const _previewLimit = 5;

  static const _types = {
    'all': 'All',
    'sets': 'Flashcard sets',
    'posts': 'Posts',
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

  bool get _hasQuery => _searchController.text.trim().isNotEmpty;

  bool get _hasResults =>
      _sets.isNotEmpty || _posts.isNotEmpty || _users.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    // Request focus and show keyboard after the screen has finished building & pushing
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocusNode.requestFocus();
    });

    // Rebuild for the clear button, and search as the user types.
    _searchController.addListener(_onTextChanged);
    AppLogger.i('Search opened', _tag);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    setState(() {});
    final q = _searchController.text.trim();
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
    });
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final q = _searchController.text.trim();
    if (q.isEmpty) return _clearResults();

    final id = ++_requestId;
    _lastQuery = q;
    setState(() {
      _loading = true;
      _error = null;
    });

    final limit = _type == 'all' ? _previewLimit : 30;
    AppLogger.i('Searching "$q" (type: $_type)', _tag);

    try {
      final res = await ApiService().get(
        'search?q=${Uri.encodeQueryComponent(q)}&type=$_type&limit=$limit',
        requireAuth: true,
        forceRefresh: true,
      );
      if (!mounted || id != _requestId) return; // a newer search won

      final data = Map<String, dynamic>.from(res);
      List<T> parse<T>(String key, T Function(Map<String, dynamic>) f) =>
          (data[key] as List? ?? [])
              .map((e) => f(Map<String, dynamic>.from(e)))
              .toList();

      final sets = parse('sets', StudySet.fromJson);
      final posts = parse('posts', Post.fromJson);
      final users = parse('users', UserSummary.fromJson);

      AppLogger.i(
        'Results for "$q": ${sets.length} sets, ${posts.length} posts, '
        '${users.length} people',
        _tag,
      );

      setState(() {
        _sets = sets;
        _posts = posts;
        _users = users;
      });
    } catch (e) {
      AppLogger.e('Search "$q" failed: $e', tag: _tag);
      if (!mounted || id != _requestId) return;
      setState(() => _error = e.toString());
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
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserProfileScreen(userId: userId, initialUser: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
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
                              decoration: const InputDecoration(
                                hintText: 'Search flashcards, posts, people...',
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
                              // Enter searches right away, no debounce wait.
                              onSubmitted: (_) => _search(),
                            ),
                          ),
                          if (_searchController.text.isNotEmpty)
                            IconButton(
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
    return Column(
      children: [
        // Body with bold, clear hint text
        const Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Text(
                'Enter a topic or keyword\n\nHint: the more specific, the better!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ),

        // Live Course Banner with an increased bottom margin (e.g., 32.0)
        Padding(
          padding: const EdgeInsets.only(bottom: 32.0),
          child: LiveCourseBanner(onTap: () {}),
        ),
      ],
    );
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
                    e.value,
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
        "Couldn't search",
        _error!,
        action: FilledButton(
          style: FilledButton.styleFrom(backgroundColor: accent),
          onPressed: _search,
          child: const Text('Try again'),
        ),
      );
    }

    if (!_loading && !_hasResults && _lastQuery.isNotEmpty) {
      return _message(
        Icons.search_off_rounded,
        'No results for "$_lastQuery"',
        'Try different or fewer words.',
      );
    }

    Widget header(String title, String type, int count) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: text,
                fontSize: 17,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          // A full preview means there may be more.
          if (_type == 'all' && count >= _previewLimit)
            TextButton(
              onPressed: () => _setType(type),
              child: const Text(
                'See all',
                style: TextStyle(color: accent, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );

    final showAll = _type == 'all';

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        // People
        if (_users.isNotEmpty) ...[
          if (showAll) header('People', 'users', _users.length),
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
                        child: Text(
                          u.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: text,
                            fontSize: 15,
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
        if (_sets.isNotEmpty) ...[
          if (showAll) header('Flashcard sets', 'sets', _sets.length),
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
        if (_posts.isNotEmpty) ...[
          if (showAll) header('Posts', 'posts', _posts.length),
          if (!showAll) const SizedBox(height: 12),
          for (final p in _posts)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: PostCard(
                post: p,
                onAuthorTap: () => _openProfile(p.user, p.userId),
              ),
            ),
        ],
      ],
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

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: const Color(0xFF4255FF)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: text,
                fontSize: 18,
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
    );
  }
}
