import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Utils/app_logger.dart';
import '../models/sponsored_ad.dart';
import '../services/api_service.dart';

const _accent = Color(0xFF4255FF);

/// Native sponsored card, styled like feed cards.
class SponsoredCard extends StatefulWidget {
  final SponsoredAd ad;
  final VoidCallback onHide;

  const SponsoredCard({super.key, required this.ad, required this.onHide});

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
    if (uri == null ||
        !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Couldn't open link")));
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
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
                      ad.logoUrl != null ? NetworkImage(ad.logoUrl!) : null,
                      child: ad.logoUrl == null
                          ? const Icon(Icons.campaign_rounded,
                          color: _accent, size: 20)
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
                            'Sponsored',
                            style: TextStyle(
                                color: sub,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: Icon(Icons.more_horiz_rounded, color: sub),
                      onSelected: (_) => widget.onHide(),
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'hide', child: Text('Hide ad')),
                      ],
                    ),
                  ],
                ),
              ),

              // ---- Image ----
              if (ad.imageUrl != null)
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    ad.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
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
                          foregroundColor: _accent,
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