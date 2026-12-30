import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../Utils/app_errors.dart';
import '../Utils/app_logger.dart';
import '../Utils/app_routes.dart';
import '../Utils/app_toast.dart';
import '../Utils/constants.dart';
import '../dialogs/block_user_dialog.dart';
import '../l10n/l10n.dart';
import '../models/post.dart';
import '../models/user_summary.dart';
import '../services/api_service.dart';
import '../services/block_service.dart';
import 'plus_tick.dart';
import 'report_sheet.dart';
import 'topic_picker.dart';
import '../Utils/app_theme.dart';

export 'plus_tick.dart';

// ngrok serves an HTML warning page without this header.
const _imgHeaders = {'ngrok-skip-browser-warning': 'true'};

/// Every colour comes from AppTheme, so posts match the rest of the app.
class _PostColors {
  final Color accent, card, text, subtext, border, skeleton, skeletonHi;

  const _PostColors(
    this.accent,
    this.card,
    this.text,
    this.subtext,
    this.border,
    this.skeleton,
    this.skeletonHi,
  );

  static _PostColors of(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    return _PostColors(
      scheme.primary,
      // Constants.appAccent
      theme.cardTheme.color ?? scheme.surface,
      // same card colour everywhere
      scheme.onSurface,
      theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant,
      theme.dividerTheme.color ?? scheme.outlineVariant,
      // Skeleton shimmer + action pills.
      scheme.surfaceContainerHigh,
      dark ? scheme.surfaceContainerHighest : scheme.surfaceContainerLow,
    );
  }
}

// =====================================================================
// Post card
// =====================================================================
class PostCard extends StatefulWidget {
  final Post post;

  /// Shown in the ⋯ menu when provided (owner-only actions).
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// Tapping the avatar or name (e.g. to open the author's profile).
  final VoidCallback? onAuthorTap;

  /// Fixed height of the image in the feed; tap opens it full size.
  static const imageHeight = 240.0;

  const PostCard({
    super.key,
    required this.post,
    this.onEdit,
    this.onDelete,
    this.onAuthorTap,
  });

