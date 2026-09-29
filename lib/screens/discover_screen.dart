import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/feed_item.dart';
import '../models/study_set.dart';
import '../models/user_summary.dart';
import '../services/api_service.dart';
import '../widgets/feed_set_card.dart';
import '../widgets/post_card.dart';
import 'posts_feed_screen.dart';
import 'study_set_detail_screen.dart';
import 'user_profile_screen.dart';

/// A creator shown in the "Top creators" row.
class _Creator {
  final UserSummary user;
  final int setsCount;

  const _Creator(this.user, this.setsCount);
}

/// Home tab, Quizlet-style: a few shuffled "good stuff" rows on top,
/// then the endless community feed underneath.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen>
    with AutomaticKeepAliveClientMixin {
  static const _tag = 'DiscoverScreen';

  final _scroll = ScrollController();

  // Top sections (from GET /home)
  List<StudySet> _jumpBackIn = [];
  List<StudySet> _othersStudying = [];
  List<StudySet> _popularSets = [];
  List<_Creator> _creators = [];

  // Community feed (from GET /feed)
  List<FeedItem> _items = [];
  String? _nextBefore;

  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      // Start fetching the next page a bit before the bottom.
      if (_scroll.position.extentAfter < 600) _loadMore();
    });
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  // ---------------- Data ----------------

  Future<void> _fetchHome({required bool fresh}) async {
    final res = await ApiService().get(
      'home',
      requireAuth: true,
      // First open can use the cache for an instant home; pull reshuffles.
      forceRefresh: fresh,
    );
    final data = Map<String, dynamic>.from(res);

    List<StudySet> sets(String key) => (data[key] as List? ?? [])
        .map((e) => StudySet.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final jump = sets('jump_back_in');
    final studying = sets('others_studying');
    final popular = sets('popular_sets');
    final creators = (data['creators'] as List? ?? []).map((e) {
      final m = Map<String, dynamic>.from(e);
      return _Creator(UserSummary.fromJson(m), m['sets_count'] as int? ?? 0);
    }).toList();

    AppLogger.i(
      'Home sections: jump ${jump.length}, studying ${studying.length}, '
      'popular ${popular.length}, '
      'creators ${creators.length}',
      _tag,
    );

    if (!mounted) return;
    setState(() {
      _jumpBackIn = jump;
      _othersStudying = studying;
      _popularSets = popular;
      _creators = creators;
    });
  }

  Future<FeedPage> _fetchFeed({String? before}) async {
    final endpoint = before == null
        ? 'feed'
        : 'feed?before=${Uri.encodeQueryComponent(before)}';
    final res = await ApiService().get(
      endpoint,
      requireAuth: true,
      forceRefresh: true,
    );
    return FeedPage.fromJson(Map<String, dynamic>.from(res));
  }

  Future<void> _load({bool refresh = false}) async {
    if (!refresh) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    AppLogger.i(refresh ? 'Refreshing home' : 'Loading home', _tag);

    // Sections failing shouldn't take the whole page down.
    final sections = _fetchHome(fresh: refresh).catchError((Object e) {
      AppLogger.w('Home sections failed: $e', _tag);
    });

    try {
      final page = await _fetchFeed();
      await sections;
      AppLogger.i(
        'Feed loaded: ${page.items.length} items, more: ${page.nextBefore != null}',
        _tag,
      );
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _nextBefore = page.nextBefore;
        _error = null;
      });
    } catch (e) {
      AppLogger.e('Home load failed (refresh: $refresh): $e', tag: _tag);
      if (!mounted) return;
      if (refresh && _items.isNotEmpty) {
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
    AppLogger.i('Loading more feed before $_nextBefore', _tag);

    try {
      final page = await _fetchFeed(before: _nextBefore);
      AppLogger.i('Feed page: +${page.items.length} items', _tag);
      if (!mounted) return;

      // Skip anything already shown (items sharing a timestamp).
      final seen = _items.map((i) => i.key).toSet();
      setState(() {
        _items = [..._items, ...page.items.where((i) => !seen.contains(i.key))];
        _nextBefore = page.nextBefore;
      });
    } catch (e) {
      AppLogger.e('Feed load-more failed: $e', tag: _tag);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  void _openProfile(UserSummary? user, int userId) {
    AppLogger.i('Opening profile of user $userId', _tag);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserProfileScreen(userId: userId, initialUser: user),
      ),
    );
  }

  void _openSet(StudySet set) {
    AppLogger.i('Opening set ${set.id} from home', _tag);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StudySetDetailScreen(set: set)),
    );
  }

  void _openPostsFeed() {
    AppLogger.i('Opening posts feed', _tag);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PostsFeedScreen()),
    );
  }

  static String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final c = _HomeColors.of(context);

    if (_loading) return ColoredBox(color: c.bg, child: _skeleton());

    if (_error != null) {
      return ColoredBox(
        color: c.bg,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 56, color: _accent),
                const SizedBox(height: 14),
                Text(
                  "Couldn't load home",
                  style: TextStyle(
                    color: c.text,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: c.subtext),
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
        ),
      );
    }

    return ColoredBox(
      color: c.bg,
      child: RefreshIndicator(
        color: _accent,
        onRefresh: () => _load(refresh: true),
        child: ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 24),
          // top sections + feed items + footer
          itemCount: _items.length + 2,
          itemBuilder: (context, i) {
            if (i == 0) return _topSections(c);
            if (i == _items.length + 1) return _footer(c);

            final item = _items[i - 1];
            return Padding(
              key: ValueKey(item.key),
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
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
      ),
    );
  }

  Widget _topSections(_HomeColors c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Greeting
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting(),
                style: TextStyle(
                  color: c.text,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Here\'s something good to study today',
                style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),

        if (_jumpBackIn.isNotEmpty) ...[
          _SectionTitle('Jump back in', c),
          _Carousel(
            height: 150,
            children: [
              for (final s in _jumpBackIn)
                _SetTile(set: s, showAuthor: false, onTap: () => _openSet(s)),
            ],
          ),
        ],

        if (_othersStudying.isNotEmpty) ...[
          _SectionTitle('What others are studying', c),
          _Carousel(
            height: 156,
            children: [
              for (final s in _othersStudying)
                _StudyingTile(
                  set: s,
                  onTap: () => _openSet(s),
                  onAuthorTap: () => _openProfile(s.user, s.userId),
                ),
            ],
          ),
        ],

        if (_popularSets.isNotEmpty) ...[
          _SectionTitle('Popular flashcard sets', c),
          _Carousel(
            height: 150,
            children: [
              for (final s in _popularSets)
                _SetTile(
                  set: s,
                  onTap: () => _openSet(s),
                  onAuthorTap: () => _openProfile(s.user, s.userId),
                ),
            ],
          ),
        ],

        if (_creators.isNotEmpty) ...[
          _SectionTitle('Top creators', c),
          _Carousel(
            height: 120,
            spacing: 6,
            children: [
              for (final cr in _creators)
                _CreatorTile(
                  creator: cr,
                  onTap: () => _openProfile(cr.user, cr.user.id),
                ),
            ],
          ),
        ],

        _PostsBanner(onTap: _openPostsFeed),

        _SectionTitle(
          'Latest from the community',
          c,
          actionLabel: 'All posts',
          onAction: _openPostsFeed,
        ),
      ],
    );
  }

  Widget _footer(_HomeColors c) {
    if (_items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(32, 30, 32, 0),
        child: Column(
          children: [
            const Icon(Icons.travel_explore_rounded, size: 48, color: _accent),
            const SizedBox(height: 10),
            Text(
              'Public posts and sets from others will show up here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }
    if (_loadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: CircularProgressIndicator(color: _accent)),
      );
    }
    if (_nextBefore == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            "You're all caught up",
            style: TextStyle(color: c.subtext, fontWeight: FontWeight.w600),
          ),
        ),
      );
    }
    return const SizedBox(height: 40);
  }

  Widget _skeleton() {
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: const [
        ImageSkeleton(height: 26, width: 220, radius: 8, showIcon: false),
        SizedBox(height: 8),
        ImageSkeleton(height: 14, width: 180, radius: 7, showIcon: false),
        SizedBox(height: 28),
        ImageSkeleton(height: 16, width: 140, radius: 8, showIcon: false),
        SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: Row(
            children: [
              Expanded(child: ImageSkeleton(radius: 18, showIcon: false)),
              SizedBox(width: 12),
              Expanded(child: ImageSkeleton(radius: 18, showIcon: false)),
            ],
          ),
        ),
        SizedBox(height: 28),
        PostCardSkeleton(),
      ],
    );
  }
}

