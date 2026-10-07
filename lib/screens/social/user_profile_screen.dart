import 'package:flutter/material.dart';

import '../../Utils/app_logger.dart';
import '../../models/post.dart';
import '../../models/study_set.dart';
import '../../models/user_summary.dart';
import '../../services/api_service.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/home_feed_set_card.dart';
import '../../widgets/post_card.dart';

/// A user's public profile: big header that scrolls away, pinned
/// Sets / Posts tabs, and the name slides into the app bar.
class UserProfileScreen extends StatefulWidget {
  final int userId;

  /// Shown instantly while the full profile loads (from the feed item).
  final UserSummary? initialUser;

  const UserProfileScreen({super.key, required this.userId, this.initialUser});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen>
    with SingleTickerProviderStateMixin {
  static const _tag = 'UserProfileScreen';

  late final TabController _tabs;
  final _scroll = ScrollController();

  UserSummary? _user;
  int? _setsCount;
  int? _postsCount;
  bool _isMe = false;

  /// Name shows in the app bar once the header has scrolled away.
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    _tabs = TabController(length: 2, vsync: this);
    _scroll.addListener(() {
      final show = _scroll.hasClients && _scroll.offset > 150;
      if (show != _showTitle) setState(() => _showTitle = show);
    });
    AppLogger.i('Profile opened for user ${widget.userId}', _tag);
    _loadProfile();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final res = await ApiService().get(
        'users/${widget.userId}',
        requireAuth: true,
        forceRefresh: true,
      );
      final data = Map<String, dynamic>.from(res);
      AppLogger.i(
        'Profile loaded: sets ${data['sets_count']}, posts ${data['posts_count']}',
        _tag,
      );
      if (!mounted) return;
      setState(() {
        _user = UserSummary.fromJson(data);
        _setsCount = data['sets_count'] as int?;
        _postsCount = data['posts_count'] as int?;
        _isMe = data['is_me'] == true;
      });
    } catch (e) {
      AppLogger.e('Profile load failed for ${widget.userId}: $e', tag: _tag);
      // The tabs still work; the header just keeps the initial data.
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(
        backgroundColor: bg,
        showBackButton: true,
        // Slides in once the big header is gone.
        title: AnimatedOpacity(
          opacity: _showTitle ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserAvatar(user: _user, radius: 14),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _user?.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      body: NestedScrollView(
        controller: _scroll,
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: _Header(
              user: _user,
              isMe: _isMe,
              setsCount: _setsCount,
              postsCount: _postsCount,
              onTapSets: () => _tabs.animateTo(0),
              onTapPosts: () => _tabs.animateTo(1),
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedTabs(
              background: bg,
              child: _PillTabs(
                controller: _tabs,
                labels: [
                  _setsCount == null ? 'Sets' : 'Sets · $_setsCount',
                  _postsCount == null ? 'Posts' : 'Posts · $_postsCount',
                ],
              ),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            _UserList<StudySet>(
              key: const PageStorageKey('profile-sets'),
              endpoint: 'users/${widget.userId}/sets',
              fromJson: StudySet.fromJson,
              emptyIcon: Icons.style_rounded,
              emptyText: _isMe
                  ? "You haven't made any sets yet"
                  : 'No public flashcard sets yet',
              itemBuilder: (s) => FeedSetCard(set: s, showAuthor: false),
            ),
            _UserList<Post>(
              key: const PageStorageKey('profile-posts'),
              endpoint: 'users/${widget.userId}/posts',
              fromJson: Post.fromJson,
              emptyIcon: Icons.article_outlined,
              emptyText: _isMe
                  ? "You haven't posted anything yet"
                  : 'No public posts yet',
              itemBuilder: (p) => PostCard(post: p),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Header: avatar with a ring, name, "This is you" chip, stats card
// =====================================================================
class _Header extends StatelessWidget {
  final UserSummary? user;
  final bool isMe;
  final int? setsCount;
  final int? postsCount;
  final VoidCallback onTapSets;
  final VoidCallback onTapPosts;

  const _Header({
    required this.user,
    required this.isMe,
    required this.setsCount,
    required this.postsCount,
    required this.onTapSets,
    required this.onTapPosts,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final name = user?.name ?? '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
      child: Column(
        children: [
          // Avatar with a brand-colour ring
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: scheme.primary, width: 2.5),
            ),
            child: UserAvatar(user: user, radius: 46),
          ),
          const SizedBox(height: 14),

          // Name (skeleton bar until we have it)
          name.isEmpty
              ? Container(
                  width: 140,
                  height: 22,
                  decoration: BoxDecoration(
                    color: border,
                    borderRadius: BorderRadius.circular(6),
                  ),
                )
              : Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.3,
                  ),
                ),

          if (isMe) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'This is you',
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],

          const SizedBox(height: 18),

          // Stats card — tap a number to jump to that tab
          Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border, width: 1.5),
            ),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _Stat(
                      icon: Icons.style_rounded,
                      value: setsCount,
                      label: 'Flashcard sets',
                      onTap: onTapSets,
                    ),
                  ),
                  VerticalDivider(width: 1, thickness: 1.5, color: border),
                  Expanded(
                    child: _Stat(
                      icon: Icons.article_rounded,
                      value: postsCount,
                      label: 'Posts',
                      onTap: onTapPosts,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Quiet hint on someone else's profile
          if (!isMe && (setsCount ?? 0) + (postsCount ?? 0) > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Only public sets and posts are shown',
              style: TextStyle(color: subtext, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final int? value;
  final String label;
  final VoidCallback onTap;

  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
                Text(
                  value?.toString() ?? '–',
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: subtext,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Pinned pill tabs
// =====================================================================
class _PinnedTabs extends SliverPersistentHeaderDelegate {
  final Widget child;
  final Color background;

  const _PinnedTabs({required this.child, required this.background});

  static const _height = 58.0;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    return ColoredBox(
      color: background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: child,
      ),
    );
  }

  @override
  bool shouldRebuild(_PinnedTabs old) => true; // labels change with counts
}

class _PillTabs extends StatelessWidget {
  final TabController controller;
  final List<String> labels;

  const _PillTabs({required this.controller, required this.labels});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final text = scheme.onSurface;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final track = theme.cardTheme.color ?? scheme.surfaceContainerHigh;
    final selectedBorder = isDark ? Colors.white : scheme.primary;
    final anim = controller.animation!;

    return TabBar(
      controller: controller,
      indicator: const BoxDecoration(),
      labelPadding: EdgeInsets.zero,
      dividerColor: Colors.transparent,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      labelColor: text,
      unselectedLabelColor: subtext,
      labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      tabs: [
        for (var i = 0; i < labels.length; i++)
          AnimatedBuilder(
            animation: anim,
            builder: (context, child) {
              final selected = anim.value.round() == i;
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Colors.transparent : track,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: selected ? selectedBorder : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: child,
              );
            },
            child: Text(labels[i]),
          ),
      ],
    );
  }
}

// =====================================================================
// One tab's list (pull to refresh, kept alive between tab switches)
// =====================================================================
class _UserList<T> extends StatefulWidget {
  final String endpoint;
  final T Function(Map<String, dynamic>) fromJson;
  final Widget Function(T) itemBuilder;
  final IconData emptyIcon;
  final String emptyText;

  const _UserList({
    super.key,
    required this.endpoint,
    required this.fromJson,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyText,
  });

  @override
  State<_UserList<T>> createState() => _UserListState<T>();
}

class _UserListState<T> extends State<_UserList<T>>
    with AutomaticKeepAliveClientMixin {
  List<T> _items = [];
  bool _loading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    AppLogger.i('Loading ${widget.endpoint}', 'UserProfileScreen');
    try {
      final res = await ApiService().get(
        widget.endpoint,
        requireAuth: true,
        forceRefresh: true,
      );
      final list = (res as List)
          .map((e) => widget.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      AppLogger.i(
        'Loaded ${list.length} from ${widget.endpoint}',
        'UserProfileScreen',
      );
      if (mounted) {
        setState(() {
          _items = list;
          _error = null; // a successful pull clears an earlier error
        });
      }
    } catch (e) {
      AppLogger.e(
        'Loading ${widget.endpoint} failed: $e',
        tag: 'UserProfileScreen',
      );
      if (mounted && _items.isEmpty) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final accent = scheme.primary;

    if (_loading) {
      return ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const [
          PostCardSkeleton(withImage: false),
          SizedBox(height: 14),
          PostCardSkeleton(withImage: false),
        ],
      );
    }

    return RefreshIndicator(
      color: accent,
      backgroundColor: theme.cardTheme.color ?? scheme.surface,
      onRefresh: _load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Icon(Icons.wifi_off_rounded, size: 44, color: accent),
                  const SizedBox(height: 10),
                  Text(
                    "Couldn't load. Pull to retry.",
                    style: TextStyle(color: subtext),
                  ),
                ],
              ),
            )
          else if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.emptyIcon, size: 34, color: accent),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    widget.emptyText,
                    style: TextStyle(
                      color: subtext,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            )
          else
            for (final item in _items) ...[
              widget.itemBuilder(item),
              const SizedBox(height: 14),
            ],
        ],
      ),
    );
  }
}
