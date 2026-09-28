import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/feed_item.dart';
import '../models/post.dart';
import '../models/user_summary.dart';
import '../services/api_service.dart';
import '../widgets/post_card.dart';
import 'create_post_screen.dart';
import 'user_profile_screen.dart';

/// Endless, posts-only feed of everyone's public posts — for scrolling.
class PostsFeedScreen extends StatefulWidget {
  const PostsFeedScreen({super.key});

  @override
  State<PostsFeedScreen> createState() => _PostsFeedScreenState();
}

class _PostsFeedScreenState extends State<PostsFeedScreen> {
  static const _tag = 'PostsFeedScreen';
  static const _accent = Color(0xFF4255FF);

  final _scroll = ScrollController();

  List<Post> _posts = [];
  String? _nextBefore;
  bool _loading = true;
  bool _loadingMore = false;
  bool _showToTop = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      // Prefetch well before the bottom so scrolling never waits.
      if (_scroll.position.extentAfter < 1200) _loadMore();

      final show = _scroll.offset > 1500;
      if (show != _showToTop) setState(() => _showToTop = show);
    });
    AppLogger.i('Posts feed opened', _tag);
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<FeedPage> _fetch({String? before}) async {
    final cursor =
    before == null ? '' : '&before=${Uri.encodeQueryComponent(before)}';
    final res = await ApiService().get(
      'feed?type=posts$cursor',
      requireAuth: true,
      forceRefresh: true,
    );
    return FeedPage.fromJson(Map<String, dynamic>.from(res));
  }

  List<Post> _postsOf(FeedPage page) => [
    for (final i in page.items)
      if (i.post != null) i.post!,
  ];

  Future<void> _load({bool refresh = false}) async {
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    AppLogger.i(refresh ? 'Refreshing posts feed' : 'Loading posts feed', _tag);

    try {
      final page = await _fetch();
      final posts = _postsOf(page);
      AppLogger.i('Posts feed: ${posts.length} posts', _tag);
      if (!mounted) return;
      setState(() {
        _posts = posts;
        _nextBefore = page.nextBefore;
        _error = null;
      });
    } catch (e) {
      AppLogger.e('Posts feed load failed: $e', tag: _tag);
      if (!mounted) return;
      if (refresh && _posts.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Couldn't refresh. Try again.")),
        );
      } else {
        setState(() => _error = e.toString());
      }
    } finally {
      if (mounted && !refresh) setState(() => _loading = false);
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _nextBefore == null) return;
    setState(() => _loadingMore = true);

    try {
      final page = await _fetch(before: _nextBefore);
      final seen = _posts.map((p) => p.id).toSet();
      final fresh = _postsOf(page).where((p) => !seen.contains(p.id));
      AppLogger.i('Posts feed: +${fresh.length} posts', _tag);
      if (!mounted) return;
      setState(() {
        _posts = [..._posts, ...fresh];
        _nextBefore = page.nextBefore;
      });
    } catch (e) {
      AppLogger.e('Posts feed load-more failed: $e', tag: _tag);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _openProfile(UserSummary? user, int userId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserProfileScreen(userId: userId, initialUser: user),
      ),
    );
  }

  Future<void> _openComposer() async {
    final post = await Navigator.push<Post>(
      context,
      MaterialPageRoute(builder: (_) => const CreatePostScreen()),
    );
    // Your own posts aren't in this feed (it's other people's), so just
    // confirm it went out.
    if (post != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Posted! Find it in your library.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? const Color(0xFF0A092D) : const Color(0xFFF6F7FB);
    final text = dark ? Colors.white : const Color(0xFF282E3E);
    final subtext = dark ? const Color(0xFFB6BAD4) : const Color(0xFF586380);

    Widget body;
    if (_loading) {
      body = ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const [
          PostCardSkeleton(),
          SizedBox(height: 14),
          PostCardSkeleton(withImage: false),
          SizedBox(height: 14),
          PostCardSkeleton(),
        ],
      );
    } else if (_error != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 56, color: _accent),
              const SizedBox(height: 14),
              Text(
                "Couldn't load posts",
                style: TextStyle(
                  color: text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: _accent),
                onPressed: _load,
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
      );
    } else {
      body = RefreshIndicator(
        color: _accent,
        onRefresh: () => _load(refresh: true),
        child: ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          itemCount: _posts.length + 1,
          itemBuilder: (context, i) {
            if (i == _posts.length) {
              if (_posts.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: Column(
                    children: [
                      const Icon(Icons.article_outlined,
                          size: 56, color: _accent),
                      const SizedBox(height: 12),
                      Text(
                        'No posts yet',
                        style: TextStyle(
                          color: text,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              }
              if (_loadingMore) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(color: _accent),
                  ),
                );
              }
              if (_nextBefore == null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      "You've seen it all 🎉",
                      style: TextStyle(
                        color: subtext,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }
              return const SizedBox(height: 40);
            }

            final p = _posts[i];
            return Padding(
              key: ValueKey(p.id),
              padding: const EdgeInsets.only(bottom: 14),
              child: PostCard(
                post: p,
                onAuthorTap: () => _openProfile(p.user, p.userId),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          'Posts',
          style: TextStyle(
            color: text,
            fontWeight: FontWeight.w800,
            fontSize: 20,
          ),
        ),
        actions: [
          AnimatedOpacity(
            opacity: _showToTop ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: IconButton(
              tooltip: 'Back to top',
              icon: const Icon(Icons.vertical_align_top_rounded),
              onPressed: _showToTop
                  ? () => _scroll.animateTo(
                0,
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
              )
                  : null,
            ),
          ),
        ],
      ),
      body: body,
      floatingActionButton: FloatingActionButton(
        onPressed: _openComposer,
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        tooltip: 'New post',
        child: const Icon(Icons.edit_rounded),
      ),
    );
  }
}