  static String ago(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d.toLocal());
    if (diff.inMinutes < 1) return tr('Just now');
    if (diff.inHours < 1) return trf('{0}m ago', [diff.inMinutes]);
    if (diff.inDays < 1) return trf('{0}h ago', [diff.inHours]);
    if (diff.inDays < 7) return trf('{0}d ago', [diff.inDays]);
    final l = d.toLocal();
    return '${l.day}/${l.month}/${l.year}';
  }

  static IconData visibilityIcon(String v) => switch (v) {
    'just_me' => Icons.lock_rounded,
    'people_with_link' => Icons.link_rounded,
    _ => Icons.public_rounded,
  };

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  static const _tag = 'PostCard';

  late bool _liked;
  late int _likes;
  bool _busy = false;
  bool _showHeart = false; // big heart pop on double-tap

  Post get post => widget.post;

  VoidCallback? get onAuthorTap => widget.onAuthorTap;

  VoidCallback? get onEdit => widget.onEdit;

  VoidCallback? get onDelete => widget.onDelete;

  @override
  void initState() {
    super.initState();
    _liked = post.likedByMe;
    _likes = post.likesCount;
  }

  @override
  void didUpdateWidget(PostCard old) {
    super.didUpdateWidget(old);
    // A refreshed/edited post from the server wins over local state.
    if (old.post.likesCount != post.likesCount ||
        old.post.likedByMe != post.likedByMe) {
      _liked = post.likedByMe;
      _likes = post.likesCount;
    }
  }

  /// Optimistic like/unlike: the heart flips instantly, the server confirms,
  /// and it flips back with a message if the request fails.
  Future<void> _toggleLike({bool likeOnly = false}) async {
    if (_busy) return;
    if (likeOnly && _liked) return; // double-tap never unlikes

    final wasLiked = _liked;
    final wasCount = _likes;
    final nowLiked = !wasLiked;
    HapticFeedback.lightImpact();
    setState(() {
      _busy = true;
      _liked = nowLiked;
      _likes = nowLiked ? wasCount + 1 : (wasCount > 0 ? wasCount - 1 : 0);
    });
    AppLogger.i('${nowLiked ? "Like" : "Unlike"} post ${post.id}', _tag);

    try {
      final res = nowLiked
          ? await ApiService().post(
              'posts/${post.id}/like',
              {},
              requireAuth: true,
            )
          : await ApiService().delete(
              'posts/${post.id}/like',
              requireAuth: true,
            );

      // Sync with the server's real numbers (others may have liked too).
      final data = Map<String, dynamic>.from(res);
      if (!mounted) return;
      setState(() {
        _liked = data['liked'] == true;
        _likes = (data['likes_count'] as num?)?.toInt() ?? _likes;
      });
    } catch (e) {
      AppLogger.e('Like toggle failed for post ${post.id}: $e', tag: _tag);
      if (!mounted) return;
      setState(() {
        _liked = wasLiked;
        _likes = wasCount;
      });
      AppToast.error(context, tr("Couldn't update like"), description: AppErrors.friendly(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Public link to this post (a web page with a preview for social apps).
  String get _shareUrl => post.shareUrl;

  /// "Only me" posts have no public page, so they can't be shared.
  bool get _canShare => post.visibleTo != 'just_me';

  Future<void> _share(BuildContext buttonContext) async {
    final name = post.user?.name ?? tr('Someone');
    final body = (post.body ?? '').trim();
    // By characters: an emoji is never cut in half.
    final letters = body.characters;
    final excerpt = letters.length > 120 ? '${letters.take(120)}…' : body;

    final text = [
      if (excerpt.isNotEmpty) '"$excerpt"',
      '$name on ${Constants.appNameStill}',
      _shareUrl,
    ].join('\n');

    // iPad needs to know where the share popover should point.
    final box = buttonContext.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;

    AppLogger.i('Sharing post ${post.id}', _tag);
    try {
      final result = await SharePlus.instance.share(
        ShareParams(
          text: text,
          subject: '$name on ${Constants.appNameStill}',
          sharePositionOrigin: origin,
        ),
      );
      AppLogger.i('Share post ${post.id}: ${result.status.name}', _tag);
    } catch (e) {
      AppLogger.e('Share failed for post ${post.id}: $e', tag: _tag);
      if (!mounted) return;
      // Fallback: at least put the link on the clipboard.
      await Clipboard.setData(ClipboardData(text: _shareUrl));
      if (!mounted) return;
      AppToast.success(context, tr('Link copied'));
    }
  }

  void _doubleTapLike() {
    setState(() => _showHeart = true);
    Future.delayed(const Duration(milliseconds: 650), () {
      if (mounted) setState(() => _showHeart = false);
    });
    _toggleLike(likeOnly: true);
  }

  String _heroTag(int i) => 'post-image-${post.id}-$i';

  void _openImage(BuildContext context, int index) {
    AppLogger.i('Opening image ${index + 1} of post ${post.id}', 'PostCard');
    AppRoutes.openImageViewer(
      context,
      urls: post.imageUrls,
      heroTags: [for (var i = 0; i < post.imageUrls.length; i++) _heroTag(i)],
      index: index,
    );
  }

  /// Short relative time for the header: "now", "5m", "2h", "3d", "12 Sep".
  static String _shortAgo(DateTime? d) {
    if (d == null) return '';
    final diff = DateTime.now().difference(d.toLocal());
    if (diff.inMinutes < 1) return 'now';
    if (diff.inHours < 1) return '${diff.inMinutes}m';
    if (diff.inDays < 1) return '${diff.inHours}h';
    if (diff.inDays < 7) return '${diff.inDays}d';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final l = d.toLocal();
    return '${l.day} ${months[l.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);
    final name = post.user?.name ?? tr('You');
    final hasText = (post.body ?? '').isNotEmpty;
    final hasImage = post.imageUrls.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Header: avatar · name · time · visibility · menu ----
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 2, 0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAuthorTap,
                    child: Row(
                      children: [
                        UserAvatar(user: post.user, radius: 21),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              NameWithTick(
                                name,
                                isPremium: post.user?.isPremium ?? false,
                                style: TextStyle(
                                  color: c.text,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16.5,
                                  letterSpacing: -0.1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Text(
                                    _shortAgo(post.createdAt),
                                    style: TextStyle(
                                      color: c.subtext,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Container(
                                      width: 3,
                                      height: 3,
                                      decoration: BoxDecoration(
                                        color: c.subtext,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                  Tooltip(
                                    message: PostVisibility.label(
                                      post.visibleTo,
                                    ),
                                    child: Icon(
                                      PostCard.visibilityIcon(post.visibleTo),
                                      size: 14,
                                      color: c.subtext,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _PostMenu(post: post, onEdit: onEdit, onDelete: onDelete),
              ],
            ),
          ),

          // ---- Text ----
          if (hasText)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: _ExpandableText(text: post.body!, color: c.text),
            ),

          // ---- Topic tags: tap one to see all posts on that topic ----
          if (post.topics.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in post.topics)
                    TopicChip(
                      topic: t,
                      compact: true,
                      onTap: () {
                        AppLogger.i(
                          'Topic ${t.slug} tapped on post ${post.id}',
                          _tag,
                        );
                        AppRoutes.openPostsFeed(context, topic: t);
                      },
                    ),
                ],
              ),
            ),

          // ---- Images: edge to edge; 1 image or a swipeable gallery ----
          if (hasImage)
            Padding(
              padding: EdgeInsets.only(top: hasText ? 12 : 10),
              child: Stack(
                children: [
                  _PostGallery(
                    postId: post.id,
                    urls: post.imageUrls,
                    heroTag: _heroTag,
                    onTap: (i) => _openImage(context, i),
                    onDoubleTap: _doubleTapLike,
                  ),
                  // Heart pop on double-tap
                  Positioned.fill(
                    child: IgnorePointer(
                      child: Center(
                        child: AnimatedScale(
                          scale: _showHeart ? 1.0 : 0.4,
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          child: AnimatedOpacity(
                            opacity: _showHeart ? 1 : 0,
                            duration: const Duration(milliseconds: 180),
                            child: const Icon(
                              Icons.favorite_rounded,
                              color: Colors.white,
                              size: 90,
                              shadows: [
                                Shadow(blurRadius: 16, color: Colors.black38),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // ---- Actions ----
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
            child: Row(
              children: [
                _LikeButton(
                  liked: _liked,
                  count: _likes,
                  onTap: () => _toggleLike(),
                ),
                const SizedBox(width: 8),
                if (_canShare)
                  Flexible(
                    // Builder: gives the share sheet this button's position.
                    child: Builder(
                      builder: (btnCtx) => _ActionChip(
                        icon: Icons.ios_share_rounded,
                        label: tr('Share'),
                        onTap: () => _share(btnCtx),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---- Post images: single image, or swipe gallery with dots + "1/3" ----
class _PostGallery extends StatefulWidget {
  final int postId;
  final List<String> urls;
  final String Function(int index) heroTag;
  final void Function(int index) onTap;
  final VoidCallback onDoubleTap;

  const _PostGallery({
    required this.postId,
    required this.urls,
    required this.heroTag,
    required this.onTap,
    required this.onDoubleTap,
  });

  @override
  State<_PostGallery> createState() => _PostGalleryState();
}

class _PostGalleryState extends State<_PostGallery> {
  int _page = 0;

  Widget _image(int i) {
    return Hero(
      tag: widget.heroTag(i),
      child: CachedNetworkImage(
        imageUrl: widget.urls[i],
        httpHeaders: _imgHeaders,
        height: PostCard.imageHeight,
        width: double.infinity,
        fit: BoxFit.cover,
        fadeInDuration: const Duration(milliseconds: 250),
        // Decode small for the feed — faster, less memory.
        memCacheWidth: 900,
        placeholder: (_, _) =>
            const ImageSkeleton(height: PostCard.imageHeight),
        errorWidget: (_, url, error) {
          AppLogger.w(
            'Post ${widget.postId} image $i failed: $url -> $error',
            'PostCard',
          );
          return const _ImageError(height: PostCard.imageHeight);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final many = widget.urls.length > 1;

    return SizedBox(
      height: PostCard.imageHeight,
      child: Stack(
        children: [
          if (!many)
            GestureDetector(
              onTap: () => widget.onTap(0),
              onDoubleTap: widget.onDoubleTap,
              child: _image(0),
            )
          else
            PageView.builder(
              itemCount: widget.urls.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => GestureDetector(
                onTap: () => widget.onTap(i),
                onDoubleTap: widget.onDoubleTap,
                child: _image(i),
              ),
            ),

          // "2/4" counter
          if (many)
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_page + 1}/${widget.urls.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            )
          else
            // Subtle "expand" hint on single images
            Positioned(
              right: 10,
              top: 10,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.35),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.open_in_full_rounded,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

          // Page dots
          if (many)
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: IgnorePointer(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.urls.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _page ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---- Pill action (Share, …) ----
class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);

    return Material(
      color: c.skeleton.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: c.text, size: 20),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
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

// ---- Like pill: turns red-tinted when liked, count slides in ----
class _LikeButton extends StatelessWidget {
  final bool liked;
  final int count;
  final VoidCallback onTap;

  const _LikeButton({
    required this.liked,
    required this.count,
    required this.onTap,
  });

  static const _red = Color(0xFFFF4D67);

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);
    final fg = liked ? _red : c.text;
    final bg = liked
        ? _red.withValues(alpha: 0.12)
        : c.skeleton.withValues(alpha: 0.6);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(30),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Little bounce each time the state flips.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: Tween<double>(begin: 0.5, end: 1).animate(
                      CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
                    ),
                    child: child,
                  ),
                  child: Icon(
                    liked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(liked),
                    color: fg,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                // Count rolls up/down when it changes.
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, anim) => SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(anim),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: Text(
                    count == 0 ? tr('Like') : _compact(count),
                    key: ValueKey(count),
                    style: TextStyle(
                      color: fg,
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 999 -> "999", 1200 -> "1.2k", 15300 -> "15k".
  static String _compact(int n) {
    if (n < 1000) return '$n';
    if (n < 10000) {
      final k = (n / 1000).toStringAsFixed(1);
      return '${k.endsWith('.0') ? k.substring(0, k.length - 2) : k}k';
    }
    return '${n ~/ 1000}k';
  }
}

// ---- ⋯ menu: Edit / Copy text / Delete ----
class _PostMenu extends StatelessWidget {
  final Post post;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const _PostMenu({required this.post, this.onEdit, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);
    final hasText = (post.body ?? '').isNotEmpty;

    // Yours (also in search, without owner actions); otherwise you can
    // report it or block its author.
    final isMine =
        onEdit != null || onDelete != null || BlockService.isMe(post.userId);

    PopupMenuItem<String> item(
      String value,
      IconData icon,
      String label, {
      Color? color,
    }) {
      return PopupMenuItem(
        value: value,
        child: Row(
          children: [
            Icon(icon, size: 20, color: color ?? c.text),
            const SizedBox(width: 10),
            Flexible(
              child: Text(label, style: TextStyle(color: color ?? c.text, fontSize: 15)),
            ),
          ],
        ),
      );
    }

    return PopupMenuButton<String>(
      icon: Icon(Icons.more_horiz_rounded, color: c.subtext),
      color: c.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (v) {
        switch (v) {
          case 'edit':
            onEdit?.call();
          case 'delete':
            onDelete?.call();
          case 'report':
            showReportSheet(context, type: ReportTarget.post, id: post.id);
          case 'block':
            confirmBlockUser(context, userId: post.userId, name: post.user?.name);
          case 'copy':
            Clipboard.setData(ClipboardData(text: post.body!));
            AppLogger.i('Copied text of post ${post.id}', 'PostCard');
            AppToast.success(context, tr('Text copied'));
        }
      },
      itemBuilder: (_) => [
        if (onEdit != null) item('edit', Icons.edit_outlined, tr('Edit post')),
        if (hasText) item('copy', Icons.copy_rounded, tr('Copy text')),
        if (onDelete != null)
          item(
            'delete',
            Icons.delete_outline_rounded,
            tr('Delete post'),
            color: Colors.redAccent,
          ),
        if (!isMine)
          item(
            'report',
            Icons.flag_outlined,
            tr('Report post'),
            color: Colors.redAccent,
          ),
        if (!isMine)
          item(
            'block',
            Icons.block_rounded,
            tr('Block user'),
            color: Colors.redAccent,
          ),
      ],
    );
  }
}

// ---- Avatar (public: reused by feed + profile) ----
class UserAvatar extends StatelessWidget {
  final UserSummary? user;
  final double radius;

  const UserAvatar({super.key, required this.user, this.radius = 18});

  @override
  Widget build(BuildContext context) {
    final u = user;
    final accent = Theme.of(context).colorScheme.primary;

    return CircleAvatar(
      radius: radius,
      backgroundColor: accent.withValues(alpha: 0.15),
      // Decoded at the size it's drawn, not full size: keeps scrolling
      // smooth with many avatars on screen.
      backgroundImage: u?.hasPhoto == true
          ? ResizeImage(
              CachedNetworkImageProvider(u!.photo!),
              width: (radius * 2 * MediaQuery.devicePixelRatioOf(context))
                  .round(),
              policy: ResizeImagePolicy.fit,
            )
          : null,
      child: u?.hasPhoto == true
          ? null
          : Text(
              u?.initial ?? '?',
              style: TextStyle(
                color: AppTheme.accentText(context),
                fontWeight: FontWeight.w800,
                fontSize: radius * 0.9,
              ),
            ),
    );
  }
}

// ---- Text that collapses to 4 lines with "Read more" ----
class _ExpandableText extends StatefulWidget {
  final String text;
  final Color color;

  const _ExpandableText({required this.text, required this.color});

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  static const _maxLines = 4;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(color: widget.color, fontSize: 17, height: 1.5);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Measure whether the text actually overflows 4 lines.
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;

        return GestureDetector(
          onTap: overflows
              ? () => setState(() => _expanded = !_expanded)
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.topCenter,
                child: Text(
                  widget.text,
                  style: style,
                  maxLines: _expanded ? null : _maxLines,
                  overflow: _expanded
                      ? TextOverflow.visible
                      : TextOverflow.ellipsis,
                ),
              ),
              if (overflows)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _expanded ? tr('Show less') : tr('Read more'),
                    style: TextStyle(
                      color: AppTheme.accentText(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// =====================================================================
// Loading thumbnail (animated shimmer)
// =====================================================================
class ImageSkeleton extends StatefulWidget {
  final double? height;
  final double? width;
  final double radius;
  final bool showIcon;

  const ImageSkeleton({
    super.key,
    this.height,
    this.width,
    this.radius = 0,
    this.showIcon = true,
  });

  @override
  State<ImageSkeleton> createState() => _ImageSkeletonState();
}

class _ImageSkeletonState extends State<ImageSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);

    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        // Sweep a highlight band from left to right.
        final t = _ctrl.value * 3 - 1; // -1 .. 2
        return Container(
          height: widget.height,
          width: widget.width ?? double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(t - 1, -0.3),
              end: Alignment(t + 1, 0.3),
              colors: [c.skeleton, c.skeletonHi, c.skeleton],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
          child: child,
        );
      },
      child: widget.showIcon
          ? Center(
              child: Icon(
                Icons.image_outlined,
                size: 36,
                color: c.subtext.withValues(alpha: 0.5),
              ),
            )
          : null,
    );
  }
}

class _ImageError extends StatelessWidget {
  final double height;

  const _ImageError({required this.height});

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);
    return Container(
      height: height,
      width: double.infinity,
      color: c.skeleton,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.broken_image_outlined, color: c.subtext, size: 32),
          const SizedBox(height: 6),
          Text(
            tr("Couldn't load image"),
            style: TextStyle(color: c.subtext, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Skeleton post (shown while the feed loads)
// =====================================================================
class PostCardSkeleton extends StatelessWidget {
  final bool withImage;

  const PostCardSkeleton({super.key, this.withImage = true});

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.border, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ImageSkeleton(
                height: 44,
                width: 44,
                radius: 22,
                showIcon: false,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  ImageSkeleton(
                    height: 13,
                    width: 120,
                    radius: 6,
                    showIcon: false,
                  ),
                  SizedBox(height: 6),
                  ImageSkeleton(
                    height: 11,
                    width: 70,
                    radius: 5,
                    showIcon: false,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const ImageSkeleton(height: 13, radius: 6, showIcon: false),
          const SizedBox(height: 8),
          const ImageSkeleton(
            height: 13,
            width: 200,
            radius: 6,
            showIcon: false,
          ),
          if (withImage) ...[
            const SizedBox(height: 14),
            const ImageSkeleton(height: 180, radius: 14),
          ],
        ],
      ),
    );
  }
}

// =====================================================================
// Full-screen image viewer (pinch to zoom, drag down to close)
// =====================================================================
class ImageViewerScreen extends StatefulWidget {
  final List<String> imageUrls;
  final List<String> heroTags;
  final int initialIndex;

  const ImageViewerScreen({
    super.key,
    required this.imageUrls,
    required this.heroTags,
    this.initialIndex = 0,
  });

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  late final PageController _pages;
  late int _index;
  bool _zoomed = false; // lock swiping between photos while zoomed
  double _dragY = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _pages = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _onDragEnd(DragEndDetails d) {
    // Close if dragged far enough or flicked.
    if (_dragY.abs() > 120 || d.velocity.pixelsPerSecond.dy.abs() > 800) {
      Navigator.pop(context);
    } else {
      setState(() => _dragY = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final opacity = (1 - _dragY.abs() / 400).clamp(0.3, 1.0);
    final many = widget.imageUrls.length > 1;

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: opacity),
      body: Stack(
        children: [
          GestureDetector(
            // Drag-to-dismiss only when not zoomed in.
            onVerticalDragUpdate: _zoomed
                ? null
                : (d) => setState(() => _dragY += d.delta.dy),
            onVerticalDragEnd: _zoomed ? null : _onDragEnd,
            child: Transform.translate(
              offset: Offset(0, _dragY),
              child: PageView.builder(
                controller: _pages,
                physics: _zoomed
                    ? const NeverScrollableScrollPhysics()
                    : const PageScrollPhysics(),
                itemCount: widget.imageUrls.length,
                onPageChanged: (i) => setState(() {
                  _index = i;
                  _zoomed = false;
                }),
                itemBuilder: (_, i) => _ZoomableImage(
                  url: widget.imageUrls[i],
                  heroTag: widget.heroTags[i],
                  onZoomChanged: (z) {
                    if (z != _zoomed) setState(() => _zoomed = z);
                  },
                ),
              ),
            ),
          ),

          // Close button + counter
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Material(
                    color: Colors.black45,
                    shape: const CircleBorder(),
                    child: IconButton(
  tooltip: tr('Close'),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const Spacer(),
                  if (many)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_index + 1} / ${widget.imageUrls.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One pinch-to-zoom photo inside the viewer.
class _ZoomableImage extends StatefulWidget {
  final String url;
  final String heroTag;
  final ValueChanged<bool> onZoomChanged;

  const _ZoomableImage({
    required this.url,
    required this.heroTag,
    required this.onZoomChanged,
  });

  @override
  State<_ZoomableImage> createState() => _ZoomableImageState();
}

class _ZoomableImageState extends State<_ZoomableImage> {
  final _zoom = TransformationController();

  @override
  void dispose() {
    _zoom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      transformationController: _zoom,
      minScale: 1,
      maxScale: 4,
      onInteractionEnd: (_) =>
          widget.onZoomChanged(_zoom.value.getMaxScaleOnAxis() > 1.01),
      child: Center(
        child: Hero(
          tag: widget.heroTag,
          child: CachedNetworkImage(
            imageUrl: widget.url,
            httpHeaders: _imgHeaders,
            fit: BoxFit.contain,
            // The feed already cached this URL, so the thumbnail shows
            // instantly while the full-size decode finishes.
            placeholder: (_, url) => CachedNetworkImage(
              imageUrl: url,
              httpHeaders: _imgHeaders,
              memCacheWidth: 900,
              fit: BoxFit.contain,
              placeholder: (_, _) => const SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ),
            errorWidget: (_, _, _) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}
