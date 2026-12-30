import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../models/feed_item.dart';
import '../../models/topic.dart';
import '../../models/user_summary.dart';
import '../../services/api_service.dart';
import '../../services/block_service.dart';
import '../../services/config_service.dart';
import '../../services/topic_service.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/home_feed_set_card.dart';
import '../../widgets/post_card.dart';
import '../../widgets/topic_picker.dart';
import '../../l10n/l10n.dart';
import '../../Utils/app_theme.dart';
import '../../widgets/load_more_failed.dart';
import '../../widgets/scroll_when_small.dart';

/// Endless feed of everyone's public posts. With a topic selected it shows
/// everything tagged with it: posts AND flashcard sets.
class PostsFeedScreen extends StatefulWidget {
  /// Opens already filtered, e.g. after tapping #ExamTips on a post.
  final Topic? initialTopic;

  const PostsFeedScreen({super.key, this.initialTopic});

  @override
  State<PostsFeedScreen> createState() => _PostsFeedScreenState();
}

class _PostsFeedScreenState extends State<PostsFeedScreen> {
  static const _tag = 'PostsFeedScreen';

  final _scroll = ScrollController();

  List<Topic> _topics = [];
  Topic? _filter; // selected topic; null = All

  List<FeedItem> _items = [];
  String? _nextBefore;
  bool _loading = true;
  bool _loadingMore = false;
  bool _moreFailed = false; // waits for a tap on "retry"
  bool _showToTop = false;
  String? _error;

