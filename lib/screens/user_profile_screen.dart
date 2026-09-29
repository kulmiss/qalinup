import 'package:flutter/material.dart';

import '../Utils/app_logger.dart';
import '../models/post.dart';
import '../models/study_set.dart';
import '../models/user_summary.dart';
import '../services/api_service.dart';
import '../widgets/custom_app_bar.dart';
import '../widgets/feed_set_card.dart';
import '../widgets/post_card.dart';

/// Another user's public profile: header + Sets / Posts tabs.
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
  static const _tabLabels = ['Sets', 'Posts'];

  late final TabController _tabs;
  UserSummary? _user;
  int? _setsCount;
  int? _postsCount;
  bool _isMe = false;

  @override
  void initState() {
    super.initState();
    _user = widget.initialUser;
    _tabs = TabController(length: _tabLabels.length, vsync: this);
    AppLogger.i('Profile opened for user ${widget.userId}', _tag);
    _loadProfile();
  }

  @override
  void dispose() {
    _tabs.dispose();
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
    // Everything comes from AppTheme, so the screen follows light/dark.
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final bg = theme.scaffoldBackgroundColor;
    final text = scheme.onSurface;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final track = theme.cardTheme.color ?? scheme.surfaceContainerHigh;
    final tabBorder = isDark ? Colors.white : scheme.primary;
    final anim = _tabs.animation!;

    Widget stat(int? value, String label) => Column(
      children: [
        Text(
          value?.toString() ?? '–',
          style: TextStyle(
            color: text,
            fontSize: 20,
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
    );

    return Scaffold(
      backgroundColor: bg,
      appBar: CustomAppBar(backgroundColor: bg, showBackButton: true),
      body: Column(
        children: [
          // ---- Header ----
          UserAvatar(user: _user, radius: 42),
          const SizedBox(height: 12),
          Text(
            _user?.name ?? '',
            style: TextStyle(
              color: text,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (_isMe)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'This is you',
                style: TextStyle(color: subtext, fontWeight: FontWeight.w600),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              stat(_setsCount, 'Sets'),
              const SizedBox(width: 40),
              stat(_postsCount, 'Posts'),
            ],
          ),
          const SizedBox(height: 18),

          // ---- Tabs (same pill style as the library) ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(
              height: 42,
              child: TabBar(
                controller: _tabs,
                indicator: const BoxDecoration(),
                labelPadding: EdgeInsets.zero,
                dividerColor: Colors.transparent,
                overlayColor: WidgetStateProperty.all(Colors.transparent),
                labelColor: text,
                unselectedLabelColor: subtext,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
                tabs: [
                  for (var i = 0; i < _tabLabels.length; i++)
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
                              color: selected ? tabBorder : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: child,
                        );
                      },
                      child: Text(_tabLabels[i]),
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _UserList<StudySet>(
                  endpoint: 'users/${widget.userId}/sets',
                  fromJson: StudySet.fromJson,
                  emptyIcon: Icons.style_rounded,
                  emptyText: 'No public flashcard sets yet',
                  itemBuilder: (s) => FeedSetCard(set: s, showAuthor: false),
                ),
                _UserList<Post>(
                  endpoint: 'users/${widget.userId}/posts',
                  fromJson: Post.fromJson,
                  emptyIcon: Icons.article_outlined,
                  emptyText: 'No public posts yet',
                  itemBuilder: (p) => PostCard(post: p),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A pull-to-refresh list for one of the profile tabs.
class _UserList<T> extends StatefulWidget {
  final String endpoint;
  final T Function(Map<String, dynamic>) fromJson;
  final Widget Function(T) itemBuilder;
  final IconData emptyIcon;
  final String emptyText;

  const _UserList({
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
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Center(
                child: Text(
                  "Couldn't load. Pull to retry.",
                  style: TextStyle(color: subtext),
                ),
              ),
            )
          else if (_items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: Column(
                children: [
                  Icon(widget.emptyIcon, size: 48, color: accent),
                  const SizedBox(height: 10),
                  Text(
                    widget.emptyText,
                    style: TextStyle(
                      color: subtext,
                      fontWeight: FontWeight.w600,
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
