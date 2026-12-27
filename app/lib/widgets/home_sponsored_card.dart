import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Utils/app_logger.dart';
import '../Utils/app_toast.dart';
import '../l10n/l10n.dart';
import '../models/sponsored_ad.dart';
import '../services/api_service.dart';
import '../services/deep_link_service.dart';
import '../Utils/app_theme.dart';

const _accent = Color(0xFF4255FF);

/// Native sponsored card, styled like feed cards.
class SponsoredCard extends StatefulWidget {
  final SponsoredAd ad;

  const SponsoredCard({super.key, required this.ad});

  @override
  State<SponsoredCard> createState() => _SponsoredCardState();
}

class _SponsoredCardState extends State<SponsoredCard> {
  static const _tag = 'SponsoredCard';

  /// One impression per ad per app session.
  static final _seen = <int>{};

  @override
  void initState() {
    super.initState();
    if (_seen.add(widget.ad.id)) _track('impression');
  }

  void _track(String event) {
    ApiService()
        .post('ads/${widget.ad.id}/$event', {}, requireAuth: true)
        .catchError((Object e) {
      AppLogger.w('Ad $event failed for ${widget.ad.id}: $e', _tag);
    });
  }

  Future<void> _open() async {
    AppLogger.i('Ad click ${widget.ad.id}', _tag);
    _track('click');
    final uri = Uri.tryParse(widget.ad.url);
    // Our own links (a set, a post, a profile) open right here.
    if (uri != null && DeepLinkService.openInApp(uri)) return;
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      AppToast.error(context, tr("Couldn't open link"));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = theme.cardTheme.color ?? scheme.surface;
    final text = scheme.onSurface;
    final sub = theme.textTheme.bodyMedium?.color ?? scheme.onSurfaceVariant;
    final border = theme.dividerTheme.color ?? scheme.outlineVariant;
    final ad = widget.ad;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: _accent.withValues(alpha: 0.10),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _open,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---- Header ----
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 4, 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: _accent.withValues(alpha: 0.12),
                      backgroundImage:
                      ad.logoUrl != null
                          ? CachedNetworkImageProvider(ad.logoUrl!)
                          : null,
                      child: ad.logoUrl == null
                          ? Icon(Icons.campaign_rounded,
                          color: AppTheme.accentText(context), size: 20)
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ad.advertiser,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                color: text,
                                fontSize: 14,
                                fontWeight: FontWeight.w800),
                          ),
                          Text(
                            tr('Sponsored'),
                            style: TextStyle(
                                color: sub,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ---- Image ----
              if (ad.imageUrl != null)
                AspectRatio(
                  aspectRatio: 16 / 9,
                  // Cached + decoded at screen width, so it doesn't stutter
                  // the feed every time it scrolls into view.
                  child: CachedNetworkImage(
                    imageUrl: ad.imageUrl!,
                    fit: BoxFit.cover,
                    memCacheWidth: 900,
                    fadeInDuration: const Duration(milliseconds: 200),
                    placeholder: (_, _) =>
                        ColoredBox(color: _accent.withValues(alpha: 0.08)),
                    errorWidget: (_, _, _) =>
                        ColoredBox(color: _accent.withValues(alpha: 0.08)),
                  ),
                ),

              // ---- Text + CTA ----
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      ad.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          color: text,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          height: 1.25),
                    ),
                    if (ad.body?.trim().isNotEmpty ?? false) ...[
                      const SizedBox(height: 4),
                      Text(
                        ad.body!,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: sub, fontSize: 14),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 44,
                      child: FilledButton(
                        onPressed: _open,
                        style: FilledButton.styleFrom(
                          backgroundColor: _accent.withValues(alpha: 0.12),
                          foregroundColor: AppTheme.accentText(context),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(ad.ctaLabel,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(width: 4),
                            const Icon(Icons.open_in_new_rounded, size: 16),
                          ],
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
    );
  }
}