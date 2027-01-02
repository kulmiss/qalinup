import 'package:flutter/material.dart';

import '../../services/config_service.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/constants.dart';
import '../../dialogs/block_user_dialog.dart';
import '../../models/post.dart';
import '../../models/study_set.dart';
import '../../models/user_summary.dart';
import '../../services/api_service.dart';
import '../../services/block_service.dart';
import '../../widgets/home_feed_set_card.dart';
import '../../widgets/post_card.dart';
import '../../widgets/ad_widgets.dart';
import '../../Utils/app_toast.dart';
import '../../Utils/app_errors.dart';
import '../../l10n/l10n.dart';

/// Quizlet-style public profile: flat header, underline tabs,
/// name fades into the app bar, share + menu actions.
class UserProfileScreen extends StatefulWidget {
  final int userId;
  final UserSummary? initialUser;

  const UserProfileScreen({super.key, required this.userId, this.initialUser});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen>
    with SingleTickerProviderStateMixin, ClosesWhenBlocked {
  static const _tag = 'UserProfileScreen';

  @override
  int get authorId => widget.userId;

  late final TabController _tabs;

  /// Read once, so the tab count can't change while the screen is open.
  final bool _postsOn = ConfigService.postsEnabled;
  final bool _setsOn = ConfigService.setsEnabled;
  final _scroll = ScrollController();

  UserSummary? _user;
  int? _setsCount;
  int? _postsCount;
  bool _isMe = false;
  bool _showTitle = false;

  /// The server says there is no such user.
  bool _gone = false;

  /// Tells the lists to load again ("Refresh" in the menu).
  final _reloadLists = ValueNotifier(0);

  String get _profileLink => '${Constants.baseUrl}/u/${widget.userId}';

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    _tabs = TabController(
      length: (_setsOn ? 1 : 0) + (_postsOn ? 1 : 0),
      vsync: this,
    );
    _scroll.addListener(() {
      final show = _scroll.hasClients && _scroll.offset > 90;
      if (show != _showTitle) setState(() => _showTitle = show);
    });
    AppLogger.i('Profile opened for user ${widget.userId}', _tag);
    _loadProfile();
  }