// =====================================================================
// Pieces
// =====================================================================
const _accent = Color(0xFF4255FF);

class _HomeColors {
  final Color bg, card, text, subtext, border;

  const _HomeColors(this.bg, this.card, this.text, this.subtext, this.border);

  static _HomeColors of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return _HomeColors(
      theme.scaffoldBackgroundColor, // bg
      theme.cardTheme.color ?? scheme.surface, // card
      scheme.onSurface, // text
      theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant, // subtext
      theme.dividerTheme.color ?? scheme.outlineVariant, // border
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final _HomeColors c;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _SectionTitle(
    this.title,
    this.c, {
    this.actionLabel,
    this.onAction,
  }) : icon = null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: _accent, size: 20),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: c.text,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                children: [
                  Text(
                    actionLabel!,
                    style: const TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: _accent,
                    size: 20,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Horizontal, swipeable row of tiles.
class _Carousel extends StatelessWidget {
  final double height;
  final double spacing;
  final List<Widget> children;

  const _Carousel({
    required this.height,
    required this.children,
    this.spacing = 12,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: children.length,
        separatorBuilder: (_, __) => SizedBox(width: spacing),
        itemBuilder: (_, i) => children[i],
      ),
    );
  }
}

/// Compact set card for the carousels.
class _SetTile extends StatelessWidget {
  final StudySet set;
  final VoidCallback onTap;
  final VoidCallback? onAuthorTap;
  final bool showAuthor;

  const _SetTile({
    required this.set,
    required this.onTap,
    this.onAuthorTap,
    this.showAuthor = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    final terms =
        '${set.flashcardsCount} ${set.flashcardsCount == 1 ? 'term' : 'terms'}';

    return SizedBox(
      width: 250,
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  set.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    terms,
                    style: const TextStyle(
                      color: _accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const Spacer(),
                if (showAuthor)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAuthorTap,
                    child: Row(
                      children: [
                        UserAvatar(user: set.user, radius: 10),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            set.authorName ?? 'Unknown',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: c.text,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      const Icon(
                        Icons.play_circle_fill_rounded,
                        color: _accent,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Continue studying',
                        style: TextStyle(
                          color: c.subtext,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CreatorTile extends StatelessWidget {
  final _Creator creator;
  final VoidCallback onTap;

  const _CreatorTile({required this.creator, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 84,
        child: Column(
          children: [
            UserAvatar(user: creator.user, radius: 30),
            const SizedBox(height: 6),
            Text(
              creator.user.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: c.text,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${creator.setsCount} ${creator.setsCount == 1 ? 'set' : 'sets'}',
              style: TextStyle(
                color: c.subtext,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Flat card that opens the posts-only feed (Quizlet-style, no gradient).
class _PostsBanner extends StatelessWidget {
  final VoidCallback onTap;

  const _PostsBanner({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border, width: 1.5),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.dynamic_feed_rounded,
                  color: _accent,
                  size: 26,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Browse all posts',
                        style: TextStyle(
                          color: c.text,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'See what everyone is sharing',
                        style: TextStyle(color: c.subtext, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: c.subtext),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "What others are studying" card: study icon, title, term count, author.
class _StudyingTile extends StatelessWidget {
  final StudySet set;
  final VoidCallback onTap;
  final VoidCallback onAuthorTap;

  const _StudyingTile({
    required this.set,
    required this.onTap,
    required this.onAuthorTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = _HomeColors.of(context);
    final terms =
        '${set.flashcardsCount} ${set.flashcardsCount == 1 ? 'term' : 'terms'}';

    return SizedBox(
      width: 210,
      child: Material(
        color: c.card,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: c.border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Study icon
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: _accent,
                    size: 20,
                  ),
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  set.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: c.text,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const Spacer(),

                // Terms · by author
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAuthorTap,
                  child: Row(
                    children: [
                      UserAvatar(user: set.user, radius: 9),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '$terms · ${set.authorName ?? 'Unknown'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: c.subtext,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