  /// Ignores responses that arrive after the filter changed.
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialTopic;
    _scroll.addListener(() {
      // Prefetch well before the bottom so scrolling never waits.
      if (_scroll.position.extentAfter < 1200) _loadMore();

      final show = _scroll.offset > 1500;
      if (show != _showToTop) setState(() => _showToTop = show);
    });
    AppLogger.i(
      'Posts feed opened${_filter != null ? " (#${_filter!.slug})" : ""}',
      _tag,
    );
    BlockService.changed.addListener(_onBlockChange);
    TopicService.popular().then((list) {
      if (mounted) setState(() => _topics = list);
    });
    _load();
  }

  @override
  void dispose() {
    BlockService.changed.removeListener(_onBlockChange);
    _scroll.dispose();
    super.dispose();
  }

  /// Someone was blocked: their posts and sets go, the rest stays in place.
  void _onBlockChange() {
    final change = BlockService.changed.value;
    if (!mounted || change == null || !change.blocked) return;
    // A page asked for before the block can still have them: ask again.
    final reload = _loading;
    _requestId++;
    setState(() {
      _loadingMore = false;
      _items = [..._items.where((i) => i.authorId != change.userId)];
    });
    reload || _items.isEmpty ? _load() : _fillScreen();
  }

  /// Few posts left: they don't fill the screen, so nobody can scroll to
  /// get the next page.
  void _fillScreen() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _scroll.hasClients && _scroll.position.extentAfter < 1200) {
        _loadMore();
      }
    });
  }

  Future<FeedPage> _fetch({String? before}) async {
    final params = <String>[
      // "All" = posts only; a topic = its posts and its sets.
      // Posts turned off: sets only.
      'type=${ConfigService.feedType ?? (_filter == null ? 'posts' : 'all')}',
      if (_filter != null) 'topic=${Uri.encodeQueryComponent(_filter!.slug)}',
      if (before != null) 'before=${Uri.encodeQueryComponent(before)}',
    ];
    final res = await ApiService().get(
      'feed?${params.join('&')}',
      requireAuth: true,
      forceRefresh: true,
    );
    return FeedPage.fromJson(Map<String, dynamic>.from(res));
  }

  Future<void> _load({bool refresh = false}) async {
    final id = ++_requestId;
    _loadingMore = _moreFailed = false; // its answer is ignored now
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    AppLogger.i(
      '${refresh ? "Refreshing" : "Loading"} posts feed '
      '(tag: ${_filter?.slug ?? "all"})',
      _tag,
    );

    try {
      final page = await _fetch();
      if (!mounted || id != _requestId) return; // filter changed meanwhile
      final items = page.items;
      AppLogger.i('Posts feed: ${items.length} items', _tag);
      setState(() {
        _items = items;
        _nextBefore = page.nextBefore;
        _error = null;
      });
    } catch (e) {
      AppLogger.e('Posts feed load failed: $e', tag: _tag);
      if (!mounted || id != _requestId) return;
      if (refresh && _items.isNotEmpty) {
        AppToast.error(context, tr("Couldn't refresh"), description: tr('Check your connection and try again.'));
      } else {
        setState(() => _error = AppErrors.friendly(e));
      }
    } finally {
      if (mounted && id == _requestId && !refresh) {
        setState(() => _loading = false);
      }
    }
  }

  void _retryMore() {
    setState(() => _moreFailed = false);
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _moreFailed || _nextBefore == null) return;
    final id = _requestId;
    setState(() => _loadingMore = true);

    try {
      final page = await _fetch(before: _nextBefore);
      if (!mounted || id != _requestId) return;
      final seen = _items.map((i) => i.key).toSet();
      final fresh = page.items.where((i) => !seen.contains(i.key));
      AppLogger.i('Posts feed: +${fresh.length} items', _tag);
      setState(() {
        _items = [..._items, ...fresh];
        _nextBefore = page.nextBefore;
      });
    } catch (e) {
      AppLogger.e('Posts feed load-more failed: $e', tag: _tag);
      if (mounted && id == _requestId) setState(() => _moreFailed = true);
    } finally {
      if (mounted && id == _requestId) setState(() => _loadingMore = false);
    }
  }

  void _selectTopic(Topic? t) {
    if (t == _filter) return;
    AppLogger.i('Filter: ${t?.slug ?? "all"}', _tag);
    setState(() {
      _filter = t;
      _items = [];
      _nextBefore = null;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
    _load();
  }

  void _openProfile(UserSummary? user, int userId) {
    AppRoutes.openUserProfile(context, userId: userId, initialUser: user);
  }

  Future<void> _openComposer() async {
    final post = await AppRoutes.openCreatePost(context);
    // Your own posts aren't in this feed (it's other people's), so just
    // confirm it went out.
    if (post != null && mounted) {
      AppToast.success(context, tr('Posted!'), description: tr('Find it in your library.'));
    }
  }

  void _scrollToTop() {
    AppLogger.i('Back to top', _tag);
    _scroll.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  // ---------------- UI ----------------

  Widget _filterChips() {
    // A tag opened from a post shows first, even if it isn't trending.
    final list = [
      if (_filter != null && !_topics.contains(_filter)) _filter!,
      ..._topics,
    ];

    return SizedBox(
      height: 42,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
        children: [
          TopicChip(
            topic: null,
            selected: _filter == null,
            onTap: () => _selectTopic(null),
          ),
          for (final t in list) ...[
            const SizedBox(width: 8),
            TopicChip(
              topic: t,
              selected: _filter == t,
              onTap: () => _selectTopic(t),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Everything comes from AppTheme, so this screen follows the
    // light/dark switch automatically.
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final bg = theme.scaffoldBackgroundColor;
    final text = scheme.onSurface;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final accent = scheme.primary;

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
      body = ScrollWhenSmall(child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded, size: 56, color: AppTheme.accentText(context)),
              const SizedBox(height: 14),
              Text(
                tr("Couldn't load posts"),
                style: TextStyle(
                  color: text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: subtext),
              ),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: accent,
                  foregroundColor: scheme.onPrimary,
                ),
                onPressed: _load,
                child: Text(tr('Try again')),
              ),
            ],
          ),
        ),
      ));
    } else {
      body = RefreshIndicator(
        color: accent,
        backgroundColor: theme.cardTheme.color ?? scheme.surface,
        onRefresh: () => _load(refresh: true),
        child: ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
          itemCount: _items.length + 1,
          itemBuilder: (context, i) {
            if (i == _items.length) {
              if (_items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.only(top: 80),
                  child: Column(
                    children: [
                      Icon(Icons.article_outlined, size: 56, color: AppTheme.accentText(context)),
                      const SizedBox(height: 12),
                      Text(
                        _filter == null
                            ? tr('No posts yet')
                            : trf('Nothing in {0} yet', [_filter!.hashtag]),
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
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: CircularProgressIndicator(color: accent),
                  ),
                );
              }
              if (_moreFailed) return LoadMoreFailed(onRetry: _retryMore);
              if (_nextBefore == null) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      tr("You've seen it all 🎉"),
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

            final item = _items[i];
            return Padding(
              key: ValueKey(item.key),
              padding: const EdgeInsets.only(bottom: 14),
              child: item.type == 'post'
                  ? PostCard(
                      post: item.post!,
                      onAuthorTap: () =>
                          _openProfile(item.post!.user, item.post!.userId),
                    )
                  : FeedSetCard(
                      set: item.set!,
                      onAuthorTap: () =>
                          _openProfile(item.set!.user, item.set!.userId),
                    ),
            );
          },
        ),
      );
    }

    return Scaffold(
      // Banner (free users only).
      bottomNavigationBar: const BannerAdBox(),
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        title: Text(_filter == null ? tr('Posts') : _filter!.hashtag),
        trailing: [
          // Fades in once you've scrolled a while.
          AnimatedOpacity(
            opacity: _showToTop ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: IgnorePointer(
              ignoring: !_showToTop,
              child: AppBarCircularButton(
                icon: Icons.vertical_align_top_rounded,
                iconSize: 20,
                tooltip: tr('Back to top'),
                onPressed: _scrollToTop,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _filterChips(),
          Expanded(child: body),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openComposer,
        backgroundColor: accent,
        foregroundColor: scheme.onPrimary,
        tooltip: tr('New post'),
        child: const Icon(Icons.edit_rounded),
      ),
    );
  }
}