  @override
  void dispose() {
    _tabs.dispose();
    _reloadLists.dispose();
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
        _gone = false;
      });
    } catch (e) {
      AppLogger.e('Profile load failed for ${widget.userId}: $e', tag: _tag);
      if (mounted && e is ApiException && e.statusCode == 404) {
        setState(() => _gone = true);
      }
    }
  }

  /// Your own post: open the editor, swap in the saved version.
  Future<void> _editPost(Post post, ValueChanged<Post?> update) async {
    AppLogger.i('Opening editor for post ${post.id}', 'UserProfileScreen');
    final updated = await AppRoutes.openCreatePost(context, post: post);
    if (updated != null && mounted) update(updated);
  }

  /// Your own post: confirm, delete, drop it from the list.
  Future<void> _deletePost(Post post, ValueChanged<Post?> update) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tr('Delete post?')),
        content: Text(tr("This can't be undone.")),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(tr('Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            child: Text(tr('Delete')),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;

    AppLogger.i('Deleting post ${post.id}', 'UserProfileScreen');
    try {
      await ApiService().deleteForGood('posts/${post.id}');
      if (!mounted) return;
      update(null);
      setState(() {
        if (_postsCount != null && _postsCount! > 0) _postsCount = _postsCount! - 1;
      });
      AppToast.success(context, tr('Post deleted'));
    } catch (e) {
      AppLogger.e('Delete post ${post.id} failed: $e', tag: 'UserProfileScreen');
      if (!mounted) return;
      AppToast.error(context, tr("Couldn't delete"), description: AppErrors.friendly(e));
    }
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _profileLink));
    if (!mounted) return;
    AppToast.success(context, tr('Profile link copied'));
  }

  /// Share sheet with a short message + the profile link.
  Future<void> _share(BuildContext buttonContext) async {
    final name = _user?.name ?? tr('Someone');
    final sets = _setsCount ?? 0;

    final text = [
      _isMe
          ? 'Check out my flashcard sets on ${Constants.appNameStill}!'
          : 'Check out $name on ${Constants.appNameStill}!',
      if (sets > 0) '📚 $sets flashcard sets',
      _profileLink,
    ].join('\n');

    // iPad needs to know where the share popover should point.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;

    AppLogger.i('Sharing profile ${widget.userId}', _tag);
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: '$name on ${Constants.appNameStill}',
          sharePositionOrigin: origin,
        ),
      );
      AppLogger.i(
        'Share profile ${widget.userId}: ${result.status.name}',
        _tag,
      );
    } catch (e) {
      AppLogger.e('Share failed for profile ${widget.userId}: $e', tag: _tag);
      _copyLink(); // fallback: at least copy the link
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;

    return Scaffold(
      // Banner (free users only).
      bottomNavigationBar: const BannerAdBox(),
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        // The page colour, not the blue of the theme: dark icons in light mode.
        foregroundColor: scheme.onSurface,
        iconTheme: IconThemeData(color: scheme.onSurface),
        actionsIconTheme: IconThemeData(color: scheme.onSurface),
        systemOverlayStyle: theme.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        title: AnimatedOpacity(
          opacity: _showTitle ? 1 : 0,
          duration: const Duration(milliseconds: 180),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              UserAvatar(user: _user, radius: 14),
              const SizedBox(width: 10),
              Flexible(
                child: NameWithTick(
                  _user?.name ?? '',
                  isPremium: _user?.isPremium ?? false,
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          // Builder: gives the share sheet this button's position.
          Builder(
            builder: (btnCtx) => IconButton(
              tooltip: tr('Share profile'),
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: () => _share(btnCtx),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (v) {
              if (v == 'copy') _copyLink();
              if (v == 'refresh') {
                _loadProfile();
                _reloadLists.value++;
              }
              if (v == 'block') {
                confirmBlockUser(context, userId: widget.userId, name: _user?.name);
              }
            },
            itemBuilder: (_) => [
              _menuItem(
                'copy',
                Icons.link_rounded,
                tr('Copy profile link'),
                scheme.onSurface,
              ),
              _menuItem(
                'refresh',
                Icons.refresh_rounded,
                tr('Refresh'),
                scheme.onSurface,
              ),
              if (!_isMe && !BlockService.isMe(widget.userId))
                _menuItem(
                  'block',
                  Icons.block_rounded,
                  tr('Block user'),
                  Colors.redAccent,
                ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: NestedScrollView(
        controller: _scroll,
        headerSliverBuilder: (context, _) => [
          SliverToBoxAdapter(
            child: _Header(
              user: _user,
              gone: _gone,
              isMe: _isMe,
              setsCount: _setsCount,
              postsCount: _postsCount,
            ),
          ),
          if (_tabs.length > 0)
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedTabs(
                background: bg,
                child: _UnderlineTabs(
                  controller: _tabs,
                  labels: [
                    if (_setsOn)
                      _setsCount == null
                          ? tr('Flashcard sets')
                          : trf('Flashcard sets ({0})', [_setsCount]),
                    if (_postsOn)
                      _postsCount == null ? tr('Posts') : trf('Posts ({0})', [_postsCount]),
                  ],
                ),
              ),
            ),
        ],
        body: TabBarView(
          controller: _tabs,
          children: [
            if (_setsOn)
              _UserList<StudySet>(
                key: const PageStorageKey('profile-sets'),
                endpoint: 'users/${widget.userId}/sets',
                reload: _reloadLists,
                onRefresh: _loadProfile,
                fromJson: StudySet.fromJson,
                emptyIcon: Icons.style_outlined,
                emptyTitle: _isMe ? tr("You haven't made any sets") : tr('No sets yet'),
                emptyText: _isMe
                    ? tr('Your flashcard sets will show up here')
                    : tr("This user hasn't shared any public sets"),
                itemBuilder: (s, _) => FeedSetCard(set: s, showAuthor: false),
              ),
            if (_postsOn)
              _UserList<Post>(
                key: const PageStorageKey('profile-posts'),
                endpoint: 'users/${widget.userId}/posts',
                reload: _reloadLists,
                onRefresh: _loadProfile,
                fromJson: Post.fromJson,
                emptyIcon: Icons.article_outlined,
                emptyTitle: _isMe ? tr("You haven't posted yet") : tr('No posts yet'),
                emptyText: _isMe
                    ? tr('Your posts will show up here')
                    : tr("This user hasn't shared any public posts"),
                // Your own profile: the ⋮ menu gets Edit and Delete.
                itemBuilder: (p, update) => PostCard(
                  key: ValueKey(p.id),
                  post: p,
                  onEdit: _isMe ? () => _editPost(p, update) : null,
                  onDelete: _isMe ? () => _deletePost(p, update) : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  PopupMenuItem<String> _menuItem(
    String value,
    IconData icon,
    String text,
    Color color,
  ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: color == Colors.redAccent ? color : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Header: avatar left, name + stats right (Quizlet layout)
// =====================================================================
class _Header extends StatelessWidget {
  final UserSummary? user;
  final bool gone;
  final bool isMe;
  final int? setsCount;
  final int? postsCount;

  const _Header({
    required this.user,
    required this.gone,
    required this.isMe,
    required this.setsCount,
    required this.postsCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final name = user?.name ?? (gone ? tr('User not found') : '');

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(user: user, radius: 38),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    name.isEmpty
                        ? Container(
                            width: 140,
                            height: 22,
                            decoration: BoxDecoration(
                              color: border,
                              borderRadius: BorderRadius.circular(8),
                            ),
                          )
                        : NameWithTick(
                            name,
                            isPremium: user?.isPremium ?? false,
                            maxLines: 2,
                            style: TextStyle(
                              color: scheme.onSurface,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                    const SizedBox(height: 6),
                    if (isMe)
                      _Badge(
                        icon: Icons.person_rounded,
                        text: tr('Your profile'),
                        color: scheme.primary,
                      )
                    else
                      _Badge(
                        icon: Icons.public_rounded,
                        text: tr('Public profile'),
                        color: subtext,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Flat stat boxes
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch, // same height
              children: [
                if (ConfigService.setsEnabled)
                  Expanded(
                    child: _StatBox(value: setsCount, label: tr('Flashcard sets')),
                  ),
                if (ConfigService.postsEnabled) ...[
                  if (ConfigService.setsEnabled) const SizedBox(width: 12),
                  Expanded(
                    child: _StatBox(value: postsCount, label: tr('Posts')),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Badge({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                color: color,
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

class _StatBox extends StatelessWidget {
  final int? value;
  final String label;

  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value?.toString() ?? '–',
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: subtext,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Pinned underline tabs (Quizlet style)
// =====================================================================
class _PinnedTabs extends SliverPersistentHeaderDelegate {
  final Widget child;
  final Color background;

  const _PinnedTabs({required this.child, required this.background});

  static const _height = 48.0;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    return ColoredBox(color: background, child: child);
  }

  @override
  bool shouldRebuild(_PinnedTabs old) => true;
}

class _UnderlineTabs extends StatelessWidget {
  final TabController controller;
  final List<String> labels;

  const _UnderlineTabs({required this.controller, required this.labels});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    return TabBar(
      controller: controller,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      labelPadding: const EdgeInsets.symmetric(horizontal: 12),
      dividerColor: border,
      dividerHeight: 2,
      overlayColor: WidgetStateProperty.all(Colors.transparent),
      labelColor: scheme.onSurface,
      unselectedLabelColor: subtext,
      labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      unselectedLabelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      indicatorSize: TabBarIndicatorSize.label,
      indicator: UnderlineTabIndicator(
        borderSide: BorderSide(color: scheme.primary, width: 3),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
      tabs: [for (final l in labels) Tab(text: l)],
    );
  }
}

// =====================================================================
// One tab's list (pull to refresh, kept alive between tab switches)
// =====================================================================
class _UserList<T> extends StatefulWidget {
  final String endpoint;
  /// Loads the list again when it changes.
  final Listenable reload;
  /// Loads the rest of the page (name, numbers) together with the list.
  final Future<void> Function() onRefresh;
  final T Function(Map<String, dynamic>) fromJson;
  /// Builds one row. Call `update(newItem)` to replace it, `update(null)`
  /// to remove it.
  final Widget Function(T item, ValueChanged<T?> update) itemBuilder;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyText;

  const _UserList({
    super.key,
    required this.endpoint,
    required this.reload,
    required this.onRefresh,
    required this.fromJson,
    required this.itemBuilder,
    required this.emptyIcon,
    required this.emptyTitle,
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
    widget.reload.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.reload.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    AppLogger.i('Loading ${widget.endpoint}', 'UserProfileScreen');
    try {
      final res = await ApiService().getAll(widget.endpoint);
      final list = res
          .map((e) => widget.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      AppLogger.i(
        'Loaded ${list.length} from ${widget.endpoint}',
        'UserProfileScreen',
      );
      if (mounted) {
        setState(() {
          _items = list;
          _error = null;
        });
      }
    } catch (e) {
      AppLogger.e(
        'Loading ${widget.endpoint} failed: $e',
        tag: 'UserProfileScreen',
      );
      if (mounted && _items.isEmpty) setState(() => _error = AppErrors.friendly(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Replace (or with null, remove) one item in place.
  void _update(T item, T? next) {
    final i = _items.indexOf(item);
    if (i < 0) return;
    setState(() {
      _items = [..._items];
      if (next == null) {
        _items.removeAt(i);
      } else {
        _items[i] = next;
      }
    });
  }

  void _retry() {
    setState(() => _loading = true);
    _refresh();
  }

  Future<void> _refresh() => Future.wait([_load(), widget.onRefresh()]);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_loading) {
      return ListView(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: const [
          PostCardSkeleton(withImage: false),
          SizedBox(height: 12),
          PostCardSkeleton(withImage: false),
        ],
      );
    }

    return RefreshIndicator(
      color: scheme.primary,
      backgroundColor: theme.cardTheme.color ?? scheme.surface,
      onRefresh: _refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          if (_error != null)
            _EmptyState(
              icon: Icons.wifi_off_rounded,
              title: tr("Couldn't load"),
              text: _error!,
              action: OutlinedButton(
                onPressed: _retry,
                child: Text(tr('Try again')),
              ),
            )
          else if (_items.isEmpty)
            _EmptyState(
              icon: widget.emptyIcon,
              title: widget.emptyTitle,
              text: widget.emptyText,
            )
          else
            for (final item in _items) ...[
              widget.itemBuilder(item, (next) => _update(item, next)),
              const SizedBox(height: 12),
            ],
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.text,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Icon(icon, size: 56, color: subtext.withValues(alpha: 0.6)),
          const SizedBox(height: 14),
          Text(
            title,
            style: TextStyle(
              color: scheme.onSurface,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: subtext, fontSize: 13),
          ),
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    );
  }
}
