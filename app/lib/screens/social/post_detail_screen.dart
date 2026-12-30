import 'package:flutter/material.dart';

import '../../Utils/app_errors.dart';
import '../../Utils/app_logger.dart';
import '../../Utils/app_routes.dart';
import '../../l10n/l10n.dart';
import '../../models/post.dart';
import '../../services/api_service.dart';
import '../../services/block_service.dart';
import '../../widgets/ad_widgets.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/post_card.dart';
import '../../Utils/app_theme.dart';
import '../../widgets/scroll_when_small.dart';

/// One post on its own page — opened from notifications and pushes.
class PostDetailScreen extends StatefulWidget {
  /// The post id, or the share code from a link (/p/{code}).
  final String postKey;

  const PostDetailScreen({super.key, required this.postKey});

  @override
  State<PostDetailScreen> createState() => _PostDetailScreenState();
}

class _PostDetailScreenState extends State<PostDetailScreen>
    with ClosesWhenBlocked {
  static const _tag = 'PostDetailScreen';

  @override
  int? get authorId => _post?.userId;

  Post? _post;
  bool _loading = true;
  String? _error;

  /// The server says there is no such post. Anything else (no internet) says
  /// nothing about the post.
  bool _gone = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    AppLogger.i('Loading post ${widget.postKey}', _tag);
    try {
      final res = await ApiService().get(
        'posts/${widget.postKey}',
        requireAuth: true,
        forceRefresh: true,
      );
      if (!mounted) return;
      setState(() => _post = Post.fromJson(Map<String, dynamic>.from(res)));
    } catch (e) {
      AppLogger.w('Post ${widget.postKey} unavailable: $e', _tag);
      if (!mounted) return;
      setState(() {
        _error = AppErrors.friendly(e);
        _gone = e is ApiException && e.statusCode == 404;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
      body = const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: PostCardSkeleton(),
      );
    } else if (_post == null) {
      body = ScrollWhenSmall(child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(_gone ? Icons.hide_source_rounded : Icons.wifi_off_rounded, size: 56, color: AppTheme.accentText(context)),
              const SizedBox(height: 12),
              Text(
                _gone ? tr("This post isn't available") : tr("Couldn't load"),
                style: TextStyle(
                  color: scheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _gone ? tr('It may have been deleted or made private.') : _error ?? '',
                textAlign: TextAlign.center,
                style: TextStyle(color: subtext),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                TextButton(onPressed: _load, child: Text(tr('Try again'))),
              ],
            ],
          ),
        ),
      ));
    } else {
      final p = _post!;
      body = RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PostCard(
              post: p,
              onAuthorTap: () => AppRoutes.openUserProfile(
                context,
                userId: p.userId,
                initialUser: p.user,
              ),
            ),
          ],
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
        title: Text(tr('Post')),
      ),
      body: body,
    );
  }
}