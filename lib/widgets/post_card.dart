import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../Utils/app_logger.dart';
import '../models/post.dart';
import '../models/user_summary.dart';

// ngrok serves an HTML warning page without this header.
const _imgHeaders = {'ngrok-skip-browser-warning': 'true'};
const _accent = Color(0xFF4255FF);

class _PostColors {
  final Color card, text, subtext, border, skeleton, skeletonHi;

  const _PostColors(
    this.card,
    this.text,
    this.subtext,
    this.border,
    this.skeleton,
    this.skeletonHi,
  );

  static _PostColors of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? const _PostColors(
            Color(0xFF2E3856),
            Colors.white,
            Color(0xFFB6BAD4),
            Color(0xFF2E3856),
            Color(0xFF3E4A6E),
            Color(0xFF4F5C82),
          )
        : const _PostColors(
            Colors.white,
            Color(0xFF282E3E),
            Color(0xFF586380),
            Color(0xFFE3E6F0),
            Color(0xFFE8EAF4),
            Color(0xFFF6F7FB),
          );
  }
}

// =====================================================================
// Post card
// =====================================================================
class PostCard extends StatelessWidget {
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
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    final l = d.toLocal();
    return '${l.day}/${l.month}/${l.year}';
  }

  static IconData visibilityIcon(String v) => switch (v) {
    'just_me' => Icons.lock_rounded,
    'people_with_link' => Icons.link_rounded,
    _ => Icons.public_rounded,
  };

  void _openImage(BuildContext context) {
    AppLogger.i('Opening image of post ${post.id}', 'PostCard');
    Navigator.push(
      context,
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        transitionDuration: const Duration(milliseconds: 250),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, __, ___) => ImageViewerScreen(
          imageUrl: post.imageUrl!,
          heroTag: 'post-image-${post.id}',
        ),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _PostColors.of(context);
    final name = post.user?.name ?? 'You';

    return Container(
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.border, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ---- Header ----
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onAuthorTap,
                    child: Row(
                      children: [
                        UserAvatar(user: post.user),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: c.text,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    Icons.schedule_rounded,
                                    size: 12,
                                    color: c.subtext,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    ago(post.createdAt),
                                    style: TextStyle(
                                      color: c.subtext,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    '  ·  ',
                                    style: TextStyle(
                                      color: c.subtext,
                                      fontSize: 12,
                                    ),
                                  ),
                                  Icon(
                                    visibilityIcon(post.visibleTo),
                                    size: 13,
                                    color: c.subtext,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    PostVisibility.label(post.visibleTo),
                                    style: TextStyle(
                                      color: c.subtext,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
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
          if ((post.body ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: _ExpandableText(text: post.body!, color: c.text),
            ),

          // ---- Image (fixed height, tap for full) ----
          if (post.imageUrl != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 0),
              child: GestureDetector(
                onTap: () => _openImage(context),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      Hero(
                        tag: 'post-image-${post.id}',
                        child: CachedNetworkImage(
                          imageUrl: post.imageUrl!,
                          httpHeaders: _imgHeaders,
                          height: imageHeight,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          fadeInDuration: const Duration(milliseconds: 250),
                          // Decode small for the feed — faster, less memory.
                          memCacheWidth: 900,
                          placeholder: (_, __) =>
                              const ImageSkeleton(height: imageHeight),
                          errorWidget: (_, url, error) {
                            AppLogger.w(
                              'Post ${post.id} image failed: $url -> $error',
                              'PostCard',
                            );
                            return _ImageError(height: imageHeight);
                          },
                        ),
                      ),
                      // "Tap to expand" hint
                      Positioned(
                        right: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.open_in_full_rounded,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          const SizedBox(height: 14),
        ],
      ),
    );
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

    if (onEdit == null && onDelete == null && !hasText) {
      return const SizedBox(height: 48);
    }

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
            Icon(icon, size: 18, color: color ?? c.text),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(color: color ?? c.text)),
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
          case 'copy':
            Clipboard.setData(ClipboardData(text: post.body!));
            AppLogger.i('Copied text of post ${post.id}', 'PostCard');
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Text copied')));
        }
      },
      itemBuilder: (_) => [
        if (onEdit != null) item('edit', Icons.edit_outlined, 'Edit post'),
        if (hasText) item('copy', Icons.copy_rounded, 'Copy text'),
        if (onDelete != null)
          item(
            'delete',
            Icons.delete_outline_rounded,
            'Delete post',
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

    return CircleAvatar(
      radius: radius,
      backgroundColor: _accent.withValues(alpha: 0.15),
      backgroundImage: u?.hasPhoto == true
          ? CachedNetworkImageProvider(u!.photo!)
          : null,
      child: u?.hasPhoto == true
          ? null
          : Text(
              u?.initial ?? '?',
              style: TextStyle(
                color: _accent,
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
    final style = TextStyle(color: widget.color, fontSize: 15, height: 1.45);

    return LayoutBuilder(
      builder: (context, constraints) {
        // Measure whether the text actually overflows 4 lines.
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: _maxLines,
          textDirection: Directionality.of(context),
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
                    _expanded ? 'Show less' : 'Read more',
                    style: const TextStyle(
                      color: _accent,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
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
            "Couldn't load image",
            style: TextStyle(color: c.subtext, fontSize: 12),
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
        borderRadius: BorderRadius.circular(12),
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
                    height: 12,
                    width: 120,
                    radius: 6,
                    showIcon: false,
                  ),
                  SizedBox(height: 6),
                  ImageSkeleton(
                    height: 10,
                    width: 70,
                    radius: 5,
                    showIcon: false,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          const ImageSkeleton(height: 12, radius: 6, showIcon: false),
          const SizedBox(height: 8),
          const ImageSkeleton(
            height: 12,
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
  final String imageUrl;
  final String heroTag;

  const ImageViewerScreen({
    super.key,
    required this.imageUrl,
    required this.heroTag,
  });

  @override
  State<ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<ImageViewerScreen> {
  final _zoom = TransformationController();
  double _dragY = 0;

  bool get _zoomedIn => _zoom.value.getMaxScaleOnAxis() > 1.01;

  @override
  void dispose() {
    _zoom.dispose();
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

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: opacity),
      body: Stack(
        children: [
          GestureDetector(
            // Drag-to-dismiss only when not zoomed in.
            onVerticalDragUpdate: _zoomedIn
                ? null
                : (d) => setState(() => _dragY += d.delta.dy),
            onVerticalDragEnd: _zoomedIn ? null : _onDragEnd,
            child: Transform.translate(
              offset: Offset(0, _dragY),
              child: InteractiveViewer(
                transformationController: _zoom,
                minScale: 1,
                maxScale: 4,
                onInteractionEnd: (_) => setState(() {}),
                child: Center(
                  child: Hero(
                    tag: widget.heroTag,
                    child: CachedNetworkImage(
                      imageUrl: widget.imageUrl,
                      httpHeaders: _imgHeaders,
                      fit: BoxFit.contain,
                      // The feed already cached this URL, so the thumbnail
                      // shows instantly while the full-size decode finishes.
                      placeholder: (_, url) => CachedNetworkImage(
                        imageUrl: url,
                        httpHeaders: _imgHeaders,
                        memCacheWidth: 900,
                        fit: BoxFit.contain,
                        placeholder: (_, __) => const SizedBox(
                          width: 36,
                          height: 36,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      errorWidget: (_, __, ___) => const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white54,
                        size: 48,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Close button
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.black45,
                shape: const CircleBorder(),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
