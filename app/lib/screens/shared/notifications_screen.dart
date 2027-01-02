import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../Utils/app_toast.dart';
import '../../l10n/l10n.dart';
import '../../models/app_notification.dart';
import '../../services/block_service.dart';
import '../../services/deep_link_service.dart';
import '../../services/notification_service.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/auto_text.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/post_card.dart';
import '../../Utils/app_theme.dart';
import '../../widgets/load_more_failed.dart';
import '../../widgets/scroll_when_small.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  static const _tag = 'NotificationsScreen';

  final _scroll = ScrollController();
  List<AppNotification> _items = [];
  int _page = 1;
  bool _more = false;
  bool _loading = true;
  bool _loadingMore = false;
  bool _moreFailed = false; // waits for a tap on "retry"
  String? _error;

  // Sort / filter (top-right button).
  bool _oldestFirst = false;
  bool _unreadOnly = false;

  /// Ignores answers that arrive after a new load (filter changed, refresh).
  int _requestId = 0;

  bool get _filtered => _oldestFirst || _unreadOnly;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) _loadMore();
    });
    BlockService.changed.addListener(_onBlockChange);
    _load();
  }

  @override
  void dispose() {
    BlockService.changed.removeListener(_onBlockChange);
    _scroll.dispose();
    super.dispose();
  }

  /// Someone was blocked: their likes leave the list. The server's pages
  /// move up too, so they are loaded again from the first one.
  void _onBlockChange() {
    final change = BlockService.changed.value;
    if (!mounted || change == null || !change.blocked) return;
    setState(() {
      _items = [..._items.where((n) => n.actor?.id != change.userId)];
    });
    _load();
  }

  /// Applies the chosen sort and filter to what's loaded, so the list is
  /// right even if the server returned it in a different order.
  List<AppNotification> _view(List<AppNotification> list) {
    final out = _unreadOnly ? list.where((n) => !n.read).toList() : [...list];
    final far = DateTime.fromMillisecondsSinceEpoch(0);
    out.sort((a, b) {
      final byDate = (a.createdAt ?? far).compareTo(b.createdAt ?? far);
      final ordered = byDate != 0 ? byDate : a.id.compareTo(b.id);
      return _oldestFirst ? ordered : -ordered;
    });
    return out;
  }

  /// Clears every unread dot here and the badge on the bell.
  Future<void> _markAllRead() async {
    AppLogger.i('Mark all as read tapped', _tag);
    final before = _items, more = _more, id = _requestId;
    setState(() {
      // "Unread only": everything just became read, so the list empties.
      _items = _unreadOnly
          ? []
          : [for (final n in _items) n.read ? n : n.copyWith(read: true)];
      _more = _unreadOnly ? false : _more;
    });
    if (await NotificationService.markAllRead() || !mounted) return;

    // Not saved: the dots come back, unless the list was loaded again.
    if (id == _requestId) {
      setState(() {
        _items = before;
        _more = more;
      });
    }
    AppToast.error(context, tr("Couldn't save. Try again."));
  }

  Future<void> _load() async {
    final id = ++_requestId;
    setState(() {
      _loading = true;
      _loadingMore = _moreFailed = false;
      _error = null;
    });
    try {
      final r = await NotificationService.page(
        1,
        oldestFirst: _oldestFirst,
        unreadOnly: _unreadOnly,
      );
      if (!mounted || id != _requestId) return;
      AppLogger.i('Notifications: ${r.items.length}', _tag);
      setState(() {
        _items = _view(r.items);
        _page = 1;
        _more = r.more;
      });
    } catch (e) {
      AppLogger.e('Notifications load failed: $e', tag: _tag);
      if (mounted && id == _requestId) {
        setState(() => _error = AppErrors.friendly(e));
      }
    } finally {
      if (mounted && id == _requestId) setState(() => _loading = false);
    }
  }

  void _retryMore() {
    setState(() => _moreFailed = false);
    _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loadingMore || _loading || _moreFailed || !_more) return;
    final id = _requestId;
    setState(() => _loadingMore = true);
    try {
      final r = await NotificationService.page(
        _page + 1,
        oldestFirst: _oldestFirst,
        unreadOnly: _unreadOnly,
      );
      if (!mounted || id != _requestId) return;
      // A new notification moves the pages: the last ones come again.
      final seen = {for (final n in _items) n.id};
      setState(() {
        _items = _view([
          ..._items,
          ...r.items.where((n) => !seen.contains(n.id)),
        ]);
        _page++;
        _more = r.more;
      });
    } catch (e) {
      AppLogger.w('Notifications load-more failed: $e', _tag);
      if (mounted && id == _requestId) setState(() => _moreFailed = true);
    } finally {
      if (mounted && id == _requestId) setState(() => _loadingMore = false);
    }
  }

  /// Sort (newest / oldest) and show (all / unread) in a bottom sheet.
  Future<void> _openSortFilter() async {
    final theme = Theme.of(context);
    final picked = await showModalBottomSheet<({bool oldest, bool unread})>(
      context: context,
      showDragHandle: true,
      // Taller than the default half-screen limit on small phones.
      isScrollControlled: true,
      backgroundColor: theme.cardTheme.color ?? theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        var oldest = _oldestFirst;
        var unread = _unreadOnly;
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            Widget option(String label, IconData icon, bool on, VoidCallback tap) =>
                ListTile(
                  dense: true,
                  leading: Icon(icon),
                  title: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: on
                      ? Icon(Icons.check_rounded, color: AppTheme.accentText(context))
                      : null,
                  onTap: () => setSheet(tap),
                );
            Widget heading(String text) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                text,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            );

            return SafeArea(
              child: SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  heading(tr('Sort by date')),
                  option(tr('Newest first'), Icons.south_rounded, !oldest,
                      () => oldest = false),
                  option(tr('Oldest first'), Icons.north_rounded, oldest,
                      () => oldest = true),
                  const Divider(height: 16),
                  heading(tr('Show')),
                  option(tr('All notifications'), Icons.notifications_none_rounded,
                      !unread, () => unread = false),
                  option(tr('Unread only'), Icons.mark_email_unread_outlined,
                      unread, () => unread = true),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.pop(
                          ctx,
                          (oldest: oldest, unread: unread),
                        ),
                        child: AutoText(tr('Apply')),
                      ),
                    ),
                  ),
                ],
              ),
              ),
            );
          },
        );
      },
    );

    if (picked == null || !mounted) return;
    if (picked.oldest == _oldestFirst && picked.unread == _unreadOnly) return;
    AppLogger.i(
      'Notifications sort: ${picked.oldest ? "oldest" : "newest"}, '
      'unread only: ${picked.unread}',
      _tag,
    );
    setState(() {
      _oldestFirst = picked.oldest;
      _unreadOnly = picked.unread;
      _items = []; // if it can't load, don't show the old filter's list
      _more = false;
    });
    _load();
  }

  void _open(AppNotification n) {
    AppLogger.i('Notification ${n.id} tapped', _tag);
    if (n.isAchievement) {
      // All achievements, with this badge's sheet popped up.
      AppRoutes.openAchievements(context, openKey: n.achievementKey);
      return;
    }
    if (n.isReminder) {
      // The set it talks about, or back home to pick something.
      if (n.setId != null) {
        DeepLinkService.openSet(n.setId!);
      } else {
        Navigator.of(context).maybePop();
      }
      return;
    }
    if (n.postId != null) {
      AppRoutes.openPostDetail(context, n.postId!);
    }
  }

  void _openActor(AppNotification n) {
    final a = n.actor;
    if (a == null) return;
    AppRoutes.openUserProfile(context, userId: a.id, initialUser: a);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bg = theme.scaffoldBackgroundColor;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;

    Widget body;
    if (_loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (_error != null && _items.isEmpty) {
      body = ScrollWhenSmall(child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.wifi_off_rounded, size: 56, color: AppTheme.accentText(context)),
            const SizedBox(height: 14),
            Text(
              tr("Couldn't load notifications"),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurface),
            ),
            TextButton(onPressed: _load, child: Text(tr('Try again'))),
          ],
        ),
      ));
    } else if (_items.isEmpty) {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          children: [
            const SizedBox(height: 120),
            Icon(
              Icons.notifications_none_rounded,
              size: 64,
              color: AppTheme.accentText(context),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(
                _unreadOnly ? tr("You're all caught up") : tr('No notifications yet'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                _unreadOnly
                    ? tr('No unread notifications.')
                    : tr("When someone likes your post, you'll see it here."),
                textAlign: TextAlign.center,
                style: TextStyle(color: subtext),
              ),
            ),
          ],
        ),
      );
    } else {
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView.builder(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: _items.length + (_loadingMore || _moreFailed ? 1 : 0),
          itemBuilder: (_, i) {
            if (i == _items.length) {
              if (_moreFailed) return LoadMoreFailed(onRetry: _retryMore);
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final n = _items[i];
            return _NotificationTile(
              n: n,
              onTap: () => _open(n),
              onAvatarTap: () => _openActor(n),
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
        title: Text(tr('Notifications')),
        trailing: [
          // Sort / filter; filled when not on the default view.
          AppBarCircularButton(
            icon: _filtered ? Icons.filter_alt_rounded : Icons.filter_list_rounded,
            iconSize: 20,
            tooltip: tr('Sort & filter'),
            onPressed: _openSortFilter,
          ),
          if (_items.any((n) => !n.read))
            AppBarCircularButton(
              icon: Icons.done_all_rounded,
              iconSize: 20,
              tooltip: tr('Mark all as read'),
              onPressed: _markAllRead,
            ),
        ],
      ),
      body: SafeArea(top: false, child: body),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification n;
  final VoidCallback onTap;
  final VoidCallback onAvatarTap;

  const _NotificationTile({
    required this.n,
    required this.onTap,
    required this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final subtext =
        theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final excerpt = (n.postExcerpt ?? '').trim();

    if (n.isSystem) {
      final description = n.subtitle;
      // Gold for badges, brand blue for reminders.
      final ring = n.isReminder ? scheme.primary : const Color(0xFFFFCD1F);

      return Material(
        color: n.read
            ? Colors.transparent
            : scheme.primary.withValues(alpha: 0.07),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: ring.withValues(alpha: 0.18),
                    border: Border.all(color: ring, width: 2),
                  ),
                  child: Text(
                    n.bubble,
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        n.headline,
                        style: TextStyle(
                          color: scheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),

                      // Subtitle: what the badge was for / the reminder.
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: subtext,
                            fontSize: 12,
                            height: 1.3,
                          ),
                        ),
                      ],

                      const SizedBox(height: 4),
                      Text(
                        PostCard.ago(n.createdAt),
                        style: TextStyle(
                          color: subtext,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!n.read) ...[
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      // Unread rows get a light tint.
      color: n.read
          ? Colors.transparent
          : scheme.primary.withValues(alpha: 0.07),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with a small ❤️ badge
              GestureDetector(
                onTap: onAvatarTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    UserAvatar(user: n.actor, radius: 22),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFF4D67),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: theme.scaffoldBackgroundColor,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          size: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: n.actor?.name ?? tr('Someone'),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          if (n.actor?.isPremium ?? false)
                            const WidgetSpan(
                              alignment: PlaceholderAlignment.middle,
                              child: Padding(
                                padding: EdgeInsets.only(left: 4),
                                child: PlusTick(size: 15),
                              ),
                            ),
                          TextSpan(text: ' ${n.action}'),
                        ],
                      ),
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 14,
                        height: 1.3,
                      ),
                    ),
                    if (excerpt.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        '"$excerpt"',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: subtext, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 4),
                    Text(
                      PostCard.ago(n.createdAt),
                      style: TextStyle(
                        color: subtext,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (n.postImageUrl != null) ...[
                const SizedBox(width: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: n.postImageUrl!,
                    httpHeaders: const {'ngrok-skip-browser-warning': 'true'},
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    memCacheWidth: 150,
                    errorWidget: (_, _, _) => const SizedBox(width: 48),
                  ),
                ),
              ],
              if (!n.read) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: scheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
